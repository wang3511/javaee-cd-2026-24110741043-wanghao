package com.peiwan.servlet;

import com.peiwan.dao.EvaluationDao;
import com.peiwan.dao.UserDao;
import com.peiwan.entity.Evaluation;
import com.peiwan.entity.PeiwanStat;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 陪玩个人主页:展示评分、接单量、累计收益与最近评价,可直接下单
 */
@WebServlet("/peiwan/detail")
public class PeiwanDetailServlet extends HttpServlet {
    private final UserDao userDao = new UserDao();
    private final EvaluationDao evaluationDao = new EvaluationDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String idStr = req.getParameter("id");
        if (idStr == null) {
            resp.sendRedirect(req.getContextPath() + "/peiwan/list");
            return;
        }
        int id;
        try {
            id = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            resp.sendRedirect(req.getContextPath() + "/peiwan/list");
            return;
        }
        PeiwanStat stat = userDao.statById(id);
        if (stat == null) {
            resp.sendRedirect(req.getContextPath() + "/peiwan/list?msg=notfound");
            return;
        }
        List<Evaluation> evaluations = evaluationDao.pageByPeiwan(id, 0, 20);

        req.setAttribute("peiwan", stat);
        req.setAttribute("evaluations", evaluations);
        req.setAttribute("scoreCounts", evaluationDao.countByScore(id));
        req.setAttribute("evalTotal", evaluationDao.countByPeiwan(id));
        req.getRequestDispatcher("/WEB-INF/views/peiwan-detail.jsp").forward(req, resp);
    }
}
