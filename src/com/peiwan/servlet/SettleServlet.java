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
 * 陪玩结算收款
 * GET  /order/settle?orderId=xx  打开结算确认页,展示金额明细
 * POST /order/settle             确认结算,把订单金额转入陪玩余额
 *
 * 付款已经在下单后由玩家完成(见 PayServlet),所以这里不再扣玩家的钱;
 * 个别老订单如果没有付款时间,仍按原逻辑从玩家余额扣款,保证历史数据能结算。
 */
@WebServlet("/order/settle")
public class SettleServlet extends HttpServlet {
    private OrderDao orderDao = new OrderDao();
    private UserDao userDao = new UserDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User loginUser = (User) req.getSession().getAttribute("loginUser");
        if (loginUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        Integer orderId = parseInt(req.getParameter("orderId"));
        if (orderId == null) {
            resp.sendRedirect(req.getContextPath() + "/order/taken");
            return;
        }
        GameOrder order = orderDao.findById(orderId);
        if (order == null || !order.getPeiwanId().equals(loginUser.getId())) {
            resp.sendRedirect(req.getContextPath() + "/order/taken");
            return;
        }
        if ("SETTLED".equals(order.getStatus())) {
            resp.sendRedirect(req.getContextPath() + "/order/detail?id=" + orderId + "&msg=settle_done");
            return;
        }
        if (!"EVALUATED".equals(order.getStatus())) {
            resp.sendRedirect(req.getContextPath() + "/order/detail?id=" + orderId + "&msg=settle_status");
            return;
        }

        User fresh = userDao.findById(loginUser.getId());
        if (fresh != null) {
            req.getSession().setAttribute("loginUser", fresh);
            loginUser = fresh;
        }
        req.setAttribute("order", order);
        req.setAttribute("me", loginUser);
        req.getRequestDispatcher("/WEB-INF/views/order-settle.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        User loginUser = (User) req.getSession().getAttribute("loginUser");
        if (loginUser == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        Integer orderId = parseInt(req.getParameter("orderId"));
        if (orderId == null) {
            resp.sendRedirect(req.getContextPath() + "/order/taken");
            return;
        }
        GameOrder order = orderDao.findById(orderId);
        if (order == null || !order.getPeiwanId().equals(loginUser.getId())) {
            resp.sendRedirect(req.getContextPath() + "/order/taken");
            return;
        }
        if ("SETTLED".equals(order.getStatus())) {
            resp.sendRedirect(req.getContextPath() + "/order/detail?id=" + orderId + "&msg=settle_done");
            return;
        }
        if (!"EVALUATED".equals(order.getStatus())) {
            resp.sendRedirect(req.getContextPath() + "/order/detail?id=" + orderId + "&msg=settle_status");
            return;
        }

        boolean ok = orderDao.settle(orderId);
        String code = "settle_fail";
        if (ok) {
            // 打赏已经实时进陪玩余额,这里只把订单金额结给陪玩
            userDao.addBalance(order.getPeiwanId(), order.getAmount());
            if (order.getPayTime() == null) {
                // 兼容付款功能上线前的老订单:结算时才从玩家余额扣款
                userDao.addBalance(order.getPlayerId(), -order.getAmount());
            }
            code = "settle_ok";
        }
        User fresh = userDao.findById(loginUser.getId());
        if (fresh != null) req.getSession().setAttribute("loginUser", fresh);
        resp.sendRedirect(req.getContextPath() + "/order/detail?id=" + orderId + "&msg=" + code);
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
