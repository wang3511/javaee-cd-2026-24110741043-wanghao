<%@ page contentType="text/html;charset=UTF-8" import="com.peiwan.entity.GameOrder" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    GameOrder o = (GameOrder) request.getAttribute("order");
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>评价订单 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/partial/nav.jsp"/>
<div class="container" style="max-width:680px">
    <p class="muted" style="margin:0 0 10px"><a href="<%=ctx%>/order/my">← 返回我的订单</a></p>
    <h1 class="page-title">评价本次陪玩</h1>
    <p class="page-sub">每笔订单只能评价一次，评价后订单进入“待结算”，陪玩结算时转账。</p>

    <div class="card" style="margin-bottom:14px">
        <dl class="kv">
            <dt>订单号</dt><dd><%=esc(o.getOrderNo())%></dd>
            <dt>陪玩</dt><dd><%=esc(o.getPeiwanNickname())%></dd>
            <dt>游戏</dt><dd><%=esc(o.getGame())%> · <%=o.getHours()%> 小时</dd>
            <dt>金额</dt><dd class="price">¥<%=String.format("%.2f", o.getAmount())%></dd>
        </dl>
    </div>

    <form class="card" method="post" action="<%=ctx%>/order/evaluate">
        <input type="hidden" name="orderId" value="<%=o.getId()%>">

        <div class="field">
            <label>评分</label>
            <select name="score" id="score" required>
                <option value="5" selected>★★★★★ 5 分 · 非常满意</option>
                <option value="4">★★★★ 4 分 · 满意</option>
                <option value="3">★★★ 3 分 · 一般</option>
                <option value="2">★★ 2 分 · 不太满意</option>
                <option value="1">★ 1 分 · 不满意</option>
            </select>
        </div>

        <div class="field">
            <label>评价内容（选填，不超过 500 字）</label>
            <textarea name="content" id="content" maxlength="500" placeholder="说说这次陪玩的体验，例如技术、沟通、节奏……"></textarea>
            <div class="hint"><span id="count">0</span> / 500</div>
        </div>

        <div class="actions">
            <button class="btn" type="submit">提交评价</button>
            <a class="btn btn-muted" href="<%=ctx%>/order/my">暂不评价</a>
        </div>
    </form>
</div>
<script>
    (function () {
        var ta = document.getElementById('content');
        var cnt = document.getElementById('count');
        function upd() { cnt.textContent = ta.value.length; }
        ta.addEventListener('input', upd);
        upd();
    })();
</script>
</body>
</html>
