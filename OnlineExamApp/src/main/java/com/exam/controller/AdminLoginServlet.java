package com.exam.controller;

import com.exam.dao.AdminDAO;
import com.exam.util.HtmlUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/AdminLoginServlet")
public class AdminLoginServlet extends HttpServlet {
    private final AdminDAO adminDAO = new AdminDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect("admin_login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String user = request.getParameter("username");
        String pass = request.getParameter("password");

        if (user == null || user.trim().isEmpty() || pass == null || pass.isEmpty()) {
            response.sendRedirect("admin_login.jsp?error=" + HtmlUtil.urlEncode("Username and password are required"));
            return;
        }

        try {
            if (adminDAO.authenticate(user, pass)) {
                HttpSession existing = request.getSession(false);
                if (existing != null) {
                    existing.invalidate();
                }
                HttpSession session = request.getSession(true);
                session.setAttribute("adminUser", user.trim());
                response.sendRedirect("admin_dashboard.jsp");
            } else {
                response.sendRedirect("admin_login.jsp?error=" + HtmlUtil.urlEncode("Invalid credentials"));
            }
        } catch (SQLException e) {
            getServletContext().log("Admin login failed", e);
            response.sendRedirect("admin_login.jsp?error=" + HtmlUtil.urlEncode("Unable to connect to the database"));
        }
    }
}
