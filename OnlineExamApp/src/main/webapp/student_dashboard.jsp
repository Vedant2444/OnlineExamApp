<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.exam.dao.ExamDAO, com.exam.dao.ResultDAO, com.exam.model.Exam, com.exam.model.ExamResult, com.exam.util.HtmlUtil" %>
<%
    if (session.getAttribute("studentId") == null) {
        response.sendRedirect("student_login.jsp?error=" + HtmlUtil.urlEncode("Please login first"));
        return;
    }

    int studentId = (Integer) session.getAttribute("studentId");
    String studentName = (String) session.getAttribute("studentName");

    ExamDAO examDAO = new ExamDAO();
    ResultDAO resultDAO = new ResultDAO();

    List<Exam> activeExams = examDAO.getActiveExams();
    List<ExamResult> pastResults = resultDAO.getResultsByStudentId(studentId);

    double sumPct = 0.0;
    double bestPct = 0.0;
    int passedCount = 0;
    for (ExamResult r : pastResults) {
        double pct = r.getPercentage();
        sumPct += pct;
        if (pct > bestPct) {
            bestPct = pct;
        }
        if (r.isPassed()) {
            passedCount++;
        }
    }
    double avgPct = pastResults.isEmpty() ? 0.0 : sumPct / pastResults.size();

    String msg = request.getParameter("msg");
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Student Dashboard - Online Examination System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<nav class="navbar navbar-dark bg-primary shadow-sm mb-4">
    <div class="container">
        <span class="navbar-brand fw-bold">Student Portal | Online Exam System</span>
        <div class="d-flex align-items-center gap-3">
            <span class="text-white small">Welcome, <strong><%= HtmlUtil.escapeHtml(studentName) %></strong></span>
            <a href="LogoutServlet" class="btn btn-outline-light btn-sm">Logout</a>
        </div>
    </div>
</nav>

<div class="container pb-5">
    <% if (msg != null && !msg.isBlank()) { %>
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            <%= HtmlUtil.escapeHtml(msg) %>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <% } %>
    <% if (error != null && !error.isBlank()) { %>
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
            <%= HtmlUtil.escapeHtml(error) %>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    <% } %>

    <!-- Student Performance Summary -->
    <div class="row g-3 mb-4">
        <div class="col-6 col-md-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="text-muted small">Quizzes Completed</div>
                    <div class="fs-3 fw-bold text-primary"><%= pastResults.size() %></div>
                </div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="text-muted small">Average Score</div>
                    <div class="fs-3 fw-bold text-dark"><%= String.format("%.1f", avgPct) %>%</div>
                </div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="text-muted small">Best Score</div>
                    <div class="fs-3 fw-bold text-success"><%= String.format("%.1f", bestPct) %>%</div>
                </div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="text-muted small">Quizzes Passed</div>
                    <div class="fs-3 fw-bold text-info"><%= passedCount %> / <%= pastResults.size() %></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Available Quiz Tests -->
    <div class="mb-5">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h4 class="mb-0 fw-bold">Available Quiz Tests</h4>
            <span class="badge bg-primary"><%= activeExams.size() %> Available</span>
        </div>

        <% if (activeExams.isEmpty()) { %>
            <div class="card border-0 shadow-sm">
                <div class="card-body text-center py-5 text-muted">
                    No active quiz tests are available right now. Please check back later.
                </div>
            </div>
        <% } else { %>
            <div class="row g-4">
                <% for (Exam exam : activeExams) { %>
                    <div class="col-md-6 col-lg-4">
                        <div class="card border-0 shadow-sm h-100">
                            <div class="card-body d-flex flex-column justify-content-between">
                                <div>
                                    <div class="d-flex justify-content-between align-items-start gap-2 mb-2">
                                        <h5 class="card-title fw-bold mb-0"><%= HtmlUtil.escapeHtml(exam.getTitle()) %></h5>
                                        <span class="badge bg-warning text-dark flex-shrink-0"><%= exam.getDurationMinutes() %> min</span>
                                    </div>
                                    <p class="text-muted small mb-3">
                                        <%= (exam.getDescription() != null && !exam.getDescription().isBlank())
                                                ? HtmlUtil.escapeHtml(exam.getDescription())
                                                : "Timed multiple-choice assessment." %>
                                    </p>
                                    <ul class="list-unstyled small text-secondary mb-3">
                                        <li>Questions: <strong><%= exam.getQuestionCount() %></strong></li>
                                        <li>Time Limit: <strong><%= exam.getDurationMinutes() %> minutes</strong></li>
                                        <li>Passing Score: <strong><%= exam.getPassingPercentage() %>%</strong></li>
                                    </ul>
                                </div>
                                <% if (exam.getQuestionCount() > 0) { %>
                                    <a href="take_exam.jsp?examId=<%= exam.getId() %>&newAttempt=1" class="btn btn-success w-100">
                                        Start Timed Quiz
                                    </a>
                                <% } else { %>
                                    <button class="btn btn-secondary w-100" disabled>No Questions Yet</button>
                                <% } %>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } %>
    </div>

    <!-- Exam History -->
    <div class="card border-0 shadow-sm">
        <div class="card-header bg-dark text-white d-flex justify-content-between align-items-center">
            <h5 class="mb-0">Your Exam History &amp; Performance</h5>
            <span class="badge bg-secondary"><%= pastResults.size() %> Attempts</span>
        </div>
        <div class="card-body table-responsive">
            <% if (pastResults.isEmpty()) { %>
                <p class="text-muted text-center my-4">You have not attempted any quiz tests yet.</p>
            <% } else { %>
                <table class="table table-bordered table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>#</th>
                            <th>Quiz Test</th>
                            <th>Score</th>
                            <th>Percentage</th>
                            <th>Status</th>
                            <th>Time Taken</th>
                            <th>Date &amp; Time</th>
                            <th>Review</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% int attempt = pastResults.size(); for (ExamResult r : pastResults) { %>
                        <tr>
                            <td><%= attempt-- %></td>
                            <td class="fw-semibold"><%= HtmlUtil.escapeHtml(r.getExamTitle()) %></td>
                            <td><strong><%= r.getScore() %></strong> / <%= r.getTotalQuestions() %></td>
                            <td>
                                <span class="badge <%= r.isPassed() ? "bg-success" : "bg-danger" %>">
                                    <%= String.format("%.1f", r.getPercentage()) %>%
                                </span>
                            </td>
                            <td>
                                <span class="badge <%= r.isPassed() ? "bg-success-subtle text-success" : "bg-danger-subtle text-danger" %>">
                                    <%= r.isPassed() ? "Passed" : "Needs Review" %>
                                </span>
                                <% if (r.isTimedOut()) { %>
                                    <span class="badge bg-warning text-dark">Time Up</span>
                                <% } %>
                            </td>
                            <td><small><%= HtmlUtil.formatDuration(r.getTimeTakenSeconds()) %></small></td>
                            <td><small><%= r.getExamDate() %></small></td>
                            <td>
                                <a href="result.jsp?resultId=<%= r.getId() %>" class="btn btn-outline-primary btn-sm">
                                    View Detailed Result
                                </a>
                            </td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            <% } %>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
