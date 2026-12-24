<%@ page contentType="text/html;charset=UTF-8" %>
<%
    String ctx = request.getContextPath();
    String error = (String) request.getAttribute("error");
    String vUser = (String) request.getAttribute("username");
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>找回密码 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<div class="auth" style="max-width:460px">
    <div style="text-align:center;margin-bottom:18px">
        <div style="font-size:22px;font-weight:700;color:#166b3d">找回密码</div>
        <div class="muted">用用户名和注册时填写的昵称验证身份，验证通过后直接设置新密码</div>
    </div>

    <% if (error != null) { %><div class="flash err"><%=error%></div><% } %>

    <form class="card" method="post" action="<%=ctx%>/forgot">
        <div class="field">
            <label>用户名</label>
            <input type="text" name="username" value="<%=vUser == null ? "" : vUser%>" required autofocus>
        </div>
        <div class="field">
            <label>注册时填写的昵称</label>
            <input type="text" name="nickname" placeholder="例如 小明" required>
            <div class="hint">昵称在注册时填写，忘记可以请管理员在 user 表中查看。</div>
        </div>
        <div class="field">
            <label>新密码</label>
            <input type="password" name="password" required>
            <div class="hint">3~20 位。</div>
        </div>
        <div class="field">
            <label>确认新密码</label>
            <input type="password" name="confirm" required>
        </div>
        <button class="btn btn-block" type="submit">重置密码</button>
        <p class="muted" style="text-align:center;margin:12px 0 0">
            想起来了？<a href="<%=ctx%>/login">返回登录</a>
        </p>
    </form>

    <div class="card" style="margin-top:14px">
        <strong style="font-size:14px">找不到昵称怎么办</strong>
        <p class="hint" style="margin:8px 0 0">
            演示环境可以直接登录 MySQL 查一次：<br>
            SELECT username, nickname FROM user WHERE username='你的用户名';<br>
            查到昵称后回到本页填写即可。
        </p>
    </div>
</div>
</body>
</html>
