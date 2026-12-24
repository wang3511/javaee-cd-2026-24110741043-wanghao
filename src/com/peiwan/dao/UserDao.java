package com.peiwan.dao;

import com.peiwan.entity.PeiwanStat;
import com.peiwan.entity.User;
import com.peiwan.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class UserDao {

    /** 根据用户名密码查询,用于登录 */
    public User findByUsernameAndPassword(String username, String password) {
        String sql = "SELECT * FROM user WHERE username=? AND password=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, password);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /** 根据用户名查询(注册时判断是否重名) */
    public User findByUsername(String username) {
        String sql = "SELECT * FROM user WHERE username=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /** 找回密码:用户名与注册时填写的昵称同时匹配才放行 */
    public User findByUsernameAndNickname(String username, String nickname) {
        String sql = "SELECT * FROM user WHERE username=? AND nickname=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            ps.setString(2, nickname);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    /** 重置密码 */
    public boolean updatePassword(Integer userId, String password) {
        String sql = "UPDATE user SET password=? WHERE id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, password);
            ps.setInt(2, userId);
            return ps.executeUpdate() == 1;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public User findById(Integer id) {
        String sql = "SELECT * FROM user WHERE id=?";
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

    /** 列出所有陪玩(玩家首页用) */
    public List<User> listAllPeiwan() {
        List<User> list = new ArrayList<>();
        String sql = "SELECT * FROM user WHERE role='PEIWAN' ORDER BY price ASC";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) list.add(mapRow(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    /** 注册新用户,成功返回 true */
    public boolean insert(User u) {
        String sql = "INSERT INTO user(username, password, nickname, role, game, price, balance) VALUES(?,?,?,?,?,?,?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, u.getUsername());
            ps.setString(2, u.getPassword());
            ps.setString(3, u.getNickname());
            ps.setString(4, u.getRole());
            ps.setString(5, u.getGame());
            ps.setDouble(6, u.getPrice() == null ? 0 : u.getPrice());
            ps.setDouble(7, u.getBalance() == null ? 0 : u.getBalance());
            return ps.executeUpdate() == 1;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    /** 修改余额(结算用) */
    public void addBalance(Integer userId, double delta) {
        String sql = "UPDATE user SET balance = balance + ? WHERE id=?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setDouble(1, delta);
            ps.setInt(2, userId);
            ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    /** 注销账号:先删该账号相关的评价和订单,再删账号,全过程在一个事务里 */
    public boolean deleteAccount(Integer userId) {
        String delEval = "DELETE FROM evaluation WHERE player_id=? OR peiwan_id=?";
        String delOrder = "DELETE FROM game_order WHERE player_id=? OR peiwan_id=?";
        String delUser = "DELETE FROM user WHERE id=?";
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            try (PreparedStatement ps = conn.prepareStatement(delEval)) {
                ps.setInt(1, userId);
                ps.setInt(2, userId);
                ps.executeUpdate();
            }
            try (PreparedStatement ps = conn.prepareStatement(delOrder)) {
                ps.setInt(1, userId);
                ps.setInt(2, userId);
                ps.executeUpdate();
            }
            boolean ok;
            try (PreparedStatement ps = conn.prepareStatement(delUser)) {
                ps.setInt(1, userId);
                ok = ps.executeUpdate() == 1;
            }
            conn.commit();
            return ok;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback();
                } catch (SQLException ignored) {
                }
            }
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ignored) {
                }
            }
        }
    }

    /** 陪玩列表的统计查询:在账号信息之外带上平均评分、评价数、完成单数与累计收益 */
    private static final String STAT_COLUMNS =
            "SELECT u.id, u.username, u.nickname, u.game, u.price, " +
            "IFNULL((SELECT AVG(e.score) FROM evaluation e WHERE e.peiwan_id=u.id),0) AS avg_score, " +
            "(SELECT COUNT(*) FROM evaluation e WHERE e.peiwan_id=u.id) AS eval_count, " +
            "(SELECT COUNT(*) FROM game_order o WHERE o.peiwan_id=u.id AND o.status IN ('TAKEN','FINISHED','EVALUATED','SETTLED')) AS done_count, " +
            "IFNULL((SELECT SUM(o.amount) FROM game_order o WHERE o.peiwan_id=u.id AND o.status='SETTLED'),0) AS income " +
            "FROM user u WHERE u.role='PEIWAN' ";

    /**
     * 按关键词、擅长游戏与排序方式检索陪玩
     *
     * @param keyword 匹配昵称、账号或擅长游戏,可为空
     * @param game    指定擅长游戏,可为空表示不限
     * @param sort    price(价格升序) / score(评分优先) / hot(接单量优先)
     */
    public List<PeiwanStat> searchPeiwan(String keyword, String game, String sort) {
        StringBuilder sql = new StringBuilder(STAT_COLUMNS);
        List<Object> params = new ArrayList<>();
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (u.nickname LIKE ? OR u.username LIKE ? OR IFNULL(u.game,'') LIKE ?) ");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
        }
        if (game != null && !game.trim().isEmpty()) {
            sql.append("AND u.game=? ");
            params.add(game.trim());
        }
        if ("score".equals(sort)) {
            sql.append("ORDER BY (eval_count>0) DESC, avg_score DESC, eval_count DESC, done_count DESC");
        } else if ("hot".equals(sort)) {
            sql.append("ORDER BY done_count DESC, avg_score DESC, u.price ASC");
        } else {
            sql.append("ORDER BY u.price ASC, avg_score DESC");
        }
        return queryStatList(sql.toString(), params);
    }

    /** 好评榜:有评价的排在前面,再按平均分与接单量排序 */
    public List<PeiwanStat> topPeiwan(int limit) {
        String sql = STAT_COLUMNS +
                "ORDER BY (eval_count>0) DESC, avg_score DESC, eval_count DESC, done_count DESC LIMIT ?";
        List<Object> params = new ArrayList<>();
        params.add(limit);
        return queryStatList(sql, params);
    }

    /** 单个陪玩的统计信息 */
    public PeiwanStat statById(Integer id) {
        String sql = STAT_COLUMNS + "AND u.id=?";
        List<Object> params = new ArrayList<>();
        params.add(id);
        List<PeiwanStat> list = queryStatList(sql, params);
        return list.isEmpty() ? null : list.get(0);
    }

    /** 陪玩擅长游戏的去重列表,用于筛选下拉框 */
    public List<String> listGames() {
        List<String> games = new ArrayList<>();
        String sql = "SELECT DISTINCT game FROM user WHERE role='PEIWAN' AND game IS NOT NULL AND game<>'' ORDER BY game";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) games.add(rs.getString(1));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return games;
    }

    private List<PeiwanStat> queryStatList(String sql, List<Object> params) {
        List<PeiwanStat> list = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    PeiwanStat s = new PeiwanStat();
                    s.setId(rs.getInt("id"));
                    s.setUsername(rs.getString("username"));
                    s.setNickname(rs.getString("nickname"));
                    s.setGame(rs.getString("game"));
                    s.setPrice(rs.getDouble("price"));
                    s.setAvgScore(rs.getDouble("avg_score"));
                    s.setEvalCount(rs.getInt("eval_count"));
                    s.setDoneCount(rs.getInt("done_count"));
                    s.setIncome(rs.getDouble("income"));
                    list.add(s);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    private User mapRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setUsername(rs.getString("username"));
        u.setPassword(rs.getString("password"));
        u.setNickname(rs.getString("nickname"));
        u.setRole(rs.getString("role"));
        u.setGame(rs.getString("game"));
        u.setPrice(rs.getDouble("price"));
        u.setBalance(rs.getDouble("balance"));
        return u;
    }
}
