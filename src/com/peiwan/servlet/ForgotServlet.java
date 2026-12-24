package com.peiwan.servlet;

import com.peiwan.dao.UserDao;
import com.peiwan.entity.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 忘记密码:用"用户名 + 注册时填写的昵称"校验身份,校验通过后直接设置新密码
 * 演示系统没有邮箱与短信通道,所以用昵称作为第二重凭证
 */
@WebServlet("/forgot")
public class ForgotServlet extends HttpServlet {

    private final UserDao userDao = new UserDao();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/WEB-INF/views/forgot.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String username = trim(req.getParameter("username"));
        String nickname = trim(req.getParameter("nickname"));
        String password = req.getParameter("password");
        String confirm = req.getParameter("confirm");

        String error = null;
        if (username.isEmpty() || nickname.isEmpty()) {
            error = "用户名与昵称都要填写";
        } else if (password == null || password.length() < 3 || password.length() > 20) {
            error = "新密码长度需为 3~20 位";
        } else if (!password.equals(confirm)) {
            error = "两次输入的新密码不一致";
        }

        User target = error == null ? userDao.findByUsernameAndNickname(username, nickname) : null;
        if (error == null && target == null) {
            error = "用户名与昵称不匹配，请检查后重试";
        }
        if (error != null) {
            req.setAttribute("error", error);
            req.setAttribute("username", username);
            req.getRequestDispatcher("/WEB-INF/views/forgot.jsp").forward(req, resp);
            return;
        }

        boolean ok = userDao.updatePassword(target.getId(), password);
        resp.sendRedirect(req.getContextPath() + "/login?" + (ok ? "reset=1" : "resetErr=1"));
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
