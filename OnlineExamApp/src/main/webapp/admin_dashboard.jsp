<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.exam.dao.*, com.exam.model.*, com.exam.util.HtmlUtil" %>
<%
    if (session.getAttribute("adminUser") == null) {
        response.sendRedirect("admin_login.jsp?error=" + HtmlUtil.urlEncode("Please login first"));
        return;
    }

    String adminUser = (String) session.getAttribute("adminUser");
    String activeTab = request.getParameter("tab");
    if (!"questions".equals(activeTab) && !"results".equals(activeTab)) {
        activeTab = "exams";
    }

    Integer filterExamId = null;
    String examIdParam = request.getParameter("examId");
    if (examIdParam != null && !examIdParam.trim().isEmpty()) {
        try {
            int parsed = Integer.parseInt(examIdParam.trim());
            if (parsed > 0) {
                filterExamId = parsed;
            }
        } catch (NumberFormatException ignored) {}
    }

    ExamDAO examDAO = new ExamDAO();
    QuestionsDAO questionsDAO = new QuestionsDAO();
    ResultDAO resultDAO = new ResultDAO();

    List<Exam> exams = examDAO.getAllExams();
    List<Question> allQuestions = questionsDAO.getAllQuestions();
    List<Question> displayedQuestions = (filterExamId != null)
            ? questionsDAO.getQuestionsByExamId(filterExamId)
            : allQuestions;
    List<ExamResult> allResults = resultDAO.getAllResults();

    int activeExamCount = 0;
    for (Exam ex : exams) {
        if (ex.isActive()) {
            activeExamCount++;
        }
    }

    String msg = request.getParameter("msg");
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Online Exam System</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<nav class="navbar navbar-dark bg-dark shadow-sm mb-4">
    <div class="container">
        <span class="navbar-brand fw-bold">Admin Panel | Online Exam System</span>
        <div class="d-flex align-items-center gap-3">
            <span class="text-light small">Welcome, <strong><%= HtmlUtil.escapeHtml(adminUser) %></strong></span>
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

    <!-- Summary Metrics -->
    <div class="row g-3 mb-4">
        <div class="col-6 col-md-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="text-muted small">Total Quiz Tests</div>
                    <div class="fs-3 fw-bold text-primary"><%= exams.size() %></div>
                </div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="text-muted small">Active Quizzes</div>
                    <div class="fs-3 fw-bold text-success"><%= activeExamCount %></div>
                </div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="text-muted small">Total Questions</div>
                    <div class="fs-3 fw-bold text-dark"><%= allQuestions.size() %></div>
                </div>
            </div>
        </div>
        <div class="col-6 col-md-3">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-body">
                    <div class="text-muted small">Student Attempts</div>
                    <div class="fs-3 fw-bold text-info"><%= allResults.size() %></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Navigation Tabs -->
    <ul class="nav nav-tabs mb-4" role="tablist">
        <li class="nav-item">
            <a class="nav-link <%= "exams".equals(activeTab) ? "active fw-semibold" : "" %>" href="admin_dashboard.jsp?tab=exams">
                Manage Quiz Tests (<%= exams.size() %>)
            </a>
        </li>
        <li class="nav-item">
            <a class="nav-link <%= "questions".equals(activeTab) ? "active fw-semibold" : "" %>" href="admin_dashboard.jsp?tab=questions">
                Question Bank (<%= allQuestions.size() %>)
            </a>
        </li>
        <li class="nav-item">
            <a class="nav-link <%= "results".equals(activeTab) ? "active fw-semibold" : "" %>" href="admin_dashboard.jsp?tab=results">
                Student Results (<%= allResults.size() %>)
            </a>
        </li>
    </ul>

    <% if ("exams".equals(activeTab)) { %>
        <!-- TAB 1: QUIZ TESTS MANAGEMENT -->
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-header bg-primary text-white">
                <h5 class="mb-0">Create New Quiz Test</h5>
            </div>
            <div class="card-body">
                <form action="ExamServlet" method="post">
                    <input type="hidden" name="action" value="create">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">Quiz Title</label>
                            <input type="text" class="form-control" name="title" maxlength="150" placeholder="e.g., Data Structures Midterm" required>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label fw-semibold">Timer Duration (Minutes)</label>
                            <input type="number" class="form-control" name="durationMinutes" min="1" max="300" value="15" required>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label fw-semibold">Passing Score (%)</label>
                            <input type="number" class="form-control" name="passingPercentage" min="1" max="100" value="50" required>
                        </div>
                        <div class="col-md-9">
                            <label class="form-label fw-semibold">Description / Instructions</label>
                            <input type="text" class="form-control" name="description" maxlength="500" placeholder="Optional summary or instructions for students">
                        </div>
                        <div class="col-md-3 d-flex align-items-end">
                            <div class="form-check mb-2">
                                <input class="form-check-input" type="checkbox" id="createIsActive" name="isActive" checked>
                                <label class="form-check-label fw-semibold" for="createIsActive">Active (Visible to Students)</label>
                            </div>
                        </div>
                    </div>
                    <div class="mt-3">
                        <button type="submit" class="btn btn-success">Create Quiz Test</button>
                    </div>
                </form>
            </div>
        </div>

        <div class="card border-0 shadow-sm">
            <div class="card-header bg-dark text-white d-flex justify-content-between align-items-center">
                <h5 class="mb-0">Configured Quiz Tests</h5>
                <span class="badge bg-secondary"><%= exams.size() %> Total</span>
            </div>
            <div class="card-body table-responsive">
                <% if (exams.isEmpty()) { %>
                    <p class="text-muted text-center my-4">No quiz tests created yet. Create your first quiz above.</p>
                <% } else { %>
                    <table class="table table-bordered table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>#</th>
                                <th>Quiz Title &amp; Description</th>
                                <th>Questions</th>
                                <th>Timer</th>
                                <th>Pass %</th>
                                <th>Status</th>
                                <th style="width: 300px;">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% int exIdx = 1; for (Exam ex : exams) { %>
                            <tr>
                                <td><%= exIdx++ %></td>
                                <td>
                                    <div class="fw-semibold"><%= HtmlUtil.escapeHtml(ex.getTitle()) %></div>
                                    <% if (ex.getDescription() != null && !ex.getDescription().isBlank()) { %>
                                        <small class="text-muted"><%= HtmlUtil.escapeHtml(ex.getDescription()) %></small>
                                    <% } %>
                                </td>
                                <td><span class="badge bg-info text-dark"><%= ex.getQuestionCount() %> Qs</span></td>
                                <td><span class="badge bg-primary-subtle text-primary"><%= ex.getDurationMinutes() %> mins</span></td>
                                <td><%= ex.getPassingPercentage() %>%</td>
                                <td>
                                    <% if (ex.isActive()) { %>
                                        <span class="badge bg-success">Active</span>
                                    <% } else { %>
                                        <span class="badge bg-secondary">Hidden</span>
                                    <% } %>
                                </td>
                                <td>
                                    <div class="d-flex flex-wrap gap-1">
                                        <a href="admin_dashboard.jsp?tab=questions&examId=<%= ex.getId() %>" class="btn btn-outline-primary btn-sm">Questions</a>
                                        <button type="button" class="btn btn-warning btn-sm" data-bs-toggle="modal" data-bs-target="#editExamModal<%= ex.getId() %>">Edit</button>
                                        <form action="ExamServlet" method="post" class="d-inline">
                                            <input type="hidden" name="action" value="toggle">
                                            <input type="hidden" name="id" value="<%= ex.getId() %>">
                                            <button type="submit" class="btn btn-outline-secondary btn-sm"><%= ex.isActive() ? "Hide" : "Activate" %></button>
                                        </form>
                                        <form action="ExamServlet" method="post" class="d-inline" onsubmit="return confirm('Delete this quiz and ALL of its questions and attempts?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="id" value="<%= ex.getId() %>">
                                            <button type="submit" class="btn btn-danger btn-sm">Delete</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                <% } %>
            </div>
        </div>

        <!-- Edit Quiz Modals -->
        <% for (Exam ex : exams) { %>
            <div class="modal fade" id="editExamModal<%= ex.getId() %>" tabindex="-1">
                <div class="modal-dialog modal-lg">
                    <div class="modal-content">
                        <form action="ExamServlet" method="post">
                            <div class="modal-header">
                                <h5 class="modal-title">Edit Quiz: <%= HtmlUtil.escapeHtml(ex.getTitle()) %></h5>
                                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                            </div>
                            <div class="modal-body">
                                <input type="hidden" name="action" value="update">
                                <input type="hidden" name="id" value="<%= ex.getId() %>">
                                <div class="row g-3">
                                    <div class="col-md-6">
                                        <label class="form-label">Quiz Title</label>
                                        <input type="text" class="form-control" name="title" maxlength="150" value="<%= HtmlUtil.escapeHtml(ex.getTitle()) %>" required>
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label">Timer (Minutes)</label>
                                        <input type="number" class="form-control" name="durationMinutes" min="1" max="300" value="<%= ex.getDurationMinutes() %>" required>
                                    </div>
                                    <div class="col-md-3">
                                        <label class="form-label">Passing (%)</label>
                                        <input type="number" class="form-control" name="passingPercentage" min="1" max="100" value="<%= ex.getPassingPercentage() %>" required>
                                    </div>
                                    <div class="col-12">
                                        <label class="form-label">Description</label>
                                        <textarea class="form-control" name="description" rows="2" maxlength="500"><%= HtmlUtil.escapeHtml(ex.getDescription()) %></textarea>
                                    </div>
                                    <div class="col-12">
                                        <div class="form-check">
                                            <input class="form-check-input" type="checkbox" id="editActive<%= ex.getId() %>" name="isActive" <%= ex.isActive() ? "checked" : "" %>>
                                            <label class="form-check-label" for="editActive<%= ex.getId() %>">Active (Visible to Students)</label>
                                        </div>
                                    </div>
                                </div>
                            </div>
                            <div class="modal-footer">
                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                                <button type="submit" class="btn btn-primary">Save Changes</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        <% } %>

    <% } else if ("questions".equals(activeTab)) { %>
        <!-- TAB 2: QUESTION BANK -->
        <% if (exams.isEmpty()) { %>
            <div class="alert alert-warning">
                Please <a href="admin_dashboard.jsp?tab=exams" class="alert-link">create a quiz test</a> before adding questions.
            </div>
        <% } else { %>
            <div class="card border-0 shadow-sm mb-4">
                <div class="card-header bg-primary text-white">
                    <h5 class="mb-0">Add New Question</h5>
                </div>
                <div class="card-body">
                    <form action="QuestionServlet" method="post">
                        <input type="hidden" name="action" value="add">
                        <input type="hidden" name="filterExamId" value="<%= filterExamId != null ? filterExamId : "" %>">

                        <div class="row g-3 mb-3">
                            <div class="col-md-8">
                                <label class="form-label fw-semibold">Assign to Quiz Test</label>
                                <select class="form-select" name="examId" required>
                                    <% for (Exam ex : exams) {
                                        boolean selected = (filterExamId != null && filterExamId == ex.getId())
                                                || (filterExamId == null && exams.indexOf(ex) == 0);
                                    %>
                                        <option value="<%= ex.getId() %>" <%= selected ? "selected" : "" %>>
                                            <%= HtmlUtil.escapeHtml(ex.getTitle()) %> (<%= ex.getDurationMinutes() %> min)
                                        </option>
                                    <% } %>
                                </select>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label fw-semibold">Correct Option</label>
                                <select class="form-select" name="correctOption" required>
                                    <option value="" disabled selected>Select correct answer</option>
                                    <option value="A">Option A</option>
                                    <option value="B">Option B</option>
                                    <option value="C">Option C</option>
                                    <option value="D">Option D</option>
                                </select>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label class="form-label fw-semibold">Question Text</label>
                            <textarea class="form-control" name="questionText" rows="2" required></textarea>
                        </div>

                        <div class="row g-3 mb-3">
                            <div class="col-md-6">
                                <label class="form-label">Option A</label>
                                <input type="text" class="form-control" name="optionA" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Option B</label>
                                <input type="text" class="form-control" name="optionB" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Option C</label>
                                <input type="text" class="form-control" name="optionC" required>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Option D</label>
                                <input type="text" class="form-control" name="optionD" required>
                            </div>
                        </div>

                        <button type="submit" class="btn btn-success">Add Question</button>
                    </form>
                </div>
            </div>

            <div class="card border-0 shadow-sm">
                <div class="card-header bg-dark text-white d-flex flex-wrap justify-content-between align-items-center gap-2">
                    <h5 class="mb-0">Question Bank (<%= displayedQuestions.size() %> Questions)</h5>
                    <form method="get" action="admin_dashboard.jsp" class="d-flex align-items-center gap-2">
                        <input type="hidden" name="tab" value="questions">
                        <select name="examId" class="form-select form-select-sm" onchange="this.form.submit()">
                            <option value="">All Quizzes (<%= allQuestions.size() %>)</option>
                            <% for (Exam ex : exams) { %>
                                <option value="<%= ex.getId() %>" <%= (filterExamId != null && filterExamId == ex.getId()) ? "selected" : "" %>>
                                    <%= HtmlUtil.escapeHtml(ex.getTitle()) %> (<%= ex.getQuestionCount() %>)
                                </option>
                            <% } %>
                        </select>
                    </form>
                </div>
                <div class="card-body table-responsive">
                    <% if (displayedQuestions.isEmpty()) { %>
                        <p class="text-muted text-center my-4">No questions found for this selection.</p>
                    <% } else { %>
                        <table class="table table-bordered table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th>#</th>
                                    <th>Quiz</th>
                                    <th>Question</th>
                                    <th>Options</th>
                                    <th>Answer</th>
                                    <th style="width: 150px;">Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                            <% int qIdx = 1; for (Question q : displayedQuestions) { %>
                                <tr>
                                    <td><%= qIdx++ %></td>
                                    <td><span class="badge bg-primary-subtle text-primary"><%= HtmlUtil.escapeHtml(q.getExamTitle()) %></span></td>
                                    <td><%= HtmlUtil.escapeHtml(q.getQuestion()) %></td>
                                    <td>
                                        <small>
                                            <strong>A:</strong> <%= HtmlUtil.escapeHtml(q.getOpt_a()) %><br>
                                            <strong>B:</strong> <%= HtmlUtil.escapeHtml(q.getOpt_b()) %><br>
                                            <strong>C:</strong> <%= HtmlUtil.escapeHtml(q.getOpt_c()) %><br>
                                            <strong>D:</strong> <%= HtmlUtil.escapeHtml(q.getOpt_d()) %>
                                        </small>
                                    </td>
                                    <td><span class="badge bg-success">Option <%= HtmlUtil.escapeHtml(q.getCorrect_opt()) %></span></td>
                                    <td>
                                        <div class="d-flex gap-1">
                                            <button type="button" class="btn btn-warning btn-sm" data-bs-toggle="modal" data-bs-target="#editQuestionModal<%= q.getId() %>">Edit</button>
                                            <form action="QuestionServlet" method="post" class="d-inline" onsubmit="return confirm('Delete this question?');">
                                                <input type="hidden" name="action" value="delete">
                                                <input type="hidden" name="id" value="<%= q.getId() %>">
                                                <input type="hidden" name="filterExamId" value="<%= filterExamId != null ? filterExamId : "" %>">
                                                <button type="submit" class="btn btn-danger btn-sm">Delete</button>
                                            </form>
                                        </div>
                                    </td>
                                </tr>
                            <% } %>
                            </tbody>
                        </table>
                    <% } %>
                </div>
            </div>

            <!-- Edit Question Modals -->
            <% for (Question q : displayedQuestions) { %>
                <div class="modal fade" id="editQuestionModal<%= q.getId() %>" tabindex="-1">
                    <div class="modal-dialog modal-lg">
                        <div class="modal-content">
                            <form action="QuestionServlet" method="post">
                                <div class="modal-header">
                                    <h5 class="modal-title">Edit Question #<%= q.getId() %></h5>
                                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                                </div>
                                <div class="modal-body">
                                    <input type="hidden" name="action" value="update">
                                    <input type="hidden" name="id" value="<%= q.getId() %>">
                                    <input type="hidden" name="filterExamId" value="<%= filterExamId != null ? filterExamId : "" %>">

                                    <div class="row g-3 mb-3">
                                        <div class="col-md-8">
                                            <label class="form-label">Quiz Test</label>
                                            <select class="form-select" name="examId" required>
                                                <% for (Exam ex : exams) { %>
                                                    <option value="<%= ex.getId() %>" <%= (ex.getId() == q.getExamId()) ? "selected" : "" %>>
                                                        <%= HtmlUtil.escapeHtml(ex.getTitle()) %>
                                                    </option>
                                                <% } %>
                                            </select>
                                        </div>
                                        <div class="col-md-4">
                                            <label class="form-label">Correct Option</label>
                                            <select class="form-select" name="correctOption" required>
                                                <% for (String opt : new String[]{"A", "B", "C", "D"}) { %>
                                                    <option value="<%= opt %>" <%= opt.equalsIgnoreCase(q.getCorrect_opt()) ? "selected" : "" %>>Option <%= opt %></option>
                                                <% } %>
                                            </select>
                                        </div>
                                    </div>

                                    <div class="mb-3">
                                        <label class="form-label">Question Text</label>
                                        <textarea class="form-control" name="questionText" rows="2" required><%= HtmlUtil.escapeHtml(q.getQuestion()) %></textarea>
                                    </div>

                                    <div class="row g-3">
                                        <div class="col-md-6">
                                            <label class="form-label">Option A</label>
                                            <input type="text" class="form-control" name="optionA" value="<%= HtmlUtil.escapeHtml(q.getOpt_a()) %>" required>
                                        </div>
                                        <div class="col-md-6">
                                            <label class="form-label">Option B</label>
                                            <input type="text" class="form-control" name="optionB" value="<%= HtmlUtil.escapeHtml(q.getOpt_b()) %>" required>
                                        </div>
                                        <div class="col-md-6">
                                            <label class="form-label">Option C</label>
                                            <input type="text" class="form-control" name="optionC" value="<%= HtmlUtil.escapeHtml(q.getOpt_c()) %>" required>
                                        </div>
                                        <div class="col-md-6">
                                            <label class="form-label">Option D</label>
                                            <input type="text" class="form-control" name="optionD" value="<%= HtmlUtil.escapeHtml(q.getOpt_d()) %>" required>
                                        </div>
                                    </div>
                                </div>
                                <div class="modal-footer">
                                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                                    <button type="submit" class="btn btn-primary">Save Changes</button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            <% } %>
        <% } %>

    <% } else { %>
        <!-- TAB 3: STUDENT RESULTS -->
        <div class="card border-0 shadow-sm">
            <div class="card-header bg-dark text-white d-flex justify-content-between align-items-center">
                <h5 class="mb-0">Student Exam Submissions</h5>
                <span class="badge bg-secondary"><%= allResults.size() %> Records</span>
            </div>
            <div class="card-body table-responsive">
                <% if (allResults.isEmpty()) { %>
                    <p class="text-muted text-center my-4">No student exam attempts recorded yet.</p>
                <% } else { %>
                    <table class="table table-bordered table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th>#</th>
                                <th>Student</th>
                                <th>Quiz Title</th>
                                <th>Score</th>
                                <th>Percentage</th>
                                <th>Status</th>
                                <th>Time Taken</th>
                                <th>Date</th>
                                <th>Review</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% int rIdx = 1; for (ExamResult r : allResults) { %>
                            <tr>
                                <td><%= rIdx++ %></td>
                                <td>
                                    <div class="fw-semibold"><%= HtmlUtil.escapeHtml(r.getStudentName()) %></div>
                                    <small class="text-muted"><%= HtmlUtil.escapeHtml(r.getStudentEmail()) %></small>
                                </td>
                                <td><%= HtmlUtil.escapeHtml(r.getExamTitle()) %></td>
                                <td><strong><%= r.getScore() %></strong> / <%= r.getTotalQuestions() %></td>
                                <td><%= String.format("%.1f", r.getPercentage()) %>%</td>
                                <td>
                                    <span class="badge <%= r.isPassed() ? "bg-success" : "bg-danger" %>">
                                        <%= r.isPassed() ? "Passed" : "Failed" %>
                                    </span>
                                    <% if (r.isTimedOut()) { %>
                                        <span class="badge bg-warning text-dark">Timed Out</span>
                                    <% } %>
                                </td>
                                <td><small><%= HtmlUtil.formatDuration(r.getTimeTakenSeconds()) %></small></td>
                                <td><small><%= r.getExamDate() %></small></td>
                                <td>
                                    <a href="result.jsp?resultId=<%= r.getId() %>" class="btn btn-outline-primary btn-sm">Details</a>
                                </td>
                            </tr>
                        <% } %>
                        </tbody>
                    </table>
                <% } %>
            </div>
        </div>
    <% } %>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
