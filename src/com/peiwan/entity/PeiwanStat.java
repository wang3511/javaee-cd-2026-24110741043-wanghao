package com.peiwan.entity;

/**
 * 陪玩展示统计:在 user 字段之外,附带评分与接单量等聚合数据,供列表、榜单、主页使用
 */
public class PeiwanStat {
    private Integer id;
    private String username;
    private String nickname;
    private String game;
    private Double price;
    private Double avgScore;   // 平均评分,无评价为 0
    private Integer evalCount; // 收到的评价条数
    private Integer doneCount; // 已接单并完成过的订单数(TAKEN 及之后的状态)
    private Double income;     // 已结算收益

    public Integer getId() { return id; }
    public void setId(Integer id) { this.id = id; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getNickname() { return nickname; }
    public void setNickname(String nickname) { this.nickname = nickname; }

    public String getGame() { return game; }
    public void setGame(String game) { this.game = game; }

    public Double getPrice() { return price; }
    public void setPrice(Double price) { this.price = price; }

    public Double getAvgScore() { return avgScore; }
    public void setAvgScore(Double avgScore) { this.avgScore = avgScore; }

    public Integer getEvalCount() { return evalCount; }
    public void setEvalCount(Integer evalCount) { this.evalCount = evalCount; }

    public Integer getDoneCount() { return doneCount; }
    public void setDoneCount(Integer doneCount) { this.doneCount = doneCount; }

    public Double getIncome() { return income; }
    public void setIncome(Double income) { this.income = income; }

    /** 显示名:优先昵称 */
    public String getDisplayName() {
        return (nickname == null || nickname.trim().isEmpty()) ? username : nickname;
    }

    /** 头像文字:取显示名第一个字 */
    public String getAvatarText() {
        String name = getDisplayName();
        return name == null || name.isEmpty() ? "陪" : name.substring(0, 1);
    }

    /** 是否有评分可展示 */
    public boolean isRated() {
        return evalCount != null && evalCount > 0 && avgScore != null && avgScore > 0;
    }

    /** 平均分保留一位小数 */
    public String getAvgScoreText() {
        if (!isRated()) return "暂无评分";
        return String.format("%.1f", avgScore);
    }

    /** 评分星级宽度百分比,用于页面上用条形展示 */
    public int getScorePercent() {
        if (!isRated()) return 0;
        return (int) Math.round(avgScore / 5.0 * 100);
    }
}
