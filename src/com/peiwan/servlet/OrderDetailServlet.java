package com.peiwan.servlet;

import com.peiwan.dao.EvaluationDao;
import com.peiwan.dao.OrderDao;
import com.peiwan.entity.Evaluation;
import com.peiwan.entity.GameOrder;
import com.peiwan.entity.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 订单详情:展示订单信息、状态时间轴与该角色当前可执行的操作
 */
@WebServlet("/order/detail")
public class OrderDetailServlet extends HttpServlet {
    private final OrderDao orderDao = new OrderDao();
    private final EvaluationDao evaluationDao = new EvaluationDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User loginUser = (User) req.getSession().getAttribute("loginUser");
        String idStr = req.getParameter("id");
        int id;
        try {
            id = Integer.parseInt(idStr);
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + (loginUser.isPeiwan() ? "/order/taken" : "/order/my") + "?msg=badid");
            return;
        }
        GameOrder order = orderDao.findById(id);
        boolean isPlayer = order != null && order.getPlayerId().equals(loginUser.getId());
        boolean isPeiwan = order != null && order.getPeiwanId().equals(loginUser.getId());
        if (order == null || (!isPlayer && !isPeiwan)) {
            resp.sendRedirect(req.getContextPath() + (loginUser.isPeiwan() ? "/order/taken" : "/order/my") + "?msg=noperm");
            return;
        }
        Evaluation ev = evaluationDao.findByOrderId(id);

        req.setAttribute("order", order);
        req.setAttribute("evaluation", ev);
        req.setAttribute("asPlayer", isPlayer);
        req.setAttribute("asPeiwan", isPeiwan);
        req.setAttribute("me", loginUser);
        req.getRequestDispatcher("/WEB-INF/views/order-detail.jsp").forward(req, resp);
    }
}
