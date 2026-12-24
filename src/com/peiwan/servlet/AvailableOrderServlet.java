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
 * 陪玩"可接订单":分页展示指定给自己的待接单订单,超过 1 小时未接单会被标记为等待超时
 */
@WebServlet("/order/available")
public class AvailableOrderServlet extends HttpServlet {
    private final OrderDao orderDao = new OrderDao();
    private static final int PAGE_SIZE = 6;

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User loginUser = (User) req.getSession().getAttribute("loginUser");

        int page = 1;
        try {
            page = Integer.parseInt(req.getParameter("page"));
            if (page < 1) page = 1;
        } catch (Exception ignored) {
        }
        int total = orderDao.countAvailable(loginUser.getId());
        int pages = Math.max(1, (total + PAGE_SIZE - 1) / PAGE_SIZE);
        if (page > pages) page = pages;

        List<GameOrder> orders = orderDao.pageAvailable(loginUser.getId(), (page - 1) * PAGE_SIZE, PAGE_SIZE);

        req.setAttribute("orders", orders);
        req.setAttribute("page", page);
        req.setAttribute("pages", pages);
        req.setAttribute("total", total);
        req.setAttribute("pageSize", PAGE_SIZE);
        req.getRequestDispatcher("/WEB-INF/views/order-available.jsp").forward(req, resp);
    }
}
