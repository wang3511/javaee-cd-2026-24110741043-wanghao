package com.peiwan.servlet;

import com.peiwan.dao.OrderDao;
import com.peiwan.dao.UserDao;
import com.peiwan.entity.User;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 玩家打赏陪玩: 服务完成后从玩家余额转给陪玩,金额累计记录在订单上
 * 单笔 1~500 元,只能打赏自己名下已完成的订单
 */
@WebServlet("/order/tip")
public class TipServlet extends HttpServlet {

    private final OrderDao orderDao = new OrderDao();
    private final UserDao userDao = new UserDao();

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
            double amount = parseAmount(req.getParameter("amount"));
            code = orderDao.tip(orderId, loginUser.getId(), amount);
            User fresh = userDao.findById(loginUser.getId());
            if (fresh != null) req.getSession().setAttribute("loginUser", fresh);
        }
        resp.sendRedirect(req.getContextPath() + "/order/detail?id=" + orderId + "&msg=tip_" + code);
    }

    /** 直接 GET 进来不打赏,退回详情页 */
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        Integer orderId = parseInt(req.getParameter("orderId"));
        resp.sendRedirect(req.getContextPath()
                + (orderId == null ? "/order/my" : "/order/detail?id=" + orderId));
    }

    private double parseAmount(String s) {
        if (s == null || s.trim().isEmpty()) return 0;
        try {
            return Double.parseDouble(s.trim());
        } catch (NumberFormatException e) {
            return 0;
        }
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
