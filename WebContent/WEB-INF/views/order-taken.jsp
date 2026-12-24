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
    String status = (String) request.getAttribute("status");
    int curPage = (Integer) request.getAttribute("page");
    int pages = (Integer) request.getAttribute("pages");
    int total = (Integer) request.getAttribute("total");
    int[] counts = (int[]) request.getAttribute("counts");
    Integer availableCount = (Integer) request.getAttribute("availableCount");
    if (status == null) status = "ALL";
    String msg = request.getParameter("msg");

    String[][] tabs = {
            {"ALL", "全部"},
            {"TAKEN", "服务中"},
            {"FINISHED", "待评价"},
            {"EVALUATED", "待结算"},
            {"SETTLED", "已结算"}
    };
    String[] statusOf = {"PENDING", "TAKEN", "FINISHED", "EVALUATED", "SETTLED"};
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>我接的单 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/partial/nav.jsp"/>
<div class="container">
    <h1 class="page-title">我接的单</h1>
    <p class="page-sub">共 <%=total%> 笔，每页 5 条。当前有 <strong><%=availableCount == null ? 0 : availableCount%></strong> 笔待接订单可抢。</p>

    <% if ("taken".equals(msg)) { %><div class="flash">接单成功，请在“服务中”里完成订单。</div><% } %>
    <% if ("unpaid".equals(msg)) { %><div class="flash err">接单失败：该订单还没有付款，或已被其他陪玩接走。</div><% } %>

    <div class="tabs">
        <% for (String[] t : tabs) {
               String key = t[0];
               int cnt;
               if ("ALL".equals(key)) cnt = total;
               else cnt = counts[java.util.Arrays.asList(statusOf).indexOf(key)];
        %>
        <a class="<%=key.equals(status) ? "active" : ""%>" href="<%=ctx%>/order/taken?status=<%=key%>"><%=t[1]%> <%=cnt%></a>
        <% } %>
        <a href="<%=ctx%>/order/available">去抢单 →</a>
    </div>

    <% if (orders == null || orders.isEmpty()) { %>
    <div class="empty">暂无记录，先去<a href="<%=ctx%>/order/available">可接订单</a>抢一单吧。</div>
    <% } else { %>
    <div class="card" style="padding:6px 18px">
        <div class="table-wrap">
            <table>
                <thead>
                <tr>
                    <th>订单号</th><th>玩家</th><th>游戏</th><th>时长</th><th>金额</th>
                    <th>状态</th><th>下单时间</th><th>操作</th>
                </tr>
                </thead>
                <tbody>
                <% for (GameOrder o : orders) { %>
                <tr>
                    <td><a href="<%=ctx%>/order/detail?id=<%=o.getId()%>"><%=esc(o.getOrderNo())%></a></td>
                    <td><%=esc(o.getPlayerNickname())%></td>
                    <td><%=esc(o.getGame())%></td>
                    <td><%=o.getHours()%> 小时</td>
                    <td class="num">¥<%=String.format("%.2f", o.getAmount())%></td>
                    <td><span class="badge <%=o.getStatus()%>"><%=esc(o.getStatusText())%></span></td>
                    <td class="muted"><%=o.getCreateTime() == null ? "" : new java.text.SimpleDateFormat("MM-dd HH:mm").format(o.getCreateTime())%></td>
                    <td>
                        <span class="actions">
                            <a class="btn btn-ghost btn-sm" href="<%=ctx%>/order/detail?id=<%=o.getId()%>">详情</a>
                            <% if ("TAKEN".equals(o.getStatus())) { %>
                            <a class="btn btn-sm" href="<%=ctx%>/order/complete?orderId=<%=o.getId()%>"
                               onclick="return confirm('确认已完成本次陪玩服务？')">标记完成</a>
                            <% } %>
                            <% if ("EVALUATED".equals(o.getStatus())) { %>
                            <a class="btn btn-warn btn-sm" href="<%=ctx%>/order/settle?orderId=<%=o.getId()%>">结算收款</a>
                            <% } %>
                        </span>
                    </td>
                </tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
    <% } %>

    <% if (pages > 1) { %>
    <div class="pager">
        <a class="<%=curPage <= 1 ? "disabled" : ""%>" href="<%=ctx%>/order/taken?status=<%=status%>&page=<%=curPage - 1%>">上一页</a>
        <% for (int i = 1; i <= pages; i++) {
               if (i == 1 || i == pages || Math.abs(i - curPage) <= 1) { %>
        <a class="<%=i == curPage ? "active" : ""%>" href="<%=ctx%>/order/taken?status=<%=status%>&page=<%=i%>"><%=i%></a>
        <%     } else if (Math.abs(i - curPage) == 2) { %>
        <span class="disabled">…</span>
        <%     }
           } %>
        <a class="<%=curPage >= pages ? "disabled" : ""%>" href="<%=ctx%>/order/taken?status=<%=status%>&page=<%=curPage + 1%>">下一页</a>
    </div>
    <% } %>
</div>
</body>
</html>
