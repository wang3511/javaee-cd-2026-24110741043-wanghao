<%@ page contentType="text/html;charset=UTF-8" import="com.peiwan.entity.GameOrder,com.peiwan.entity.Evaluation,com.peiwan.entity.User" %>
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
    Evaluation e = (Evaluation) request.getAttribute("evaluation");
    User me = (User) request.getAttribute("me");
    Boolean asPlayer = (Boolean) request.getAttribute("asPlayer");
    Boolean asPeiwan = (Boolean) request.getAttribute("asPeiwan");
    boolean playerSide = asPlayer != null && asPlayer;
    boolean peiwanSide = asPeiwan != null && asPeiwan;
    String st = o.getStatus();
    boolean paid = o.isPaid();
    boolean tipped = o.getTipTime() != null;
    boolean takeDone = o.getTakeTime() != null;
    boolean finishDone = o.getFinishTime() != null;
    boolean evalDone = e != null;
    boolean settleDone = "SETTLED".equals(st);
    // 打赏只在服务完成后开放
    boolean tipOpen = playerSide && (finishDone || evalDone || settleDone);
    double myBalance = me == null || me.getBalance() == null ? 0 : me.getBalance();
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>订单详情 - 游戏陪玩平台</title>
    <link rel="stylesheet" href="<%=ctx%>/css/app.css">
