package com.peiwan.servlet;

import com.peiwan.dao.OrderDao;
import com.peiwan.entity.GameOrder;
import com.peiwan.entity.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 玩家"我的订单":支持按状态筛选与分页,顶部统计各状态数量
 */
@WebServlet("/order/my")
public class MyOrderServlet extends HttpServlet {
    private final OrderDao orderDao = new OrderDao();
    private static final int PAGE_SIZE = 5;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User loginUser = (User) req.getSession().getAttribute("loginUser");
        String status = req.getParameter("status");
        if (status == null || status.trim().isEmpty()) status = "ALL";

        int page = parsePositive(req.getParameter("page"), 1);
        int total = orderDao.countByPlayer(loginUser.getId(), status);
        int pages = Math.max(1, (total + PAGE_SIZE - 1) / PAGE_SIZE);
        if (page > pages) page = pages;

        List<GameOrder> orders = orderDao.pageByPlayer(loginUser.getId(), status, (page - 1) * PAGE_SIZE, PAGE_SIZE);

        req.setAttribute("orders", orders);
        req.setAttribute("status", status);
        req.setAttribute("page", page);
        req.setAttribute("pages", pages);
        req.setAttribute("total", total);
        req.setAttribute("pageSize", PAGE_SIZE);
        req.setAttribute("counts", orderDao.countGroupByStatus(loginUser.getId()));
        req.getRequestDispatcher("/WEB-INF/views/order-my.jsp").forward(req, resp);
    }

    private int parsePositive(String value, int fallback) {
        try {
            int v = Integer.parseInt(value);
            return v > 0 ? v : fallback;
        } catch (Exception e) {
            return fallback;
        }
    }
}
