<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.exam.util.HtmlUtil" %>
<%
    if (session.getAttribute("adminUser") != null) {
        response.sendRedirect("admin_dashboard.jsp");
        return;
    }
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login - Online Examination System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<div class="container d-flex justify-content-center align-items-center vh-100">
    <div class="card border-0 shadow-sm p-4" style="width: 100%; max-width: 400px;">
        <h3 class="text-center mb-1">Admin Login</h3>
        <p class="text-muted text-center small mb-4">Manage quiz tests, timers, and questions</p>

        <% if (error != null && !error.isBlank()) { %>
            <div class="alert alert-danger py-2" role="alert">
                <%= HtmlUtil.escapeHtml(error) %>
            </div>
        <% } %>

        <form action="AdminLoginServlet" method="post">
            <div class="mb-3">
                <label for="username" class="form-label">Username</label>
                <input type="text" class="form-control" id="username" name="username" required autofocus>
            </div>
            <div class="mb-3">
                <label for="password" class="form-label">Password</label>
                <input type="password" class="form-control" id="password" name="password" required>
            </div>
            <button type="submit" class="btn btn-dark w-100">Login</button>
        </form>
        <div class="text-center mt-3">
            <a href="index.jsp" class="text-decoration-none small">Back to Home</a>
        </div>
    </div>
</div>

</body>
</html>
