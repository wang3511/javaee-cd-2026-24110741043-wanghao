<%@ page contentType="text/html;charset=UTF-8" import="java.util.List,com.peiwan.entity.GameOrder" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    List<GameOrder> orders = (List<GameOrder>) request.getAttribute("orders");
    int curPage = (Integer) request.getAttribute("page");
    int pages = (Integer) request.getAttribute("pages");
    int total = (Integer) request.getAttribute("total");
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>可接订单 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/partial/nav.jsp"/>
<div class="container">
    <h1 class="page-title">可接订单</h1>
    <p class="page-sub">共 <%=total%> 笔待接单，每页 6 条。等待超过 60 分钟的订单会被标红提示，请优先处理。</p>

    <% if ("taken".equals(msg)) { %><div class="flash">接单成功，已加入“我接的单”。</div><% } %>

    <% if (orders == null || orders.isEmpty()) { %>
    <div class="empty">暂无待接订单，稍后再来看看。</div>
    <% } else { %>
    <div class="grid">
        <% for (GameOrder o : orders) { %>
        <div class="card">
            <div class="row" style="margin-bottom:8px">
                <strong><%=esc(o.getGame())%></strong>
                <span class="badge <%=o.getStatus()%>"><%=esc(o.getStatusText())%></span>
            </div>
            <div class="kv" style="margin-bottom:12px">
                <dt>订单号</dt><dd><%=esc(o.getOrderNo())%></dd>
                <dt>玩家</dt><dd><%=esc(o.getPlayerNickname())%></dd>
                <dt>时长</dt><dd><%=o.getHours()%> 小时</dd>
                <dt>金额</dt><dd class="price">¥<%=String.format("%.2f", o.getAmount())%></dd>
                <dt>等待</dt>
                <dd>
                    <%=esc(o.getWaitText())%>
                    <% if (o.isOverdue()) { %><span class="badge badge-over" style="margin-left:6px">超时待处理</span><% } %>
                </dd>
            </div>
            <div class="row">
                <span class="muted">下单于 <%=o.getCreateTime() == null ? "" : new java.text.SimpleDateFormat("MM-dd HH:mm").format(o.getCreateTime())%></span>
                <a class="btn" href="<%=ctx%>/order/take?orderId=<%=o.getId()%>">接这一单</a>
            </div>
        </div>
        <% } %>
    </div>
    <% } %>

    <% if (pages > 1) { %>
    <div class="pager">
        <a class="<%=curPage <= 1 ? "disabled" : ""%>" href="<%=ctx%>/order/available?page=<%=curPage - 1%>">上一页</a>
        <% for (int i = 1; i <= pages; i++) {
               if (i == 1 || i == pages || Math.abs(i - curPage) <= 1) { %>
        <a class="<%=i == curPage ? "active" : ""%>" href="<%=ctx%>/order/available?page=<%=i%>"><%=i%></a>
        <%     } else if (Math.abs(i - curPage) == 2) { %>
        <span class="disabled">…</span>
        <%     }
           } %>
        <a class="<%=curPage >= pages ? "disabled" : ""%>" href="<%=ctx%>/order/available?page=<%=curPage + 1%>">下一页</a>
    </div>
    <% } %>
</div>
</body>
</html>
