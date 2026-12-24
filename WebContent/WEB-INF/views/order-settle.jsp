<%@ page contentType="text/html;charset=UTF-8" import="com.peiwan.entity.GameOrder,com.peiwan.entity.User" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
    private String dt(java.util.Date d) {
        return d == null ? "" : new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(d);
    }
    private String money(double v) {
        return String.format("%.2f", v);
    }
%>
<%
    String ctx = request.getContextPath();
    GameOrder o = (GameOrder) request.getAttribute("order");
    User me = (User) request.getAttribute("me");
    double amount = o.getAmount();
    double tip = o.getTipAmount();
    double balance = me == null || me.getBalance() == null ? 0 : me.getBalance();
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>结算收款 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/partial/nav.jsp"/>
<div class="container">
    <p class="muted" style="margin:0 0 10px">
        <a href="<%=ctx%>/order/taken">← 返回我接的单</a>
        &nbsp;·&nbsp;<a href="<%=ctx%>/order/detail?id=<%=o.getId()%>">查看订单详情</a>
    </p>

    <div class="row" style="margin-bottom:12px">
        <div>
            <h1 class="page-title" style="margin-bottom:2px">结算收款</h1>
            <div class="muted">订单 <%=esc(o.getOrderNo())%> · <%=esc(o.getGame())%> · <%=o.getHours()%> 小时</div>
        </div>
        <span class="badge <%=o.getStatus()%>" style="font-size:13px;padding:5px 12px"><%=esc(o.getStatusText())%></span>
    </div>

    <div class="flash">玩家已评价，可以结算了。确认后订单金额会立即转入你的余额。</div>

    <div class="cols">
        <div>
            <div class="card">
                <strong>订单信息</strong>
                <dl class="kv" style="margin:12px 0 0">
                    <dt>订单号</dt><dd><%=esc(o.getOrderNo())%></dd>
                    <dt>玩家</dt><dd><%=esc(o.getPlayerNickname())%></dd>
                    <dt>游戏</dt><dd><%=esc(o.getGame())%></dd>
                    <dt>时长</dt><dd><%=o.getHours()%> 小时</dd>
                    <dt>付款时间</dt><dd><%=o.isPaid() ? dt(o.getPayTime()) : "未付款" %></dd>
                    <dt>完成时间</dt><dd><%=dt(o.getFinishTime())%></dd>
                </dl>
            </div>

            <div class="card">
                <strong>金额明细</strong>
                <dl class="kv" style="margin:12px 0 0">
                    <dt>订单金额</dt><dd class="price">¥<%=money(amount)%></dd>
                    <dt>玩家打赏</dt>
                    <dd>
                        <% if (tip > 0) { %>
                        <span class="price">¥<%=money(tip)%></span>
                        <span class="muted">已于 <%=dt(o.getTipTime())%> 直接到账，不重复计入本次结算</span>
                        <% } else { %>
                        <span class="muted">无</span>
                        <% } %>
                    </dd>
                    <dt>本次结算</dt><dd class="price" style="font-size:18px">¥<%=money(amount)%></dd>
                    <dt>结算前余额</dt><dd>¥<%=money(balance)%></dd>
                    <dt>结算后余额</dt><dd style="font-weight:700;color:#166b3d">¥<%=money(balance + amount)%></dd>
                </dl>
            </div>
        </div>

        <aside>
            <div class="card">
                <strong>确认结算</strong>
                <p class="muted" style="margin:10px 0 14px">
                    结算后订单状态变为「已完成」，¥<%=money(amount)%> 立即转入你的余额，操作不可撤回。
                </p>
                <form method="post" action="<%=ctx%>/order/settle"
                      onsubmit="return confirm('确认结算 ¥<%=money(amount)%> ？金额将转入你的余额。')">
                    <input type="hidden" name="orderId" value="<%=o.getId()%>">
                    <button type="submit" class="btn btn-warn btn-block">确认结算 ¥<%=money(amount)%></button>
                </form>
                <p class="muted" style="margin:12px 0 0">
                    <a href="<%=ctx%>/order/detail?id=<%=o.getId()%>">先看看订单详情</a>
                </p>
            </div>

            <div class="card">
                <strong>我的余额</strong>
                <p class="price" style="font-size:22px;margin:10px 0 0">¥<%=money(balance)%></p>
            </div>
        </aside>
    </div>
</div>
</body>
</html>
