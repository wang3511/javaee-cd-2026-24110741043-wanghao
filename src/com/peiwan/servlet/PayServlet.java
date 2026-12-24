package com.peiwan.servlet;

import com.peiwan.dao.OrderDao;
import com.peiwan.dao.UserDao;
import com.peiwan.entity.GameOrder;
import com.peiwan.entity.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 玩家支付订单
 * GET  /order/pay?orderId=xx  打开付款页,展示金额明细和支付方式
 * POST /order/pay             确认付款:从余额扣款,订单标记为已付款后陪玩才能接单
 */
@WebServlet("/order/pay")
public class PayServlet extends HttpServlet {

    private final OrderDao orderDao = new OrderDao();
    private final UserDao userDao = new UserDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User loginUser = (User) req.getSession().getAttribute("loginUser");
        if (loginUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        Integer orderId = parseInt(req.getParameter("orderId"));
        if (orderId == null) {
            resp.sendRedirect(req.getContextPath() + "/order/my");
            return;
        }
        GameOrder order = orderDao.findById(orderId);
        if (order == null || !order.getPlayerId().equals(loginUser.getId())) {
            resp.sendRedirect(req.getContextPath() + "/order/my");
            return;
        }
        if (order.isPaid()) {
            resp.sendRedirect(req.getContextPath() + "/order/detail?id=" + orderId + "&msg=pay_paid");
            return;
        }
        if (!"PENDING".equals(order.getStatus())) {
            resp.sendRedirect(req.getContextPath() + "/order/detail?id=" + orderId);
            return;
        }

        User fresh = userDao.findById(loginUser.getId());
        if (fresh != null) {
            req.getSession().setAttribute("loginUser", fresh);
            loginUser = fresh;
        }
        req.setAttribute("order", order);
        req.setAttribute("me", loginUser);
        req.getRequestDispatcher("/WEB-INF/views/order-pay.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User loginUser = (User) req.getSession().getAttribute("loginUser");
        Integer orderId = parseInt(req.getParameter("orderId"));
        if (loginUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        if (orderId == null) {
            resp.sendRedirect(req.getContextPath() + "/order/my?msg=badid");
            return;
        }

        String code = "noperm";
        if (loginUser.isPlayer()) {
            code = orderDao.pay(orderId, loginUser.getId(), req.getParameter("channel"));
            // 余额在数据库里变了,刷新一下会话里的用户,顶部余额才会同步
            User fresh = userDao.findById(loginUser.getId());
            if (fresh != null) req.getSession().setAttribute("loginUser", fresh);
        }
        resp.sendRedirect(req.getContextPath() + "/order/detail?id=" + orderId + "&msg=pay_" + code);
    }

    private Integer parseInt(String s) {
        if (s == null || s.trim().isEmpty()) return null;
        try {
            return Integer.valueOf(s.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
