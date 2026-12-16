<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.exam.util.HtmlUtil" %>
<%
    if (session.getAttribute("studentId") != null) {
        response.sendRedirect("student_dashboard.jsp");
        return;
    }
    String msg = request.getParameter("msg");
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Login - Online Examination System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<div class="container d-flex justify-content-center align-items-center vh-100">
    <div class="card border-0 shadow-sm p-4" style="width: 100%; max-width: 400px;">
        <h3 class="text-center mb-1">Student Login</h3>
        <p class="text-muted text-center small mb-4">Access your quizzes and performance reports</p>

        <% if (msg != null && !msg.isBlank()) { %>
            <div class="alert alert-success py-2"><%= HtmlUtil.escapeHtml(msg) %></div>
        <% } %>
        <% if (error != null && !error.isBlank()) { %>
            <div class="alert alert-danger py-2"><%= HtmlUtil.escapeHtml(error) %></div>
        <% } %>

        <form action="StudentAuthServlet" method="post">
            <input type="hidden" name="action" value="login">

            <div class="mb-3">
                <label class="form-label" for="email">Email Address</label>
                <input type="email" class="form-control" id="email" name="email" required autofocus>
            </div>
            <div class="mb-3">
                <label class="form-label" for="password">Password</label>
                <input type="password" class="form-control" id="password" name="password" required>
            </div>
            <button type="submit" class="btn btn-primary w-100">Login</button>
        </form>

        <div class="text-center mt-3">
            <small>New student? <a href="student_register.jsp">Register here</a></small><br>
            <small><a href="index.jsp" class="text-muted">Back to Home</a></small>
        </div>
    </div>
</div>

</body>
</html>
