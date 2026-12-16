<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.exam.util.HtmlUtil" %>
<%
    if (session.getAttribute("studentId") != null) {
        response.sendRedirect("student_dashboard.jsp");
        return;
    }
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Registration - Online Examination System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<div class="container d-flex justify-content-center align-items-center vh-100">
    <div class="card border-0 shadow-sm p-4" style="width: 100%; max-width: 420px;">
        <h3 class="text-center mb-1">Student Registration</h3>
        <p class="text-muted text-center small mb-4">Create an account to start taking quizzes</p>

        <% if (error != null && !error.isBlank()) { %>
            <div class="alert alert-danger py-2"><%= HtmlUtil.escapeHtml(error) %></div>
        <% } %>

        <form action="StudentAuthServlet" method="post">
            <input type="hidden" name="action" value="register">

            <div class="mb-3">
                <label class="form-label" for="fullName">Full Name</label>
                <input type="text" class="form-control" id="fullName" name="fullName" required autofocus>
            </div>
            <div class="mb-3">
                <label class="form-label" for="email">Email Address</label>
                <input type="email" class="form-control" id="email" name="email" required>
            </div>
            <div class="mb-3">
                <label class="form-label" for="password">Password</label>
                <input type="password" class="form-control" id="password" name="password" minlength="4" required>
                <div class="form-text">Minimum 4 characters.</div>
            </div>
            <button type="submit" class="btn btn-success w-100">Create Account</button>
        </form>

        <div class="text-center mt-3">
            <small>Already registered? <a href="student_login.jsp">Login here</a></small><br>
            <small><a href="index.jsp" class="text-muted">Back to Home</a></small>
        </div>
    </div>
</div>

</body>
</html>
