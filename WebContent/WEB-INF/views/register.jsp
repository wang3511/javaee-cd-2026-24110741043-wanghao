<%@ page contentType="text/html;charset=UTF-8" %>
<%
    String ctx = request.getContextPath();
    String error = (String) request.getAttribute("error");
    String vUser = request.getParameter("username");
    String vNick = request.getParameter("nickname");
    String vRole = request.getParameter("role");
    String vGame = request.getParameter("game");
    String vPrice = request.getParameter("price");
    if (vRole == null) vRole = "PLAYER";
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>注册 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<div class="auth" style="max-width:480px">
    <div style="text-align:center;margin-bottom:18px">
        <div style="font-size:22px;font-weight:700;color:#166b3d">注册账号</div>
        <div class="muted">玩家可以下单，陪玩可以接单并结算收款</div>
    </div>

    <% if (error != null) { %><div class="flash err"><%=error%></div><% } %>

    <form class="card" method="post" action="<%=ctx%>/register">
        <div class="field">
            <label>用户名</label>
            <input type="text" name="username" value="<%=vUser == null ? "" : vUser%>" required>
        </div>
        <div class="field">
            <label>密码</label>
            <input type="password" name="password" required>
        </div>
        <div class="field">
            <label>昵称</label>
            <input type="text" name="nickname" value="<%=vNick == null ? "" : vNick%>" placeholder="展示在列表和订单里">
        </div>
        <div class="field">
            <label>账号角色</label>
            <select name="role" id="role">
                <option value="PLAYER" <%= "PLAYER".equals(vRole) ? "selected" : "" %>>玩家（下单选陪玩）</option>
                <option value="PEIWAN" <%= "PEIWAN".equals(vRole) ? "selected" : "" %>>陪玩（接单赚收益）</option>
            </select>
        </div>
        <div id="peiwanFields" style="<%= "PEIWAN".equals(vRole) ? "" : "display:none" %>">
            <div class="field">
                <label>擅长游戏</label>
                <input type="text" name="game" value="<%=vGame == null ? "" : vGame%>" placeholder="例如 王者荣耀">
            </div>
            <div class="field">
                <label>每小时单价（元）</label>
                <input type="number" name="price" min="1" step="0.01" value="<%=vPrice == null ? "" : vPrice%>" placeholder="例如 30">
                <div class="hint">注册为陪玩时这两项必填，后续会展示在陪玩市场。</div>
            </div>
        </div>
        <button class="btn btn-block" type="submit">注 册</button>
        <p class="muted" style="text-align:center;margin:12px 0 0">
            已有账号？<a href="<%=ctx%>/login">返回登录</a>
        </p>
    </form>
</div>
<script>
    document.getElementById('role').addEventListener('change', function () {
        document.getElementById('peiwanFields').style.display = (this.value === 'PEIWAN') ? 'block' : 'none';
    });
</script>
</body>
</html>
