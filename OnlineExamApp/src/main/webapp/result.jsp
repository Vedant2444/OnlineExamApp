<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, com.exam.dao.ResultDAO, com.exam.model.ExamResult, com.exam.model.ResultAnswer, com.exam.util.HtmlUtil" %>
<%
    Integer studentId = (Integer) session.getAttribute("studentId");
    String adminUser = (String) session.getAttribute("adminUser");
    if (studentId == null && adminUser == null) {
        response.sendRedirect("student_login.jsp?error=" + HtmlUtil.urlEncode("Please login first"));
        return;
    }

    Integer resultId = null;
    try {
        resultId = Integer.parseInt(request.getParameter("resultId"));
    } catch (Exception ignored) {}

    String backUrl = (adminUser != null && studentId == null) ? "admin_dashboard.jsp?tab=results" : "student_dashboard.jsp";
    if (resultId == null || resultId <= 0) {
        response.sendRedirect(backUrl);
        return;
    }

    ResultDAO resultDAO = new ResultDAO();
    ExamResult examResult = (adminUser != null && studentId == null)
            ? resultDAO.getResultByIdForAdmin(resultId)
            : resultDAO.getResultByIdForStudent(resultId, studentId);

    if (examResult == null) {
        response.sendRedirect(backUrl + (backUrl.contains("?") ? "&" : "?") + "error=" + HtmlUtil.urlEncode("Result record not found."));
        return;
    }

    List<ResultAnswer> answers = resultDAO.getResultAnswers(resultId);
    int total = examResult.getTotalQuestions();
    double correctBarPct = total > 0 ? (examResult.getCorrectCount() * 100.0) / total : 0.0;
    double wrongBarPct = total > 0 ? (examResult.getWrongCount() * 100.0) / total : 0.0;
    double unansweredBarPct = total > 0 ? Math.max(0.0, 100.0 - correctBarPct - wrongBarPct) : 0.0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Detailed Result - <%= HtmlUtil.escapeHtml(examResult.getExamTitle()) %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<nav class="navbar navbar-dark <%= (adminUser != null && studentId == null) ? "bg-dark" : "bg-primary" %> shadow-sm mb-4">
    <div class="container">
        <span class="navbar-brand fw-bold">Detailed Performance Report</span>
        <div class="d-flex gap-2">
            <a href="<%= backUrl %>" class="btn btn-outline-light btn-sm">Back to Dashboard</a>
            <a href="LogoutServlet" class="btn btn-outline-light btn-sm">Logout</a>
        </div>
    </div>
</nav>

