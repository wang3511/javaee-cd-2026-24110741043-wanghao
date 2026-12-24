package com.peiwan.servlet;

import com.peiwan.dao.EvaluationDao;
import com.peiwan.entity.Evaluation;
import com.peiwan.entity.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 陪玩"我的评价":汇总平均分、星级分布与全部评价内容
 */
@WebServlet("/evaluation/my")
public class MyEvaluationServlet extends HttpServlet {
    private final EvaluationDao evaluationDao = new EvaluationDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User loginUser = (User) req.getSession().getAttribute("loginUser");
        Integer id = loginUser.getId();

        List<Evaluation> list = evaluationDao.listByPeiwan(id);
        int[] counts = evaluationDao.countByScore(id);
        int total = 0;
        for (int i = 1; i <= 5; i++) total += counts[i];

        req.setAttribute("evaluations", list);
        req.setAttribute("scoreCounts", counts);
        req.setAttribute("evalTotal", total);
        req.setAttribute("avgScore", evaluationDao.avgScore(id));
        req.getRequestDispatcher("/WEB-INF/views/evaluation-my.jsp").forward(req, resp);
    }
}
