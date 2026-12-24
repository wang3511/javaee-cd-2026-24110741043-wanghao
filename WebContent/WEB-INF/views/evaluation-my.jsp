<%@ page contentType="text/html;charset=UTF-8" import="java.util.List,com.peiwan.entity.Evaluation" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    List<Evaluation> evaluations = (List<Evaluation>) request.getAttribute("evaluations");
    int[] scoreCounts = (int[]) request.getAttribute("scoreCounts");
    Integer evalTotalObj = (Integer) request.getAttribute("evalTotal");
    Double avgScore = (Double) request.getAttribute("avgScore");
    int evalTotal = evalTotalObj == null ? 0 : evalTotalObj;
    String avgText = avgScore == null ? "—" : String.format("%.1f", avgScore);
    int goodCount = scoreCounts == null ? 0 : scoreCounts[4] + scoreCounts[5];
    int goodPct = evalTotal == 0 ? 0 : (int) Math.round(goodCount * 100.0 / evalTotal);
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>我的评价 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/partial/nav.jsp"/>
<div class="container">
    <h1 class="page-title">我的评价</h1>
    <p class="page-sub">玩家的每一条评价都会计入主页评分，评分越高越容易被选中。</p>

    <div class="stat-row">
        <div class="stat"><b class="score"><%=avgText%></b><span>平均评分（满分 5）</span></div>
        <div class="stat"><b><%=evalTotal%></b><span>评价条数</span></div>
        <div class="stat"><b><%=goodPct%>%</b><span>好评率（4~5 星）</span></div>
    </div>

    <div class="cols">
        <div class="card">
            <div class="row" style="margin-bottom:10px">
                <strong>评价明细</strong>
                <span class="muted">共 <%=evalTotal%> 条</span>
            </div>
            <% if (evaluations == null || evaluations.isEmpty()) { %>
            <div class="empty">还没有收到评价。完成订单后，玩家的评价会出现在这里。</div>
            <% } else {
                   for (Evaluation e : evaluations) {
                       int s = e.getScore() == null ? 0 : e.getScore();
            %>
            <div style="padding:12px 0;border-bottom:1px dashed var(--line)">
                <div class="row">
                    <div>
                        <strong><%=esc(e.getPlayerNickname() == null ? "玩家" : e.getPlayerNickname())%></strong>
                        <span class="muted" style="margin-left:8px">订单 <%=esc(e.getOrderNo())%></span>
                    </div>
                    <span class="stars"><% for (int i = 0; i < s; i++) { %>★<% } %><% for (int i = s; i < 5; i++) { %><span style="color:#d8dcd9">★</span><% } %></span>
                </div>
                <p style="margin:6px 0 0"><%=esc(e.getContent() == null || e.getContent().isEmpty() ? "（玩家未填写评价内容）" : e.getContent())%></p>
                <div class="muted" style="margin-top:4px">
                    <%=e.getCreateTime() == null ? "" : new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(e.getCreateTime())%>
                </div>
            </div>
            <% } } %>
        </div>

        <aside class="card">
            <strong>星级分布</strong>
            <% for (int s = 5; s >= 1; s--) {
                   int c = scoreCounts == null ? 0 : scoreCounts[s];
                   int pct = evalTotal == 0 ? 0 : (int) Math.round(c * 100.0 / evalTotal);
            %>
            <div style="margin-top:10px">
                <div class="row" style="font-size:13px"><span><%=s%> 星</span><span class="muted"><%=c%> 条</span></div>
                <div class="bar"><i style="width:<%=pct%>%"></i></div>
            </div>
            <% } %>
            <p class="muted" style="margin-top:14px">好评榜按平均分优先排序，评分相同再看评价数量与接单量。</p>
        </aside>
    </div>
</div>
</body>
</html>
