<%@ page contentType="text/html;charset=UTF-8" import="java.util.List,com.peiwan.entity.PeiwanStat,com.peiwan.entity.Evaluation,com.peiwan.entity.User" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    PeiwanStat p = (PeiwanStat) request.getAttribute("peiwan");
    List<Evaluation> evaluations = (List<Evaluation>) request.getAttribute("evaluations");
    int[] scoreCounts = (int[]) request.getAttribute("scoreCounts");
    Integer evalTotal = (Integer) request.getAttribute("evalTotal");
    User me = (User) session.getAttribute("loginUser");
    boolean canOrder = me != null && me.isPlayer();
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title><%=esc(p.getDisplayName())%> 的主页 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/partial/nav.jsp"/>
<div class="container">
    <p class="muted" style="margin:0 0 10px"><a href="<%=ctx%>/peiwan/list">← 返回陪玩市场</a></p>

    <div class="card">
        <div class="row">
            <div class="peer">
                <div class="avatar" style="width:64px;height:64px;font-size:24px;border-radius:16px"><%=esc(p.getAvatarText())%></div>
                <div>
                    <h1 class="page-title" style="margin-bottom:2px"><%=esc(p.getDisplayName())%></h1>
                    <div class="muted">账号 <%=esc(p.getUsername())%> · 擅长 <%=esc(p.getGame())%></div>
                </div>
            </div>
            <div class="actions">
                <% if (canOrder) { %>
                <a class="btn" href="<%=ctx%>/order/place?peiwanId=<%=p.getId()%>">立即下单</a>
                <% } else { %>
                <span class="muted">仅玩家账号可下单</span>
                <% } %>
            </div>
        </div>
    </div>

    <div class="stat-row">
        <div class="stat"><b class="score"><%=p.isRated() ? "★ " + p.getAvgScoreText() : "—"%></b><span>平均评分</span></div>
        <div class="stat"><b><%=evalTotal == null ? 0 : evalTotal%></b><span>评价条数</span></div>
        <div class="stat"><b><%=p.getDoneCount()%></b><span>完成订单</span></div>
        <div class="stat"><b>¥<%=String.format("%.2f", p.getPrice())%></b><span>每小时单价</span></div>
    </div>

    <div class="cols">
        <div class="card">
            <div class="row" style="margin-bottom:10px">
                <strong>玩家评价</strong>
                <span class="muted">共 <%=evalTotal == null ? 0 : evalTotal%> 条</span>
            </div>
            <% if (evaluations == null || evaluations.isEmpty()) { %>
            <div class="empty">还没有玩家留下评价，完成第一单后就会有评分。</div>
            <% } else {
                   for (Evaluation e : evaluations) {
                       int score = e.getScore() == null ? 0 : e.getScore();
            %>
            <div style="padding:12px 0;border-bottom:1px dashed var(--line)">
                <div class="row">
                    <strong><%=esc(e.getPlayerNickname() == null ? "玩家" : e.getPlayerNickname())%></strong>
                    <span class="stars"><% for (int i = 0; i < score; i++) { %>★<% } %><% for (int i = score; i < 5; i++) { %><span style="color:#d8dcd9">★</span><% } %></span>
                </div>
                <p style="margin:6px 0 0"><%=esc(e.getContent() == null || e.getContent().isEmpty() ? "（未填写评价内容）" : e.getContent())%></p>
                <div class="muted" style="margin-top:4px">
                    <%=e.getCreateTime() == null ? "" : new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(e.getCreateTime())%>
                </div>
            </div>
            <% } } %>
        </div>

        <aside class="card">
            <strong>星级分布</strong>
            <%
                int total = evalTotal == null ? 0 : evalTotal;
                for (int s = 5; s >= 1; s--) {
                    int c = scoreCounts == null ? 0 : scoreCounts[s];
                    int pct = total == 0 ? 0 : (int) Math.round(c * 100.0 / total);
            %>
            <div style="margin-top:10px">
                <div class="row" style="font-size:13px"><span><%=s%> 星</span><span class="muted"><%=c%> 条</span></div>
                <div class="bar"><i style="width:<%=pct%>%"></i></div>
            </div>
            <% } %>
        </aside>
    </div>
</div>
</body>
</html>
