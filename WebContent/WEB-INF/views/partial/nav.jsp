<%@ page pageEncoding="UTF-8" import="com.peiwan.entity.User" %>
<%
    User navUser = (User) session.getAttribute("loginUser");
    String ctx = request.getContextPath();
%>
<header class="topbar">
    <div class="wrap">
        <a class="brand" href="<%=ctx%>/peiwan/list">游戏陪玩平台<span>peiwan</span></a>
        <nav>
            <% if (navUser != null && navUser.isPlayer()) { %>
            <a href="<%=ctx%>/peiwan/list">陪玩市场</a>
            <a href="<%=ctx%>/order/my">我的订单</a>
            <% } else if (navUser != null) { %>
            <a href="<%=ctx%>/order/available">可接订单</a>
            <a href="<%=ctx%>/order/taken">我接的单</a>
            <a href="<%=ctx%>/evaluation/my">我的评价</a>
            <a href="<%=ctx%>/peiwan/list">陪玩市场</a>
            <% } %>
            <% if (navUser != null) { %>
            <span class="balance"><%= navUser.getNickname() == null || navUser.getNickname().isEmpty() ? navUser.getUsername() : navUser.getNickname() %> · 余额 ¥<%= String.format("%.2f", navUser.getBalance() == null ? 0 : navUser.getBalance()) %></span>
            <a href="<%=ctx%>/logout">退出</a>
            <% } %>
        </nav>
    </div>
</header>
