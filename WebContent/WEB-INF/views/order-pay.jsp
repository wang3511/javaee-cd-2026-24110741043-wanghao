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
    double balance = me == null || me.getBalance() == null ? 0 : me.getBalance();
    boolean enough = balance + 0.001 >= amount;
    double unitPrice = o.getHours() > 0 ? amount / o.getHours() : amount;
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>支付订单 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/partial/nav.jsp"/>
<div class="container">
    <p class="muted" style="margin:0 0 10px">
        <a href="<%=ctx%>/order/my">← 返回我的订单</a>
        &nbsp;·&nbsp;<a href="<%=ctx%>/order/detail?id=<%=o.getId()%>">查看订单详情</a>
    </p>

    <div class="row" style="margin-bottom:12px">
        <div>
            <h1 class="page-title" style="margin-bottom:2px">支付订单</h1>
            <div class="muted">订单 <%=esc(o.getOrderNo())%> · <%=esc(o.getGame())%> · <%=o.getHours()%> 小时</div>
        </div>
        <span class="badge" style="background:#fef3c7;color:#92400e;font-size:13px;padding:5px 12px">待付款</span>
    </div>

    <% if (!enough) { %>
    <div class="flash err">余额不足：可用余额 ¥<%=money(balance)%>，本单应付 ¥<%=money(amount)%>。可以先撤销订单，改成更短的时长再下单。</div>
    <% } %>

    <div class="cols">
        <div>
            <div class="card">
                <strong>订单信息</strong>
                <dl class="kv" style="margin:12px 0 0">
                    <dt>订单号</dt><dd><%=esc(o.getOrderNo())%></dd>
                    <dt>陪玩</dt><dd><%=esc(o.getPeiwanNickname())%></dd>
                    <dt>游戏</dt><dd><%=esc(o.getGame())%></dd>
                    <dt>时长</dt><dd><%=o.getHours()%> 小时</dd>
                    <dt>下单时间</dt><dd><%=dt(o.getCreateTime())%></dd>
                </dl>
            </div>

            <div class="card">
                <strong>金额明细</strong>
                <dl class="kv" style="margin:12px 0 0">
                    <dt>单价</dt><dd>¥<%=money(unitPrice)%> / 小时</dd>
                    <dt>小计</dt><dd>¥<%=money(unitPrice)%> × <%=o.getHours()%> 小时</dd>
                    <dt>优惠</dt><dd class="muted">无</dd>
                    <dt>应付金额</dt><dd class="price" style="font-size:20px">¥<%=money(amount)%></dd>
                </dl>
            </div>

            <div class="card">
                <strong>支付方式</strong>
                <form id="payForm" method="post" action="<%=ctx%>/order/pay"
                      onsubmit="return confirm('确认支付 ¥<%=money(amount)%> ？（' + document.querySelector('input[name=channel]:checked').dataset.label + '）')">
                    <input type="hidden" name="orderId" value="<%=o.getId()%>">

                    <label class="pay-item" style="display:flex;gap:10px;align-items:flex-start;padding:12px;border:1px solid var(--line);border-radius:10px;margin:12px 0 0;<%=enough ? "" : "opacity:.55"%>">
                        <input type="radio" name="channel" value="BALANCE" data-label="余额支付"
                               <%=enough ? "checked" : "disabled"%>>
                        <span>
                            <b>余额支付</b>
                            <span class="muted" style="display:block">可用余额 ¥<%=money(balance)%>，支付后剩余 ¥<%=money(balance - amount)%></span>
                        </span>
                    </label>

                    <label class="pay-item" style="display:flex;gap:10px;align-items:flex-start;padding:12px;border:1px solid var(--line);border-radius:10px;margin:10px 0 0">
                        <input type="radio" name="channel" value="WECHAT" data-label="微信支付（模拟）" <%=enough ? "" : "checked"%>>
                        <span>
                            <b>微信支付</b>
                            <span class="muted" style="display:block">演示环境模拟渠道，仍从演示余额扣除，不接真实支付</span>
                        </span>
                    </label>

                    <label class="pay-item" style="display:flex;gap:10px;align-items:flex-start;padding:12px;border:1px solid var(--line);border-radius:10px;margin:10px 0 0">
                        <input type="radio" name="channel" value="ALIPAY" data-label="支付宝（模拟）">
                        <span>
                            <b>支付宝</b>
                            <span class="muted" style="display:block">演示环境模拟渠道，仍从演示余额扣除，不接真实支付</span>
                        </span>
                    </label>
                </form>
            </div>
        </div>

        <aside>
            <div class="card">
                <strong>应付金额</strong>
                <p class="price" style="font-size:26px;margin:8px 0 0">¥<%=money(amount)%></p>
                <p class="muted" style="margin:8px 0 14px">支付成功后订单进入“待接单”，陪玩才能接单。撤销订单时金额会原路退回余额。</p>
                <button type="submit" form="payForm" class="btn btn-warn btn-block"
                        <%=enough ? "" : "disabled"%>>确认支付 ¥<%=money(amount)%></button>
                <% if (!enough) { %>
                <p class="muted" style="margin:12px 0 0;color:#b91c1c">余额不足，暂时无法支付。</p>
                <% } %>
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
