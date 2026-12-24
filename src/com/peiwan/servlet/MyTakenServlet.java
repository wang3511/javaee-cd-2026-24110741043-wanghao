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
 * 陪玩"我接的单":按状态筛选并分页,已接单可标记完成,已评价可结算
 */
@WebServlet("/order/taken")
public class MyTakenServlet extends HttpServlet {
    private final OrderDao orderDao = new OrderDao();
    private static final int PAGE_SIZE = 5;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User loginUser = (User) req.getSession().getAttribute("loginUser");
        String status = req.getParameter("status");
        if (status == null || status.trim().isEmpty()) status = "ALL";

        int page = parsePositive(req.getParameter("page"), 1);
        int total = orderDao.countByPeiwan(loginUser.getId(), status);
        int pages = Math.max(1, (total + PAGE_SIZE - 1) / PAGE_SIZE);
        if (page > pages) page = pages;

        List<GameOrder> orders = orderDao.pageByPeiwan(loginUser.getId(), status, (page - 1) * PAGE_SIZE, PAGE_SIZE);

        req.setAttribute("orders", orders);
        req.setAttribute("status", status);
        req.setAttribute("page", page);
        req.setAttribute("pages", pages);
        req.setAttribute("total", total);
        req.setAttribute("pageSize", PAGE_SIZE);
        req.setAttribute("counts", orderDao.countGroupByStatusForPeiwan(loginUser.getId()));
        req.setAttribute("availableCount", orderDao.countAvailable(loginUser.getId()));
        req.getRequestDispatcher("/WEB-INF/views/order-taken.jsp").forward(req, resp);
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
