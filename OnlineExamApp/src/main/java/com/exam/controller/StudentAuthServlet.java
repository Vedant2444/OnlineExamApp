package com.exam.controller;

import com.exam.dao.StudentDAO;
import com.exam.model.Student;
import com.exam.util.HtmlUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/StudentAuthServlet")
public class StudentAuthServlet extends HttpServlet {
    private final StudentDAO studentDAO = new StudentDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect("student_login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("register".equals(action)) {
            handleRegister(request, response);
        } else if ("login".equals(action)) {
            handleLogin(request, response);
        } else {
            response.sendRedirect("student_login.jsp?error=" + HtmlUtil.urlEncode("Unsupported action"));
        }
    }

    private void handleRegister(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (isBlank(fullName) || isBlank(email) || password == null || password.length() < 4) {
            response.sendRedirect("student_register.jsp?error="
                    + HtmlUtil.urlEncode("Please provide a valid name, email, and password (min 4 characters)."));
            return;
        }
        String cleanEmail = email.trim().toLowerCase();
        if (!cleanEmail.contains("@") || !cleanEmail.contains(".")) {
            response.sendRedirect("student_register.jsp?error="
                    + HtmlUtil.urlEncode("Please enter a valid email address."));
            return;
        }

        Student s = new Student();
        s.setFullName(fullName.trim());
        s.setEmail(cleanEmail);
        s.setPassword(password);

        try {
            if (studentDAO.registerStudent(s)) {
                response.sendRedirect("student_login.jsp?msg="
                        + HtmlUtil.urlEncode("Registration successful! Please login."));
            } else {
                response.sendRedirect("student_register.jsp?error="
                        + HtmlUtil.urlEncode("An account with this email already exists."));
            }
        } catch (SQLException e) {
            getServletContext().log("Student registration failed", e);
            response.sendRedirect("student_register.jsp?error="
                    + HtmlUtil.urlEncode("Unable to connect to the database."));
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (isBlank(email) || password == null || password.isEmpty()) {
            response.sendRedirect("student_login.jsp?error="
                    + HtmlUtil.urlEncode("Email and password are required."));
            return;
        }

        try {
            Student s = studentDAO.loginStudent(email, password);
            if (s != null) {
                HttpSession existing = request.getSession(false);
                if (existing != null) {
                    existing.invalidate();
                }
                HttpSession session = request.getSession(true);
                session.setAttribute("studentId", s.getId());
                session.setAttribute("studentName", s.getFullName());
                session.setAttribute("studentEmail", s.getEmail());
                response.sendRedirect("student_dashboard.jsp");
            } else {
                response.sendRedirect("student_login.jsp?error="
                        + HtmlUtil.urlEncode("Invalid email or password."));
            }
        } catch (SQLException e) {
            getServletContext().log("Student login failed", e);
            response.sendRedirect("student_login.jsp?error="
                    + HtmlUtil.urlEncode("Unable to connect to the database."));
        }
    }

    private boolean isBlank(String value) {
        return value == null || value.trim().isEmpty();
    }
}
