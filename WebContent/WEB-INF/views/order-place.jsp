<%@ page contentType="text/html;charset=UTF-8" import="com.peiwan.entity.User" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    User p = (User) request.getAttribute("peiwan");
    User me = (User) session.getAttribute("loginUser");
    String error = (String) request.getAttribute("error");
    String g = request.getParameter("game");
    if (g == null || g.isEmpty()) g = p.getGame();
    String h = request.getParameter("hours");
    if (h == null || h.isEmpty()) h = "1";
    double price = p.getPrice() == null ? 0 : p.getPrice();
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>下单 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/partial/nav.jsp"/>
<div class="container" style="max-width:720px">
    <p class="muted" style="margin:0 0 10px"><a href="<%=ctx%>/peiwan/detail?id=<%=p.getId()%>">← 返回陪玩主页</a></p>
    <h1 class="page-title">确认下单</h1>
    <p class="page-sub">单价由陪玩资料决定，时长选择 1~24 小时，金额自动计算。</p>

    <% if (error != null) { %><div class="flash err"><%=esc(error)%></div><% } %>

    <div class="card" style="margin-bottom:14px">
        <div class="row">
            <div class="peer">
                <div class="avatar"><%=esc(p.getNickname() == null ? "陪" : p.getNickname().substring(0, 1))%></div>
                <div>
                    <div style="font-weight:700"><%=esc(p.getNickname() == null ? p.getUsername() : p.getNickname())%></div>
                    <div class="muted">擅长 <%=esc(p.getGame())%> · 单价 ¥<%=String.format("%.2f", price)%> / 小时</div>
                </div>
            </div>
            <div class="muted">我的余额：¥<%=String.format("%.2f", me == null || me.getBalance() == null ? 0 : me.getBalance())%></div>
        </div>
    </div>

    <form class="card" method="post" action="<%=ctx%>/order/place">
        <input type="hidden" name="peiwanId" value="<%=p.getId()%>">

        <div class="field">
            <label>游戏项目</label>
            <input type="text" name="game" value="<%=esc(g)%>" required>
            <div class="hint">默认填写陪玩擅长的游戏，可改为本次实际要玩的游戏。</div>
        </div>

        <div class="field">
            <label>陪玩时长（小时）</label>
            <input type="number" name="hours" id="hours" min="1" max="24" step="1" value="<%=esc(h)%>" required>
            <div class="hint">1~24 小时，整数。</div>
        </div>

        <div class="card" style="background:#f9fbfa;box-shadow:none">
            <div class="row">
                <span class="muted">合计金额</span>
                <span class="price" style="font-size:22px">¥<span id="total"><%=String.format("%.2f", price * 1)%></span></span>
            </div>
            <div class="hint">下单不扣款，陪玩结算时由你的余额支付；余额需足够支付本单金额。</div>
        </div>

        <div class="actions" style="margin-top:16px">
            <button class="btn" type="submit">提交订单</button>
            <a class="btn btn-muted" href="<%=ctx%>/peiwan/list">再看看</a>
        </div>
    </form>
</div>
<script>
    (function () {
        var price = <%=price%>;
        var hours = document.getElementById('hours');
        var total = document.getElementById('total');
        function refresh() {
            var h = parseInt(hours.value, 10);
            if (isNaN(h) || h < 1 || h > 24) { total.textContent = '—'; return; }
            total.textContent = (price * h).toFixed(2);
        }
        hours.addEventListener('input', refresh);
        hours.addEventListener('change', refresh);
        refresh();
    })();
</script>
</body>
</html>
