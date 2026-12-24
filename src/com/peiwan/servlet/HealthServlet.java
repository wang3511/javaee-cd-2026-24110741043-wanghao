package com.peiwan.servlet;

import com.peiwan.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Statement;
import java.text.SimpleDateFormat;
import java.util.Date;

/**
 * 部署健康检查入口: GET /health
 * 尝试获取一次真实 JDBC 连接并查询 user 表,用于部署后快速判断"应用有没有起来、库连没连上"。
 * 已在 AuthFilter 白名单中放行,不需要登录即可访问。
 */
@WebServlet("/health")
public class HealthServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        resp.setContentType("text/plain;charset=UTF-8");
        resp.setCharacterEncoding("UTF-8");
        PrintWriter out = resp.getWriter();
        String now = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date());

        long start = System.currentTimeMillis();
        try (Connection conn = DBUtil.getConnection();
             Statement st = conn.createStatement();
             ResultSet rs = st.executeQuery("SELECT COUNT(*) FROM user")) {
            rs.next();
            out.println("app: up");
            out.println("db: up");
            out.println("users: " + rs.getInt(1));
            out.println("url: " + DBUtil.getUrlForHealth());
            out.println("latency: " + (System.currentTimeMillis() - start) + "ms");
            out.println("time: " + now);
        } catch (Exception e) {
            out.println("app: up");
            out.println("db: down");
            out.println("error: " + e.getClass().getSimpleName() + ": " + e.getMessage());
            out.println("url: " + DBUtil.getUrlForHealth());
            out.println("time: " + now);
        }
    }
}
