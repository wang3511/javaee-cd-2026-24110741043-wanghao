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
    if (status == null) status = "ALL";
    String msg = request.getParameter("msg");

    String[][] tabs = {
            {"ALL", "全部"},
            {"PENDING", "待接单"},
            {"TAKEN", "服务中"},
            {"FINISHED", "待评价"},
            {"EVALUATED", "待结算"},
            {"SETTLED", "已完成"},
            {"CANCELLED", "已撤销"}
    };
    String[] statusOf = {"PENDING", "TAKEN", "FINISHED", "EVALUATED", "SETTLED", "CANCELLED"};
    String[] labelOf = {"待接单", "服务中", "待评价", "待结算", "已完成", "已撤销"};
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>我的订单 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/partial/nav.jsp"/>
<div class="container">
    <h1 class="page-title">我的订单</h1>
    <p class="page-sub">共 <%=total%> 笔订单，按状态筛选后每页 5 条。</p>

    <% if (request.getParameter("cancelOk") != null) { %><div class="flash">订单已撤销，状态置为“已撤销”，已付款金额已退回你的余额。</div><% } %>
    <% if ("cancelled".equals(msg)) { %><div class="flash">订单已撤销，状态置为“已撤销”，已付款金额已退回你的余额。</div><% } %>
    <% if ("nocancel".equals(msg)) { %><div class="flash err">只有“待接单”的订单可以撤销。</div><% } %>
    <% if ("evaluated".equals(msg)) { %><div class="flash">评价已提交，等待陪玩结算收款。</div><% } %>

    <div class="tabs">
        <% for (String[] t : tabs) {
               String key = t[0];
               int cnt = "ALL".equals(key) ? total : counts[0 + java.util.Arrays.asList(statusOf).indexOf(key)];
        %>
        <a class="<%=key.equals(status) ? "active" : ""%>" href="<%=ctx%>/order/my?status=<%=key%>"><%=t[1]%> <%=cnt%></a>
        <% } %>
    </div>

    <% if (orders == null || orders.isEmpty()) { %>
    <div class="empty">这个状态下还没有订单。<a href="<%=ctx%>/peiwan/list">去陪玩市场看看</a></div>
    <% } else { %>
    <div class="card" style="padding:6px 18px">
        <div class="table-wrap">
            <table>
                <thead>
                <tr>
                    <th>订单号</th><th>陪玩</th><th>游戏</th><th>时长</th><th>金额</th>
                    <th>状态</th><th>下单时间</th><th>操作</th>
                </tr>
                </thead>
                <tbody>
                <% for (GameOrder o : orders) { %>
                <tr>
                    <td><a href="<%=ctx%>/order/detail?id=<%=o.getId()%>"><%=esc(o.getOrderNo())%></a></td>
                    <td><%=esc(o.getPeiwanNickname())%></td>
                    <td><%=esc(o.getGame())%></td>
                    <td><%=o.getHours()%> 小时</td>
                    <td class="num">¥<%=String.format("%.2f", o.getAmount())%></td>
                    <td><span class="badge <%=o.getStatus()%>"><%=esc(o.getStatusText())%></span>
                        <% if (!o.isPaid()) { %><span class="badge" style="background:#fef3c7;color:#92400e">待付款</span><% } %>
                        <% if (o.getTipTime() != null) { %><span class="badge" style="background:#fde8f0;color:#9d174d">已打赏</span><% } %>
                    </td>
                    <td class="muted"><%=o.getCreateTime() == null ? "" : new java.text.SimpleDateFormat("MM-dd HH:mm").format(o.getCreateTime())%></td>
                    <td>
                        <span class="actions">
                            <a class="btn btn-ghost btn-sm" href="<%=ctx%>/order/detail?id=<%=o.getId()%>">详情</a>
                            <% if (!o.isPaid()) { %>
                            <a class="btn btn-warn btn-sm" href="<%=ctx%>/order/pay?orderId=<%=o.getId()%>">去付款</a>
                            <% } %>
                            <% if ("PENDING".equals(o.getStatus())) { %>
                            <a class="btn btn-cancel btn-sm" href="<%=ctx%>/order/cancel?orderId=<%=o.getId()%>"
                               onclick="return confirm('确认撤销该订单？撤销后订单状态置为“已撤销”，不可恢复。')">撤销</a>
                            <% } %>
                            <% if ("FINISHED".equals(o.getStatus())) { %>
                            <a class="btn btn-warn btn-sm" href="<%=ctx%>/order/evaluate?orderId=<%=o.getId()%>">去评价</a>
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
        <a class="<%=curPage <= 1 ? "disabled" : ""%>" href="<%=ctx%>/order/my?status=<%=status%>&page=<%=curPage - 1%>">上一页</a>
        <% for (int i = 1; i <= pages; i++) {
               if (i == 1 || i == pages || Math.abs(i - curPage) <= 1) { %>
        <a class="<%=i == curPage ? "active" : ""%>" href="<%=ctx%>/order/my?status=<%=status%>&page=<%=i%>"><%=i%></a>
        <%     } else if (Math.abs(i - curPage) == 2) { %>
        <span class="disabled">…</span>
        <%     }
           } %>
        <a class="<%=curPage >= pages ? "disabled" : ""%>" href="<%=ctx%>/order/my?status=<%=status%>&page=<%=curPage + 1%>">下一页</a>
    </div>
    <% } %>

    <p class="muted" style="margin-top:16px">流程：下单 → 玩家付款 → 陪玩接单 → 陪玩完成 → 玩家评价（可打赏） → 陪玩结算（订单金额转入陪玩余额，付款时已从玩家余额扣除）。</p>
</div>
</body>
</html>
