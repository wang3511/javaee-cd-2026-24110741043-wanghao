<%@ page contentType="text/html;charset=UTF-8" import="java.util.List,com.peiwan.entity.PeiwanStat" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    List<PeiwanStat> peiwanList = (List<PeiwanStat>) request.getAttribute("peiwanList");
    List<PeiwanStat> topList = (List<PeiwanStat>) request.getAttribute("topList");
    List<String> games = (List<String>) request.getAttribute("games");
    String keyword = (String) request.getAttribute("keyword");
    String game = (String) request.getAttribute("game");
    String sort = (String) request.getAttribute("sort");
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>陪玩市场 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/partial/nav.jsp"/>
<div class="container">
    <h1 class="page-title">陪玩市场</h1>
    <p class="page-sub">按评分与接单量挑选陪玩，也可以直接搜索游戏名称或陪玩昵称。</p>

    <form class="filters" method="get" action="<%=ctx%>/peiwan/list">
        <input type="text" name="keyword" value="<%=esc(keyword)%>" placeholder="搜索陪玩昵称、账号或游戏">
        <select name="game">
            <option value="">全部游戏</option>
            <% if (games != null) for (String g : games) { %>
            <option value="<%=esc(g)%>" <%=g.equals(game) ? "selected" : ""%>><%=esc(g)%></option>
            <% } %>
        </select>
        <select name="sort">
            <option value="price" <%= "price".equals(sort) ? "selected" : "" %>>价格从低到高</option>
            <option value="score" <%= "score".equals(sort) ? "selected" : "" %>>评分优先</option>
            <option value="hot" <%= "hot".equals(sort) ? "selected" : "" %>>接单量优先</option>
        </select>
        <button class="btn" type="submit">筛选</button>
        <a class="btn btn-muted" href="<%=ctx%>/peiwan/list">重置</a>
    </form>

    <div class="cols">
        <div>
            <% if ("notfound".equals(msg)) { %>
            <div class="flash err">该陪玩不存在或已注销。</div>
            <% } %>
            <% if (peiwanList == null || peiwanList.isEmpty()) { %>
            <div class="empty">没有符合条件的陪玩，换个关键词或清空筛选条件试试。</div>
            <% } else { %>
            <div class="grid">
                <% for (PeiwanStat p : peiwanList) { %>
                <div class="card">
                    <div class="peer" style="margin-bottom:12px">
                        <div class="avatar"><%=esc(p.getAvatarText())%></div>
                        <div class="who">
                            <div style="font-weight:700;font-size:16px"><%=esc(p.getDisplayName())%></div>
                            <div class="muted">擅长 <%=esc(p.getGame())%></div>
                        </div>
                    </div>
                    <div class="row" style="margin-bottom:6px">
                        <% if (p.isRated()) { %>
                        <span class="score">★ <%=p.getAvgScoreText()%> <span class="muted">/ 5 · <%=p.getEvalCount()%> 条评价</span></span>
                        <% } else { %>
                        <span class="muted">暂无评分</span>
                        <% } %>
                        <span class="muted">完成 <%=p.getDoneCount()%> 单</span>
                    </div>
                    <div class="bar" style="margin-bottom:12px"><i style="width:<%=p.getScorePercent()%>%"></i></div>
                    <div class="row">
                        <span class="price">¥<%=String.format("%.2f", p.getPrice())%><small> / 小时</small></span>
                        <span class="actions">
                            <a class="btn btn-ghost btn-sm" href="<%=ctx%>/peiwan/detail?id=<%=p.getId()%>">查看主页</a>
                            <a class="btn btn-sm" href="<%=ctx%>/order/place?peiwanId=<%=p.getId()%>">立即下单</a>
                        </span>
                    </div>
                </div>
                <% } %>
            </div>
            <% } %>
        </div>

        <aside class="card">
            <div class="row" style="margin-bottom:6px">
                <strong>好评榜</strong>
                <span class="muted">平均分优先</span>
            </div>
            <% if (topList == null || topList.isEmpty()) { %>
            <p class="muted">还没有陪玩上榜。</p>
            <% } else {
                   int rankNo = 1;
                   for (PeiwanStat t : topList) { %>
            <div class="rank">
                <div class="no"><%=rankNo++%></div>
                <div class="who" style="flex:1;min-width:0">
                    <div style="font-weight:600"><%=esc(t.getDisplayName())%></div>
                    <div class="muted">
                        <% if (t.isRated()) { %>★ <%=t.getAvgScoreText()%> · <%=t.getEvalCount()%> 条评价<% } else { %>暂无评分 · 完成 <%=t.getDoneCount()%> 单<% } %>
                    </div>
                </div>
                <a class="btn btn-ghost btn-sm" href="<%=ctx%>/peiwan/detail?id=<%=t.getId()%>">主页</a>
            </div>
            <% } } %>
            <p class="muted" style="margin-top:12px">下单后由陪玩接单，服务完成并评价后，陪玩在订单里结算收款。</p>
        </aside>
    </div>
</div>
</body>
</html>
