package com.peiwan.entity;

import java.util.Date;

/**
 * 游戏陪玩订单
 * 状态流转: PENDING(待接单) -> TAKEN(已接单) -> FINISHED(已完成) -> EVALUATED(已评价) -> SETTLED(已结算)
 */
public class GameOrder {
    private Integer id;
    private String orderNo;
    private Integer playerId;
    private Integer peiwanId;
    private String game;
    private Integer hours;
    private Double amount;
    private String status;
    private Date createTime;
    private Date takeTime;
    private Date finishTime;
    private Date payTime;      // 玩家付款时间,为空表示还没付款
    private String payChannel; // 支付方式:BALANCE余额 / WECHAT微信(模拟) / ALIPAY支付宝(模拟)
    private Double tipAmount;  // 玩家累计打赏金额
    private Date tipTime;      // 最近一次打赏时间

    // 关联显示用(非数据库字段)
    private String playerNickname;
    private String peiwanNickname;

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public String getOrderNo() { return orderNo; }
    public void setOrderNo(String orderNo) { this.orderNo = orderNo; }

    public Integer getPlayerId() { return playerId; }
    public void setPlayerId(Integer playerId) { this.playerId = playerId; }

    public Integer getPeiwanId() { return peiwanId; }
    public void setPeiwanId(Integer peiwanId) { this.peiwanId = peiwanId; }

    public String getGame() { return game; }
    public void setGame(String game) { this.game = game; }

    public Integer getHours() { return hours; }
    public void setHours(Integer hours) { this.hours = hours; }

    public Double getAmount() { return amount; }
    public void setAmount(Double amount) { this.amount = amount; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Date getCreateTime() { return createTime; }
    public void setCreateTime(Date createTime) { this.createTime = createTime; }

    public Date getTakeTime() { return takeTime; }
    public void setTakeTime(Date takeTime) { this.takeTime = takeTime; }

    public Date getFinishTime() { return finishTime; }
    public void setFinishTime(Date finishTime) { this.finishTime = finishTime; }

    public Date getPayTime() { return payTime; }
    public void setPayTime(Date payTime) { this.payTime = payTime; }

    public String getPayChannel() { return payChannel; }
    public void setPayChannel(String payChannel) { this.payChannel = payChannel; }

    /** 支付方式的中文名 */
    public String getPayChannelText() {
        if ("WECHAT".equals(payChannel)) return "微信支付（模拟）";
        if ("ALIPAY".equals(payChannel)) return "支付宝（模拟）";
        if ("BALANCE".equals(payChannel)) return "余额支付";
        return "未记录";
    }

    public Double getTipAmount() { return tipAmount == null ? 0.0 : tipAmount; }
    public void setTipAmount(Double tipAmount) { this.tipAmount = tipAmount == null ? 0.0 : tipAmount; }

    public Date getTipTime() { return tipTime; }
    public void setTipTime(Date tipTime) { this.tipTime = tipTime; }

    /** 是否已付款 */
    public boolean isPaid() { return payTime != null; }

    /** 是否已打赏 */
    public boolean isTipped() { return getTipAmount() > 0; }

    public String getPlayerNickname() { return playerNickname; }
    public void setPlayerNickname(String playerNickname) { this.playerNickname = playerNickname; }

    public String getPeiwanNickname() { return peiwanNickname; }
    public void setPeiwanNickname(String peiwanNickname) { this.peiwanNickname = peiwanNickname; }

    /** 下单至今等待的分钟数,用于提示订单等待时长 */
    public long getWaitMinutes() {
        if (createTime == null) return 0;
        long diff = System.currentTimeMillis() - createTime.getTime();
        return diff <= 0 ? 0 : diff / 60000L;
    }

    /** 待接单订单是否已等待超过 60 分钟 */
    public boolean isOverdue() {
        return "PENDING".equals(status) && getWaitMinutes() > 60;
    }

    /** 等待时长文字:不足 1 小时显示分钟,否则显示小时 */
    public String getWaitText() {
        long m = getWaitMinutes();
        if (m < 60) return m + " 分钟";
        return (m / 60) + " 小时";
    }

    /** 中文状态名,方便 JSP 显示 */
    public String getStatusText() {
        if (status == null) return "";
        switch (status) {
            case "PENDING":   return "待接单";
            case "TAKEN":     return "已接单";
            case "FINISHED":  return "已完成";
            case "EVALUATED": return "已评价";
            case "SETTLED":   return "已结算";
            case "CANCELLED": return "已撤销";
            default:          return status;
        }
    }
}
