<%@ page contentType="text/html;charset=UTF-8" %>
<%
    String ctx = request.getContextPath();
    String error = (String) request.getAttribute("error");
    String msg = (String) request.getAttribute("msg");
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>登录 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<div class="auth">
    <div style="text-align:center;margin-bottom:18px">
        <div style="font-size:22px;font-weight:700;color:#166b3d">游戏陪玩平台</div>
        <div class="muted">找陪玩 / 接订单 / 看评价，一个账号搞定</div>
    </div>

    <% if (error != null) { %><div class="flash err"><%=error%></div><% } %>
    <% if (msg != null) { %><div class="flash"><%=msg%></div><% } %>
    <% if (request.getParameter("deleted") != null) { %><div class="flash">账号已注销，该账号及其订单、评价已全部删除。</div><% } %>
    <% if (request.getParameter("deleteErr") != null) { %><div class="flash err">注销失败：用户名或密码不正确。</div><% } %>
    <% if (request.getParameter("reset") != null) { %><div class="flash">密码已重置，请用新密码登录。</div><% } %>
    <% if (request.getParameter("resetErr") != null) { %><div class="flash err">密码重置失败，请稍后重试。</div><% } %>

    <form class="card" method="post" action="<%=ctx%>/login">
        <div class="field">
            <label>用户名</label>
            <input type="text" name="username" required autofocus>
        </div>
        <div class="field">
            <label>密码</label>
            <input type="password" name="password" required>
        </div>
        <button class="btn btn-block" type="submit">登 录</button>
        <p class="muted" style="text-align:center;margin:12px 0 0">
            还没有账号？<a href="<%=ctx%>/register">立即注册</a>　·　<a href="<%=ctx%>/forgot">忘记密码？</a>
        </p>
    </form>

    <div class="card" style="margin-top:14px">
        <div class="row">
            <strong style="font-size:14px">注销账号</strong>
            <a href="#" id="toggleDelete" class="muted" style="text-decoration:none">展开 / 收起</a>
        </div>
        <div id="deletePanel" style="display:none;margin-top:10px">
            <p class="hint" style="color:#b91c1c">注销将永久删除该账号及其全部订单、评价，无法恢复，用户名可被重新注册。</p>
            <form method="post" action="<%=ctx%>/account/delete"
                  onsubmit="return confirm('确定注销该账号？账号及全部订单、评价将被永久删除！')">
                <div class="field">
                    <label>要注销的用户名</label>
                    <input type="text" name="username" required>
                </div>
                <div class="field">
                    <label>密码（验证身份）</label>
                    <input type="password" name="password" required>
                </div>
                <button class="btn btn-cancel btn-block" type="submit">确认注销</button>
            </form>
        </div>
    </div>

    <p class="muted" style="text-align:center;margin-top:14px">测试账号：玩家 player / 123　陪玩 pw01 / 123</p>
</div>
<script>
    document.getElementById('toggleDelete').onclick = function (e) {
        e.preventDefault();
        var p = document.getElementById('deletePanel');
        p.style.display = (p.style.display === 'block') ? 'none' : 'block';
    };
</script>
</body>
</html>
