package com.peiwan.dao;

import com.peiwan.entity.GameOrder;
import com.peiwan.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class OrderDao {

    /** 玩家下单 */
    public int insert(GameOrder o) {
        String sql = "INSERT INTO game_order(order_no, player_id, peiwan_id, game, hours, amount, status, create_time) VALUES(?,?,?,?,?,?,?,NOW())";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, o.getOrderNo());
            ps.setInt(2, o.getPlayerId());
            ps.setInt(3, o.getPeiwanId());
            ps.setString(4, o.getGame());
            ps.setInt(5, o.getHours());
            ps.setDouble(6, o.getAmount());
            ps.setString(7, o.getStatus());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    /** 陪玩接单:PENDING -> TAKEN(未付款的订单不允许被接) */
    public boolean takeOrder(Integer orderId) {
        String sql = "UPDATE game_order SET status='TAKEN', take_time=NOW() WHERE id=? AND status='PENDING' AND pay_time IS NOT NULL";
        return updateById(sql, orderId);
    }

    /** 陪玩完成订单:TAKEN -> FINISHED */
    public boolean finishOrder(Integer orderId) {
        String sql = "UPDATE game_order SET status='FINISHED', finish_time=NOW() WHERE id=? AND status='TAKEN'";
        return updateById(sql, orderId);
    }

    /** 玩家评价后:FINISHED -> EVALUATED */
    public boolean markEvaluated(Integer orderId) {
        String sql = "UPDATE game_order SET status='EVALUATED' WHERE id=? AND status='FINISHED'";
        return updateById(sql, orderId);
    }

    /** 玩家撤销订单:仅允许撤销自己名下还没被接单的订单,订单置 CANCELLED 留痕,已付款的金额原路退回余额 */
    public boolean cancel(Integer orderId, Integer playerId) {
        String sel = "SELECT amount, pay_time FROM game_order WHERE id=? AND player_id=? AND status='PENDING' FOR UPDATE";
        String upd = "UPDATE game_order SET status='CANCELLED', cancel_time=NOW() WHERE id=? AND status='PENDING'";
        String back = "UPDATE user SET balance = balance + ? WHERE id=?";
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            double amount;
            boolean paid;
            try (PreparedStatement ps = conn.prepareStatement(sel)) {
                ps.setInt(1, orderId);
                ps.setInt(2, playerId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return false;
                    }
                    amount = rs.getDouble("amount");
                    paid = rs.getTimestamp("pay_time") != null;
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(upd)) {
                ps.setInt(1, orderId);
                if (ps.executeUpdate() != 1) {
                    conn.rollback();
                    return false;
                }
            }
            if (paid) {
                try (PreparedStatement ps = conn.prepareStatement(back)) {
                    ps.setDouble(1, amount);
                    ps.setInt(2, playerId);
                    ps.executeUpdate();
                }
            }
            conn.commit();
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
            rollbackQuietly(conn);
            return false;
        } finally {
            closeQuietly(conn);
        }
    }

    /** 玩家付款:扣减玩家余额并记录付款时间与支付方式,返回 ok / notfound / noperm / paid / balance / error */
    public String pay(Integer orderId, Integer playerId, String channel) {
        String ch = "WECHAT".equals(channel) || "ALIPAY".equals(channel) ? channel : "BALANCE";
        String selOrder = "SELECT player_id, amount, pay_time, status FROM game_order WHERE id=? FOR UPDATE";
        String selBalance = "SELECT balance FROM user WHERE id=? FOR UPDATE";
        String subBalance = "UPDATE user SET balance = balance - ? WHERE id=?";
        String markPaid = "UPDATE game_order SET pay_time=NOW(), pay_channel=? WHERE id=? AND pay_time IS NULL AND status='PENDING'";
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            Integer ownerId;
            double amount;
            boolean paid;
            String status;
            try (PreparedStatement ps = conn.prepareStatement(selOrder)) {
                ps.setInt(1, orderId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "notfound";
                    }
                    ownerId = rs.getInt("player_id");
                    amount = rs.getDouble("amount");
                    paid = rs.getTimestamp("pay_time") != null;
                    status = rs.getString("status");
                }
            }
            if (!ownerId.equals(playerId)) {
                conn.rollback();
                return "noperm";
            }
            // 已撤销的订单不允许再付款,避免把钱打进一张作废的单子
            if ("CANCELLED".equals(status)) {
                conn.rollback();
                return "status";
            }
            if (paid) {
                conn.rollback();
                return "paid";
            }
            if (!"PENDING".equals(status)) {
                conn.rollback();
                return "status";
            }            double balance;
            try (PreparedStatement ps = conn.prepareStatement(selBalance)) {
                ps.setInt(1, playerId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "notfound";
                    }
                    balance = rs.getDouble(1);
                }
            }
            if (balance + 0.001 < amount) {
                conn.rollback();
                return "balance";
            }
            try (PreparedStatement ps = conn.prepareStatement(subBalance)) {
                ps.setDouble(1, amount);
                ps.setInt(2, playerId);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = conn.prepareStatement(markPaid)) {
                ps.setString(1, ch);
                ps.setInt(2, orderId);
                ps.executeUpdate();
            }
            conn.commit();
            return "ok";
        } catch (SQLException e) {
            e.printStackTrace();
            rollbackQuietly(conn);
            return "error";
        } finally {
            closeQuietly(conn);
        }
    }

    /**
     * 玩家打赏:从玩家余额转给陪玩,并把金额累加到订单上
     * 返回 ok / notfound / noperm / status / amount / balance / error
     */
    public String tip(Integer orderId, Integer playerId, double amount) {
        if (amount <= 0 || amount > 500) return "amount";
        String selOrder = "SELECT player_id, peiwan_id, status FROM game_order WHERE id=? FOR UPDATE";
        String selBalance = "SELECT balance FROM user WHERE id=? FOR UPDATE";
        String subBalance = "UPDATE user SET balance = balance - ? WHERE id=?";
        String addBalance = "UPDATE user SET balance = balance + ? WHERE id=?";
        String markTip = "UPDATE game_order SET tip_amount = tip_amount + ?, tip_time = NOW() WHERE id=?";
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            Integer ownerId;
            Integer peiwanId;
            String status;
            try (PreparedStatement ps = conn.prepareStatement(selOrder)) {
                ps.setInt(1, orderId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "notfound";
                    }
                    ownerId = rs.getInt("player_id");
                    peiwanId = rs.getInt("peiwan_id");
                    status = rs.getString("status");
                }
            }
            if (!ownerId.equals(playerId)) {
                conn.rollback();
                return "noperm";
            }
            if ("PENDING".equals(status) || "TAKEN".equals(status)) {
                conn.rollback();
                return "status";
            }
            double balance;
            try (PreparedStatement ps = conn.prepareStatement(selBalance)) {
                ps.setInt(1, playerId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return "notfound";
                    }
                    balance = rs.getDouble(1);
                }
            }
            if (balance + 0.001 < amount) {
                conn.rollback();
                return "balance";
            }
            try (PreparedStatement ps = conn.prepareStatement(subBalance)) {
                ps.setDouble(1, amount);
                ps.setInt(2, playerId);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = conn.prepareStatement(addBalance)) {
                ps.setDouble(1, amount);
                ps.setInt(2, peiwanId);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = conn.prepareStatement(markTip)) {
                ps.setDouble(1, amount);
                ps.setInt(2, orderId);
                ps.executeUpdate();
            }
            conn.commit();
            return "ok";
        } catch (SQLException e) {
            e.printStackTrace();
            rollbackQuietly(conn);
            return "error";
        } finally {
            closeQuietly(conn);
        }
    }

    private void rollbackQuietly(Connection conn) {
        if (conn != null) {
            try {
                conn.rollback();
            } catch (SQLException ignored) {
            }
        }
    }

    private void closeQuietly(Connection conn) {
        if (conn != null) {
            try {
                conn.setAutoCommit(true);
                conn.close();
            } catch (SQLException ignored) {
            }
        }
    }

    /** 结算:EVALUATED -> SETTLED */
    public boolean settle(Integer orderId) {
        String sql = "UPDATE game_order SET status='SETTLED' WHERE id=? AND status='EVALUATED'";
        return updateById(sql, orderId);
    }

    private boolean updateById(String sql, Integer id) {
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() == 1;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public GameOrder findById(Integer id) {
        String sql = "SELECT o.*, p.nickname AS player_nick, w.nickname AS peiwan_nick " +
                "FROM game_order o " +
                "LEFT JOIN user p ON o.player_id=p.id " +
                "LEFT JOIN user w ON o.peiwan_id=w.id WHERE o.id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /** 玩家查看自己的订单 */
    public List<GameOrder> listByPlayer(Integer playerId) {
        String sql = "SELECT o.*, p.nickname AS player_nick, w.nickname AS peiwan_nick " +
                "FROM game_order o " +
                "LEFT JOIN user p ON o.player_id=p.id " +
                "LEFT JOIN user w ON o.peiwan_id=w.id " +
                "WHERE o.player_id=? ORDER BY o.id DESC";
        return queryList(sql, playerId);
    }

    /** 陪玩查看自己接的订单 */
    public List<GameOrder> listByPeiwan(Integer peiwanId) {
        String sql = "SELECT o.*, p.nickname AS player_nick, w.nickname AS peiwan_nick " +
                "FROM game_order o " +
                "LEFT JOIN user p ON o.player_id=p.id " +
                "LEFT JOIN user w ON o.peiwan_id=w.id " +
                "WHERE o.peiwan_id=? AND o.status NOT IN ('PENDING','CANCELLED') ORDER BY o.id DESC";
        return queryList(sql, peiwanId);
    }

    /** 陪玩查看可接的订单(所有人下的、待接单的、指定给当前陪玩的) */
    public List<GameOrder> listAvailableFor(Integer peiwanId) {
        String sql = "SELECT o.*, p.nickname AS player_nick, w.nickname AS peiwan_nick " +
                "FROM game_order o " +
                "LEFT JOIN user p ON o.player_id=p.id " +
                "LEFT JOIN user w ON o.peiwan_id=w.id " +
                "WHERE o.status='PENDING' AND o.pay_time IS NOT NULL AND o.peiwan_id=? ORDER BY o.id DESC";
        return queryList(sql, peiwanId);
    }

    private List<GameOrder> queryList(String sql, Integer arg) {
        List<GameOrder> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, arg);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    private static final String SELECT_BASE =
            "SELECT o.*, p.nickname AS player_nick, w.nickname AS peiwan_nick " +
            "FROM game_order o " +
            "LEFT JOIN user p ON o.player_id=p.id " +
            "LEFT JOIN user w ON o.peiwan_id=w.id ";

    /** 状态过滤条件:ALL 或空表示不过滤 */
    private void appendStatus(StringBuilder sql, List<Object> params, String status) {
        if (status != null && !status.trim().isEmpty() && !"ALL".equalsIgnoreCase(status)) {
            sql.append(" AND o.status=?");
            params.add(status.trim());
        }
    }

    /** 玩家订单总数 */
    public int countByPlayer(Integer playerId, String status) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM game_order o WHERE o.player_id=?");
        List<Object> params = new ArrayList<>();
        params.add(playerId);
        appendStatus(sql, params, status);
        return count(sql.toString(), params);
    }

    /** 玩家订单分页查询 */
    public List<GameOrder> pageByPlayer(Integer playerId, String status, int offset, int limit) {
        StringBuilder sql = new StringBuilder(SELECT_BASE + "WHERE o.player_id=?");
        List<Object> params = new ArrayList<>();
        params.add(playerId);
        appendStatus(sql, params, status);
        sql.append(" ORDER BY o.id DESC LIMIT ?,?");
        params.add(offset);
        params.add(limit);
        return queryPage(sql.toString(), params);
    }

    /** 玩家各状态订单数量,用于状态标签上的计数 */
    public int[] countGroupByStatus(Integer playerId) {
        String sql = "SELECT status, COUNT(*) c FROM game_order WHERE player_id=? GROUP BY status";
        return countStatus(sql, playerId);
    }

    /** 陪玩接单数量(不含待接单),status 为空表示全部 */
    public int countByPeiwan(Integer peiwanId, String status) {
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM game_order o WHERE o.peiwan_id=? AND o.status NOT IN ('PENDING','CANCELLED')");
        List<Object> params = new ArrayList<>();
        params.add(peiwanId);
        appendStatus(sql, params, status);
        return count(sql.toString(), params);
    }

    /** 陪玩接单分页查询 */
    public List<GameOrder> pageByPeiwan(Integer peiwanId, String status, int offset, int limit) {
        StringBuilder sql = new StringBuilder(SELECT_BASE + "WHERE o.peiwan_id=? AND o.status NOT IN ('PENDING','CANCELLED')");
        List<Object> params = new ArrayList<>();
        params.add(peiwanId);
        appendStatus(sql, params, status);
        sql.append(" ORDER BY o.id DESC LIMIT ?,?");
        params.add(offset);
        params.add(limit);
        return queryPage(sql.toString(), params);
    }

    /** 陪玩各状态订单数量 */
    public int[] countGroupByStatusForPeiwan(Integer peiwanId) {
        String sql = "SELECT status, COUNT(*) c FROM game_order WHERE peiwan_id=? AND status<>'PENDING' GROUP BY status";
        return countStatus(sql, peiwanId);
    }

    /** 可接订单数量 */
    public int countAvailable(Integer peiwanId) {
        String sql = "SELECT COUNT(*) FROM game_order WHERE status='PENDING' AND pay_time IS NOT NULL AND peiwan_id=?";
        List<Object> params = new ArrayList<>();
        params.add(peiwanId);
        return count(sql, params);
    }

    /** 可接订单分页查询 */
    public List<GameOrder> pageAvailable(Integer peiwanId, int offset, int limit) {
        String sql = SELECT_BASE + "WHERE o.status='PENDING' AND o.pay_time IS NOT NULL AND o.peiwan_id=? ORDER BY o.id DESC LIMIT ?,?";
        List<Object> params = new ArrayList<>();
        params.add(peiwanId);
        params.add(offset);
        params.add(limit);
        return queryPage(sql, params);
    }

    private int count(String sql, List<Object> params) {
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private int[] countStatus(String sql, Integer ownerId) {
        int[] counts = new int[6];  // PENDING, TAKEN, FINISHED, EVALUATED, SETTLED, CANCELLED
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, ownerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String st = rs.getString(1);
                    int c = rs.getInt(2);
                    if ("PENDING".equals(st)) counts[0] = c;
                    else if ("TAKEN".equals(st)) counts[1] = c;
                    else if ("FINISHED".equals(st)) counts[2] = c;
                    else if ("EVALUATED".equals(st)) counts[3] = c;
                    else if ("SETTLED".equals(st)) counts[4] = c;
                    else if ("CANCELLED".equals(st)) counts[5] = c;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return counts;
    }

    private List<GameOrder> queryPage(String sql, List<Object> params) {
        List<GameOrder> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    private GameOrder mapRow(ResultSet rs) throws SQLException {
        GameOrder o = new GameOrder();
        o.setId(rs.getInt("id"));
        o.setOrderNo(rs.getString("order_no"));
        o.setPlayerId(rs.getInt("player_id"));
        o.setPeiwanId(rs.getInt("peiwan_id"));
        o.setGame(rs.getString("game"));
        o.setHours(rs.getInt("hours"));
        o.setAmount(rs.getDouble("amount"));
        o.setStatus(rs.getString("status"));
        Timestamp ct = rs.getTimestamp("create_time");
        if (ct != null) o.setCreateTime(new java.util.Date(ct.getTime()));
        Timestamp tt = rs.getTimestamp("take_time");
        if (tt != null) o.setTakeTime(new java.util.Date(tt.getTime()));
        Timestamp ft = rs.getTimestamp("finish_time");
        if (ft != null) o.setFinishTime(new java.util.Date(ft.getTime()));
        Timestamp pt = rs.getTimestamp("pay_time");
        if (pt != null) o.setPayTime(new java.util.Date(pt.getTime()));
        o.setPayChannel(rs.getString("pay_channel"));
        o.setTipAmount(rs.getDouble("tip_amount"));
        Timestamp tpt = rs.getTimestamp("tip_time");
        if (tpt != null) o.setTipTime(new java.util.Date(tpt.getTime()));
        try {
            o.setPlayerNickname(rs.getString("player_nick"));
            o.setPeiwanNickname(rs.getString("peiwan_nick"));
        } catch (SQLException ignored) {}
        return o;
    }
}