</head>
<body>
<jsp:include page="/WEB-INF/views/partial/nav.jsp"/>
<div class="container">
    <p class="muted" style="margin:0 0 10px">
        <a href="<%= playerSide ? ctx + "/order/my" : ctx + "/order/taken" %>">← 返回订单列表</a>
    </p>

    <% if ("created".equals(msg)) { %>
    <div class="flash">订单已创建，请点击下方“立即付款”完成支付，付款后陪玩才能接单。</div>
    <% } else if ("pay_ok".equals(msg)) { %>
    <div class="flash">付款成功，已通知陪玩接单。</div>
    <% } else if ("pay_paid".equals(msg)) { %>
    <div class="flash">该订单已经付过款了，无需重复支付。</div>
    <% } else if ("pay_status".equals(msg)) { %>
    <div class="flash err">该订单已撤销或不在待付款状态，不能再付款。</div>
    <% } else if ("pay_balance".equals(msg)) { %>
    <div class="flash err">余额不足，付款失败。请确认账户余额后再试。</div>
    <% } else if ("pay_noperm".equals(msg)) { %>
    <div class="flash err">只能为自己的订单付款。</div>
    <% } else if ("pay_notfound".equals(msg)) { %>
    <div class="flash err">订单不存在或已被撤销。</div>
    <% } else if ("tip_ok".equals(msg)) { %>
    <div class="flash">打赏成功，金额已转入陪玩余额，感谢你的支持。</div>
    <% } else if ("tip_amount".equals(msg)) { %>
    <div class="flash err">打赏金额需在 1~500 元之间。</div>
    <% } else if ("tip_balance".equals(msg)) { %>
    <div class="flash err">余额不足，打赏失败。</div>
    <% } else if ("tip_status".equals(msg)) { %>
    <div class="flash err">服务完成后才能打赏。</div>
    <% } else if ("tip_noperm".equals(msg)) { %>
    <div class="flash err">只能打赏自己的订单。</div>
    <% } else if ("tip_error".equals(msg) || "pay_error".equals(msg)) { %>
    <div class="flash err">操作失败，请稍后重试。</div>
    <% } else if ("settle_ok".equals(msg)) { %>
    <div class="flash">结算成功，订单金额已转入陪玩余额。</div>
    <% } else if ("settle_done".equals(msg)) { %>
    <div class="flash">该订单已经结算过了，无需重复结算。</div>
    <% } else if ("settle_status".equals(msg)) { %>
    <div class="flash err">订单需要玩家评价后才能结算。</div>
    <% } else if ("settle_fail".equals(msg)) { %>
    <div class="flash err">结算失败，请重启订单页面后再试。</div>
    <% } %>

    <% if (playerSide && !paid) { %>
    <div class="flash err">该订单还未付款，当前余额 ¥<%=money(myBalance)%>，应付 ¥<%=money(o.getAmount())%>。</div>
    <% } %>

    <div class="row" style="margin-bottom:12px">
        <div>
            <h1 class="page-title" style="margin-bottom:2px">订单 <%=esc(o.getOrderNo())%></h1>
            <div class="muted"><%= playerSide ? "我下的单" : "我接的单" %> · <%=esc(o.getGame())%> · <%=o.getHours()%> 小时</div>
        </div>
        <span class="badge <%=st%>" style="font-size:13px;padding:5px 12px"><%=esc(o.getStatusText())%></span>
    </div>

    <div class="cols">
        <div>
            <div class="card">
                <strong>订单信息</strong>
                <dl class="kv" style="margin:12px 0 0">
                    <dt>订单号</dt><dd><%=esc(o.getOrderNo())%></dd>
                    <dt>游戏</dt><dd><%=esc(o.getGame())%></dd>
                    <dt>时长</dt><dd><%=o.getHours()%> 小时</dd>
                    <dt>总金额</dt><dd class="price">¥<%=money(o.getAmount())%></dd>
                    <dt>支付状态</dt>
                    <dd>
                        <% if (paid) { %>
                        <span style="color:#166b3d">已付款</span> <span class="muted"><%=dt(o.getPayTime())%> · <%=esc(o.getPayChannelText())%></span>
                        <% } else { %>
                        <span style="color:#b45309">待付款</span> <span class="muted">· <a href="<%=ctx%>/order/pay?orderId=<%=o.getId()%>">去付款</a></span>
                        <% } %>
                    </dd>
                    <dt>玩家</dt><dd><%=esc(o.getPlayerNickname())%></dd>
                    <dt>陪玩</dt><dd><a href="<%=ctx%>/peiwan/detail?id=<%=o.getPeiwanId()%>"><%=esc(o.getPeiwanNickname())%></a></dd>
                    <dt>下单时间</dt><dd><%=dt(o.getCreateTime())%></dd>
                    <% if (o.getTakeTime() != null) { %><dt>接单时间</dt><dd><%=dt(o.getTakeTime())%></dd><% } %>
                    <% if (o.getFinishTime() != null) { %><dt>完成时间</dt><dd><%=dt(o.getFinishTime())%></dd><% } %>
                    <% if (tipped) { %>
                    <dt>打赏</dt>
                    <dd><span class="price">¥<%=money(o.getTipAmount())%></span> <span class="muted"><%=dt(o.getTipTime())%></span></dd>
                    <% } %>
                    <% if ("PENDING".equals(st)) { %><dt>已等待</dt><dd><%=esc(o.getWaitText())%></dd><% } %>
                </dl>
            </div>

            <div class="card">
                <strong>评价</strong>
                <% if (e == null) { %>
                <p class="muted" style="margin:10px 0 0">
                    <% if ("FINISHED".equals(st)) { %>服务已完成，等待玩家评价。<% } else if ("PENDING".equals(st) || "TAKEN".equals(st)) { %>订单完成后才可评价。<% } else { %>暂无评价内容。<% } %>
                </p>
                <% } else { %>
                <div style="margin-top:10px">
                    <span class="stars"><% for (int i = 0; i < e.getScore(); i++) { %>★<% } %><% for (int i = e.getScore(); i < 5; i++) { %><span style="color:#d8dcd9">★</span><% } %></span>
                    <span class="muted" style="margin-left:8px"><%=e.getScore()%> 分 · <%=dt(e.getCreateTime())%></span>
                    <p style="margin:8px 0 0"><%=esc(e.getContent() == null || e.getContent().isEmpty() ? "（未填写评价内容）" : e.getContent())%></p>
                </div>
                <% } %>
            </div>

            <% if (tipOpen) { %>
            <div class="card">
                <strong>打赏陪玩</strong>
                <p class="muted" style="margin:8px 0 12px">服务不错？给陪玩发个红包吧，打赏会实时转入对方余额，不影响订单结算。</p>
                <form method="post" action="<%=ctx%>/order/tip"
                      onsubmit="return confirm('确认打赏 ¥' + document.getElementById('tipAmount').value + ' 吗？金额将从你的余额扣除。')">
                    <input type="hidden" name="orderId" value="<%=o.getId()%>">
                    <div class="actions" style="margin-bottom:10px">
                        <% int[] quicks = {5, 10, 20, 50};
                           for (int q : quicks) { %>
                        <button type="button" class="btn btn-ghost btn-sm"
                                onclick="document.getElementById('tipAmount').value='<%=q%>';">¥<%=q%></button>
                        <% } %>
                    </div>
                    <div class="field">
                        <label for="tipAmount">打赏金额（1~500 元，当前余额 ¥<%=money(myBalance)%>）</label>
                        <input type="number" id="tipAmount" name="amount" min="1" max="500" step="1" value="10" required>
                    </div>
                    <button type="submit" class="btn btn-warn">打赏 ¥<span id="tipPreview">10</span></button>
                </form>
                <script>
                    var tipInput = document.getElementById('tipAmount');
                    var tipPreview = document.getElementById('tipPreview');
                    tipInput.addEventListener('input', function () {
                        tipPreview.textContent = tipInput.value || '0';
                    });
                </script>
            </div>
            <% } %>
        </div>

        <aside>
            <div class="card">
                <strong>进度</strong>
                <ul class="timeline">
                    <li class="done"><b>玩家下单</b><div class="muted"><%=dt(o.getCreateTime())%></div></li>
                    <li class="<%=paid ? "done" : ""%>"><b>玩家付款</b>
                        <div class="muted"><%=paid ? dt(o.getPayTime()) : "待付款"%></div></li>
                    <li class="<%=takeDone ? "done" : ""%>"><b>陪玩接单</b>
                        <div class="muted"><%=takeDone ? dt(o.getTakeTime()) : "等待接单"%></div></li>
                    <li class="<%=finishDone ? "done" : ""%>"><b>服务完成</b>
                        <div class="muted"><%=finishDone ? dt(o.getFinishTime()) : "未完成"%></div></li>
                    <li class="<%=evalDone ? "done" : ""%>"><b>玩家评价</b>
                        <div class="muted"><%=evalDone ? dt(e.getCreateTime()) : "未评价"%></div></li>
                    <li class="<%=tipped ? "done" : ""%>"><b>玩家打赏</b>
                        <div class="muted"><%=tipped ? dt(o.getTipTime()) + " · ¥" + money(o.getTipAmount()) : "未打赏"%></div></li>
                    <li class="<%=settleDone ? "done" : ""%>"><b>陪玩结算</b>
                        <div class="muted"><%=settleDone ? "已完成，金额已到账" : "未结算"%></div></li>
                </ul>
            </div>

            <div class="card">
                <strong>可用操作</strong>
                <div class="actions" style="margin-top:10px">
                    <% boolean any = false; %>
                    <% if (playerSide && !paid && !"CANCELLED".equals(st)) { any = true; %>
                    <a class="btn btn-warn" href="<%=ctx%>/order/pay?orderId=<%=o.getId()%>">去付款 ¥<%=money(o.getAmount())%></a>
                    <% } %>
                    <% if (playerSide && "PENDING".equals(st)) { any = true; %>
                    <a class="btn btn-cancel" href="<%=ctx%>/order/cancel?orderId=<%=o.getId()%>"
                       onclick="return confirm('确认撤销该订单？<%=paid ? "已付金额会退回你的余额，" : ""%>撤销后状态置为“已撤销”，不可恢复。')">撤销订单</a>
                    <% } %>
                    <% if (playerSide && "FINISHED".equals(st)) { any = true; %>
                    <a class="btn btn-warn" href="<%=ctx%>/order/evaluate?orderId=<%=o.getId()%>">去评价</a>
                    <% } %>
                    <% if (peiwanSide && "TAKEN".equals(st)) { any = true; %>
                    <a class="btn" href="<%=ctx%>/order/complete?orderId=<%=o.getId()%>"
                       onclick="return confirm('确认已完成本次陪玩服务？')">标记完成</a>
                    <% } %>
                    <% if (peiwanSide && "EVALUATED".equals(st)) { any = true; %>
                    <a class="btn btn-warn" href="<%=ctx%>/order/settle?orderId=<%=o.getId()%>">去结算 ¥<%=money(o.getAmount())%></a>
                    <% } %>
                    <% if (!any) { %>
                    <span class="muted">当前没有需要你处理的操作。</span>
                    <% } %>
                </div>
                <% if (peiwanSide && !paid) { %>
                <p class="muted" style="margin:10px 0 0">玩家还未付款，暂不能开始服务。</p>
                <% } %>
            </div>
        </aside>
    </div>
</div>
</body>
</html>
