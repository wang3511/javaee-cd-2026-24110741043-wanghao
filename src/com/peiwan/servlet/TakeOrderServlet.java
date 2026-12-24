package com.peiwan.servlet;

import com.peiwan.dao.OrderDao;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/** 陪玩接单:只有玩家已付款的订单才能被接 */
@WebServlet("/order/take")
public class TakeOrderServlet extends HttpServlet {
    private OrderDao orderDao = new OrderDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String idStr = req.getParameter("orderId");
        boolean ok = false;
        if (idStr != null) {
            try {
                ok = orderDao.takeOrder(Integer.valueOf(idStr));
            } catch (NumberFormatException ignored) {
            }
        }
        // 接单失败一般是订单还没付款(或已被别人接走)
        resp.sendRedirect(req.getContextPath() + "/order/taken" + (ok ? "?msg=taken" : "?msg=unpaid"));
    }
}
