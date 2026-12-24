package com.peiwan.servlet;

import com.peiwan.dao.UserDao;
import com.peiwan.entity.PeiwanStat;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 陪玩市场:支持关键词搜索、按擅长游戏筛选、按价格/评分/接单量排序,并附带好评榜
 */
@WebServlet("/peiwan/list")
public class PeiwanListServlet extends HttpServlet {
    private final UserDao userDao = new UserDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String keyword = req.getParameter("keyword");
        String game = req.getParameter("game");
        String sort = req.getParameter("sort");
        if (sort == null || sort.trim().isEmpty()) sort = "price";

        List<PeiwanStat> peiwanList = userDao.searchPeiwan(keyword, game, sort);
        List<PeiwanStat> topList = userDao.topPeiwan(3);
        List<String> games = userDao.listGames();

        req.setAttribute("peiwanList", peiwanList);
        req.setAttribute("topList", topList);
        req.setAttribute("games", games);
        req.setAttribute("keyword", keyword == null ? "" : keyword);
        req.setAttribute("game", game == null ? "" : game);
        req.setAttribute("sort", sort);
        req.getRequestDispatcher("/WEB-INF/views/peiwan-list.jsp").forward(req, resp);
    }
}