<div class="container pb-5">
    <!-- Top Performance Banner -->
    <div class="card border-0 shadow-sm mb-4 overflow-hidden">
        <div class="card-body p-4 <%= examResult.isPassed() ? "bg-success-subtle" : "bg-danger-subtle" %>">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
                <div>
                    <div class="d-flex align-items-center gap-2 mb-1">
                        <span class="badge <%= examResult.isPassed() ? "bg-success" : "bg-danger" %> fs-6">
                            <%= examResult.isPassed() ? "PASSED" : "NEEDS IMPROVEMENT" %>
                        </span>
                        <% if (examResult.isTimedOut()) { %>
                            <span class="badge bg-warning text-dark">Auto-Submitted (Time Expired)</span>
                        <% } %>
                    </div>
                    <h2 class="fw-bold mb-1"><%= HtmlUtil.escapeHtml(examResult.getExamTitle()) %></h2>
                    <div class="text-muted small">
                        Student: <strong><%= HtmlUtil.escapeHtml(examResult.getStudentName()) %></strong>
                        &middot; Attempted on <%= examResult.getExamDate() %>
                    </div>
                </div>
                <div class="text-md-end">
                    <div class="display-5 fw-bold <%= examResult.isPassed() ? "text-success" : "text-danger" %>">
                        <%= String.format("%.1f", examResult.getPercentage()) %>%
                    </div>
                    <div class="small text-muted">Passing Threshold: <%= examResult.getPassingPercentage() %>%</div>
                </div>
            </div>
        </div>
    </div>

    <!-- KPI Cards -->
    <div class="row g-3 mb-4">
        <div class="col-6 col-md-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="text-muted small">Final Score</div>
                    <div class="fs-3 fw-bold"><%= examResult.getScore() %> / <%= total %></div>
                    <small class="text-muted">1 mark per correct answer</small>
                </div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="text-muted small">Attempted Accuracy</div>
                    <div class="fs-3 fw-bold text-primary"><%= String.format("%.1f", examResult.getAccuracyOfAttempted()) %>%</div>
                    <small class="text-muted"><%= examResult.getAttemptedCount() %> of <%= total %> attempted</small>
                </div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="text-muted small">Time Used</div>
                    <div class="fs-3 fw-bold text-dark"><%= HtmlUtil.formatDuration(examResult.getTimeTakenSeconds()) %></div>
                    <small class="text-muted">Allowed: <%= examResult.getDurationMinutes() %> mins</small>
                </div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="text-muted small">Answer Breakdown</div>
                    <div class="mt-1 d-flex flex-wrap gap-1">
                        <span class="badge bg-success"><%= examResult.getCorrectCount() %> Correct</span>
                        <span class="badge bg-danger"><%= examResult.getWrongCount() %> Wrong</span>
                        <span class="badge bg-secondary"><%= examResult.getUnansweredCount() %> Skipped</span>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Visual Breakdown Bar -->
    <div class="card border-0 shadow-sm mb-4">
        <div class="card-body">
            <div class="d-flex justify-content-between small fw-semibold mb-2">
                <span>Performance Distribution</span>
                <span><%= examResult.getCorrectCount() %> Correct &middot; <%= examResult.getWrongCount() %> Incorrect &middot; <%= examResult.getUnansweredCount() %> Unanswered</span>
            </div>
            <div class="progress" style="height: 18px;">
                <div class="progress-bar bg-success" style="width: <%= String.format(java.util.Locale.US, "%.2f", correctBarPct) %>%" title="Correct">
                    <% if (correctBarPct >= 12) { %><%= examResult.getCorrectCount() %><% } %>
                </div>
                <div class="progress-bar bg-danger" style="width: <%= String.format(java.util.Locale.US, "%.2f", wrongBarPct) %>%" title="Incorrect">
                    <% if (wrongBarPct >= 12) { %><%= examResult.getWrongCount() %><% } %>
                </div>
                <div class="progress-bar bg-secondary" style="width: <%= String.format(java.util.Locale.US, "%.2f", unansweredBarPct) %>%" title="Skipped">
                    <% if (unansweredBarPct >= 12) { %><%= examResult.getUnansweredCount() %><% } %>
                </div>
            </div>
        </div>
    </div>

    <!-- Question Review Filter & List -->
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <h4 class="fw-bold mb-0">Question-by-Question Review</h4>
        <div class="btn-group btn-group-sm" role="group" id="reviewFilters">
            <button type="button" class="btn btn-dark active" data-filter="all">All (<%= answers.size() %>)</button>
            <button type="button" class="btn btn-outline-success" data-filter="correct">Correct (<%= examResult.getCorrectCount() %>)</button>
            <button type="button" class="btn btn-outline-danger" data-filter="wrong">Incorrect (<%= examResult.getWrongCount() %>)</button>
            <button type="button" class="btn btn-outline-secondary" data-filter="unanswered">Skipped (<%= examResult.getUnansweredCount() %>)</button>
        </div>
    </div>

    <% if (answers.isEmpty()) { %>
        <div class="alert alert-info">Detailed answer breakdown is not available for this attempt.</div>
    <% } else { %>
        <% int qNum = 1; for (ResultAnswer ans : answers) {
            String status = ans.isUnanswered() ? "unanswered" : (ans.isCorrect() ? "correct" : "wrong");
            String cardBorder = ans.isUnanswered() ? "border-secondary" : (ans.isCorrect() ? "border-success" : "border-danger");
            String badgeClass = ans.isUnanswered() ? "bg-secondary" : (ans.isCorrect() ? "bg-success" : "bg-danger");
            String badgeLabel = ans.isUnanswered() ? "Skipped" : (ans.isCorrect() ? "Correct" : "Incorrect");
        %>
            <div class="card shadow-sm mb-3 border-start border-4 <%= cardBorder %> review-item" data-status="<%= status %>">
                <div class="card-body">
                    <div class="d-flex justify-content-between align-items-start gap-2 mb-3">
                        <h6 class="fw-bold mb-0">
                            <span class="text-muted me-1">Q<%= qNum++ %>.</span>
                            <%= HtmlUtil.escapeHtml(ans.getQuestionText()) %>
                        </h6>
                        <span class="badge <%= badgeClass %> flex-shrink-0"><%= badgeLabel %></span>
                    </div>

                    <div class="row g-2 mb-3">
                        <% String[] codes = {"A", "B", "C", "D"};
                           String[] texts = {ans.getOptA(), ans.getOptB(), ans.getOptC(), ans.getOptD()};
                           for (int i = 0; i < 4; i++) {
                               String code = codes[i];
                               boolean isCorrectOpt = code.equalsIgnoreCase(ans.getCorrectOpt());
                               boolean isSelectedOpt = code.equalsIgnoreCase(ans.getSelectedOpt());
                               String optBoxClass = "bg-white border";
                               if (isCorrectOpt) {
                                   optBoxClass = "bg-success-subtle border border-success";
                               } else if (isSelectedOpt) {
                                   optBoxClass = "bg-danger-subtle border border-danger";
                               }
                        %>
                            <div class="col-md-6">
                                <div class="p-2 rounded d-flex justify-content-between align-items-center <%= optBoxClass %>">
                                    <span><strong><%= code %>.</strong> <%= HtmlUtil.escapeHtml(texts[i]) %></span>
                                    <span>
                                        <% if (isCorrectOpt) { %>
                                            <span class="badge bg-success">Correct Answer</span>
                                        <% } %>
                                        <% if (isSelectedOpt && !isCorrectOpt) { %>
                                            <span class="badge bg-danger">Your Answer</span>
                                        <% } else if (isSelectedOpt && isCorrectOpt) { %>
                                            <span class="badge bg-primary">Your Pick</span>
                                        <% } %>
                                    </span>
                                </div>
                            </div>
                        <% } %>
                    </div>

                    <div class="small text-muted border-top pt-2 d-flex flex-wrap justify-content-between gap-2">
                        <span>
                            Your Answer:
                            <strong>
                                <%= ans.isUnanswered()
                                        ? "Not Attempted"
                                        : ("Option " + HtmlUtil.escapeHtml(ans.getSelectedOpt()) + " (" + HtmlUtil.escapeHtml(ans.getOptionText(ans.getSelectedOpt())) + ")") %>
                            </strong>
                        </span>
                        <span class="text-success">
                            Correct Answer:
                            <strong>Option <%= HtmlUtil.escapeHtml(ans.getCorrectOpt()) %> (<%= HtmlUtil.escapeHtml(ans.getOptionText(ans.getCorrectOpt())) %>)</strong>
                        </span>
                    </div>
                </div>
            </div>
        <% } %>
    <% } %>

    <div class="d-flex flex-wrap gap-2 mt-4">
        <a href="<%= backUrl %>" class="btn btn-primary">Return to Dashboard</a>
        <% if (studentId != null && examResult.getExamId() > 0) { %>
            <a href="take_exam.jsp?examId=<%= examResult.getExamId() %>&newAttempt=1" class="btn btn-outline-success">Retake This Quiz</a>
        <% } %>
    </div>
</div>

<script>
document.querySelectorAll("#reviewFilters button").forEach(function(btn) {
    btn.addEventListener("click", function() {
        const filter = btn.getAttribute("data-filter");
        document.querySelectorAll("#reviewFilters button").forEach(function(b) {
            b.classList.remove("active", "btn-dark");
            const f = b.getAttribute("data-filter");
            if (f === "all") b.classList.add("btn-outline-dark");
        });
        btn.classList.remove("btn-outline-dark");
        btn.classList.add("active");
        if (filter === "all") btn.classList.add("btn-dark");

        document.querySelectorAll(".review-item").forEach(function(item) {
            const status = item.getAttribute("data-status");
            item.style.display = (filter === "all" || filter === status) ? "" : "none";
        });
    });
});
</script>
</body>
</html>
