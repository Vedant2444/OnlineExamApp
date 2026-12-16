<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.exam.util.HtmlUtil" %>
<%
    boolean isStudent = session.getAttribute("studentId") != null;
    boolean isAdmin = session.getAttribute("adminUser") != null;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Online Examination System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light min-vh-100 d-flex flex-column">

<nav class="navbar navbar-dark bg-dark shadow-sm">
    <div class="container">
        <a class="navbar-brand fw-bold" href="index.jsp">Online Examination System</a>
        <div class="d-flex gap-2">
            <% if (isStudent) { %>
                <a href="student_dashboard.jsp" class="btn btn-primary btn-sm">Student Dashboard</a>
                <a href="LogoutServlet" class="btn btn-outline-light btn-sm">Logout</a>
            <% } else if (isAdmin) { %>
                <a href="admin_dashboard.jsp" class="btn btn-warning btn-sm">Admin Dashboard</a>
                <a href="LogoutServlet" class="btn btn-outline-light btn-sm">Logout</a>
            <% } else { %>
                <a href="admin_login.jsp" class="btn btn-outline-light btn-sm">Admin Portal</a>
            <% } %>
        </div>
    </div>
</nav>

<main class="container my-auto py-5">
    <div class="card border-0 shadow-sm p-4 p-md-5 mx-auto text-center" style="max-width: 680px;">
        <span class="badge bg-primary-subtle text-primary mx-auto mb-3 px-3 py-2">Timed Quizzes &amp; Detailed Analytics</span>
        <h1 class="display-6 fw-bold mb-3">Welcome to the Online Exam Portal</h1>
        <p class="text-muted mb-4">
            Take timed multiple-choice quizzes across subjects, track your countdown in real time, and review detailed question-by-question performance reports.
        </p>

        <% if (isStudent) { %>
            <div class="alert alert-info py-2 mb-4">
                Signed in as <strong><%= HtmlUtil.escapeHtml(session.getAttribute("studentName")) %></strong>
            </div>
            <div class="d-grid gap-2 d-sm-flex justify-content-sm-center">
                <a href="student_dashboard.jsp" class="btn btn-primary btn-lg px-4">Go to Student Dashboard</a>
            </div>
        <% } else if (isAdmin) { %>
            <div class="alert alert-warning py-2 mb-4">
                Signed in as Admin: <strong><%= HtmlUtil.escapeHtml(session.getAttribute("adminUser")) %></strong>
            </div>
            <div class="d-grid gap-2 d-sm-flex justify-content-sm-center">
                <a href="admin_dashboard.jsp" class="btn btn-dark btn-lg px-4">Go to Admin Dashboard</a>
            </div>
        <% } else { %>
            <div class="d-grid gap-2 d-sm-flex justify-content-sm-center">
                <a href="student_login.jsp" class="btn btn-primary btn-lg px-4">Student Login</a>
                <a href="student_register.jsp" class="btn btn-outline-secondary btn-lg px-4">Create Student Account</a>
            </div>
        <% } %>
    </div>
</main>

</body>
</html>
