<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, com.exam.dao.ExamDAO, com.exam.dao.QuestionsDAO, com.exam.model.Exam, com.exam.model.Question, com.exam.util.HtmlUtil" %>
<%
    if (session.getAttribute("studentId") == null) {
        response.sendRedirect("student_login.jsp?error=" + HtmlUtil.urlEncode("Please login first"));
        return;
    }

    Integer examId = null;
    try {
        examId = Integer.parseInt(request.getParameter("examId"));
    } catch (Exception ignored) {}

    if (examId == null || examId <= 0) {
        response.sendRedirect("student_dashboard.jsp?error=" + HtmlUtil.urlEncode("Please select a valid quiz test."));
        return;
    }

    ExamDAO examDAO = new ExamDAO();
    Exam exam = examDAO.getExamById(examId);
    if (exam == null || !exam.isActive()) {
        response.sendRedirect("student_dashboard.jsp?error=" + HtmlUtil.urlEncode("Selected quiz is not available."));
        return;
    }

    QuestionsDAO qDao = new QuestionsDAO();
    List<Question> questions = qDao.getQuestionsByExamId(examId);
    if (questions.isEmpty()) {
        response.sendRedirect("student_dashboard.jsp?error=" + HtmlUtil.urlEncode("This quiz has no questions yet."));
        return;
    }

    String startKey = "examStartTime_" + examId;
    String tokenKey = "examAttemptToken_" + examId;
    String lastResultKey = "lastResultId_" + examId;

    if ("1".equals(request.getParameter("newAttempt")) || session.getAttribute(startKey) == null || session.getAttribute(tokenKey) == null) {
        session.setAttribute(startKey, System.currentTimeMillis());
        session.setAttribute(tokenKey, UUID.randomUUID().toString());
        session.removeAttribute(lastResultKey);
    }

    long startMillis = (Long) session.getAttribute(startKey);
    String attemptToken = (String) session.getAttribute(tokenKey);
    long allowedSeconds = Math.max(1L, exam.getDurationMinutes()) * 60L;
    long elapsedSeconds = Math.max(0L, (System.currentTimeMillis() - startMillis) / 1000L);
    long remainingSeconds = Math.max(0L, allowedSeconds - elapsedSeconds);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= HtmlUtil.escapeHtml(exam.getTitle()) %> - Take Exam</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .option-label {
            display: flex;
            align-items: flex-start;
            gap: 0.65rem;
            padding: 0.65rem 0.9rem;
            border: 1px solid #dee2e6;
            border-radius: 0.5rem;
            cursor: pointer;
            transition: background-color 0.15s ease, border-color 0.15s ease;
        }
        .option-label:hover {
            background-color: #f8f9fa;
            border-color: #86b7fe;
        }
        .option-input:checked + .option-text {
            font-weight: 600;
        }
        .option-label:has(.option-input:checked) {
            background-color: #e7f1ff;
            border-color: #0d6efd;
        }
        .timer-pulse {
            animation: pulseRed 1s infinite;
        }
        @keyframes pulseRed {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.55; }
        }
    </style>
</head>
<body class="bg-light">

<!-- Sticky Quiz Header & Timer -->
<div class="sticky-top bg-white border-bottom shadow-sm py-3 mb-4">
    <div class="container">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-3">
            <div>
                <h5 class="mb-0 fw-bold"><%= HtmlUtil.escapeHtml(exam.getTitle()) %></h5>
                <small class="text-muted">
                    <span id="answeredCount">0</span> of <%= questions.size() %> answered &middot; Passing: <%= exam.getPassingPercentage() %>%
                </small>
            </div>
            <div class="d-flex align-items-center gap-3">
                <div id="timerBox" class="px-3 py-2 rounded bg-primary text-white fw-bold font-monospace fs-5">
                    Time Left: <span id="timerDisplay">--:--</span>
                </div>
                <button type="button" id="topSubmitBtn" class="btn btn-success">Submit Quiz</button>
            </div>
        </div>
        <div class="progress mt-2" style="height: 6px;">
            <div id="answerProgressBar" class="progress-bar bg-success" role="progressbar" style="width: 0%;"></div>
        </div>
    </div>
</div>

<div class="container pb-5">
    <div class="row g-4">
        <!-- Main Questions Column -->
        <div class="col-lg-9">
            <form id="examForm" action="SubmitExamServlet" method="post">
                <input type="hidden" name="examId" value="<%= exam.getId() %>">
                <input type="hidden" name="attemptToken" value="<%= HtmlUtil.escapeHtml(attemptToken) %>">
                <input type="hidden" name="timedOut" id="timedOutInput" value="false">

                <% int count = 1; for (Question q : questions) { %>
                    <div class="card border-0 shadow-sm mb-3 question-card" id="question-<%= count %>" data-qindex="<%= count %>" data-qid="<%= q.getId() %>">
                        <div class="card-body p-4">
                            <div class="d-flex justify-content-between align-items-start mb-3">
                                <h6 class="fw-bold mb-0">
                                    <span class="badge bg-secondary me-2">Q<%= count %></span>
                                    <%= HtmlUtil.escapeHtml(q.getQuestion()) %>
                                </h6>
                                <button type="button" class="btn btn-link btn-sm text-muted text-decoration-none p-0 ms-2 clear-btn" data-qname="q_<%= q.getId() %>">Clear</button>
                            </div>

                            <div class="d-grid gap-2">
                                <label class="option-label">
                                    <input class="form-check-input option-input mt-1 flex-shrink-0" type="radio" name="q_<%= q.getId() %>" value="A">
                                    <span class="option-text"><strong>A.</strong> <%= HtmlUtil.escapeHtml(q.getOpt_a()) %></span>
                                </label>
                                <label class="option-label">
                                    <input class="form-check-input option-input mt-1 flex-shrink-0" type="radio" name="q_<%= q.getId() %>" value="B">
                                    <span class="option-text"><strong>B.</strong> <%= HtmlUtil.escapeHtml(q.getOpt_b()) %></span>
                                </label>
                                <label class="option-label">
                                    <input class="form-check-input option-input mt-1 flex-shrink-0" type="radio" name="q_<%= q.getId() %>" value="C">
                                    <span class="option-text"><strong>C.</strong> <%= HtmlUtil.escapeHtml(q.getOpt_c()) %></span>
                                </label>
                                <label class="option-label">
                                    <input class="form-check-input option-input mt-1 flex-shrink-0" type="radio" name="q_<%= q.getId() %>" value="D">
                                    <span class="option-text"><strong>D.</strong> <%= HtmlUtil.escapeHtml(q.getOpt_d()) %></span>
                                </label>
                            </div>
                        </div>
                    </div>
                <% count++; } %>

                <div class="d-flex justify-content-between align-items-center mt-4">
                    <a href="student_dashboard.jsp" class="btn btn-outline-secondary" onclick="return confirm('Leave this quiz without submitting? Your timer is still running.');">Back to Dashboard</a>
                    <button type="button" id="bottomSubmitBtn" class="btn btn-primary btn-lg px-4">Submit Exam</button>
                </div>
            </form>
        </div>

        <!-- Question Navigator Sidebar -->
        <div class="col-lg-3">
            <div class="card border-0 shadow-sm sticky-top" style="top: 105px;">
                <div class="card-header bg-dark text-white">
                    <h6 class="mb-0">Question Navigator</h6>
                </div>
                <div class="card-body">
                    <div class="d-flex flex-wrap gap-2 mb-3">
                        <% for (int idx = 1; idx <= questions.size(); idx++) { %>
                            <a href="#question-<%= idx %>" id="nav-pill-<%= idx %>" class="btn btn-outline-secondary btn-sm" style="width: 40px;">
                                <%= idx %>
                            </a>
                        <% } %>
                    </div>
                    <div class="small text-muted">
                        <div><span class="badge bg-success">&nbsp;</span> Answered</div>
                        <div class="mt-1"><span class="badge border border-secondary text-secondary">&nbsp;</span> Unanswered</div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
(function() {
    const totalQuestions = <%= questions.size() %>;
    const initialRemaining = <%= remainingSeconds %>;
    const totalAllowed = <%= allowedSeconds %>;
    const endTimeMs = Date.now() + (initialRemaining * 1000);

    const form = document.getElementById("examForm");
    const timerDisplay = document.getElementById("timerDisplay");
    const timerBox = document.getElementById("timerBox");
    const timedOutInput = document.getElementById("timedOutInput");
    const answeredCountEl = document.getElementById("answeredCount");
    const progressBar = document.getElementById("answerProgressBar");

    let submitting = false;

    function formatTime(sec) {
        const hrs = Math.floor(sec / 3600);
        const mins = Math.floor((sec % 3600) / 60);
        const remSec = sec % 60;
        const mm = String(mins).padStart(2, "0");
        const ss = String(remSec).padStart(2, "0");
        if (hrs > 0) {
            return String(hrs).padStart(2, "0") + ":" + mm + ":" + ss;
        }
        return mm + ":" + ss;
    }

    function updateProgress() {
        let answered = 0;
        const cards = document.querySelectorAll(".question-card");
        cards.forEach(function(card) {
            const qIndex = card.getAttribute("data-qindex");
            const checked = card.querySelector("input[type='radio']:checked");
            const pill = document.getElementById("nav-pill-" + qIndex);
            if (checked) {
                answered++;
                if (pill) {
                    pill.classList.remove("btn-outline-secondary");
                    pill.classList.add("btn-success");
                }
            } else if (pill) {
                pill.classList.remove("btn-success");
                pill.classList.add("btn-outline-secondary");
            }
        });
        answeredCountEl.textContent = answered;
        const pct = totalQuestions > 0 ? Math.round((answered / totalQuestions) * 100) : 0;
        progressBar.style.width = pct + "%";
        return answered;
    }

    function submitQuiz(autoTimeout) {
        if (submitting) return;
        submitting = true;
        if (autoTimeout) {
            timedOutInput.value = "true";
        }
        form.submit();
    }

    function handleManualSubmit() {
        const answered = updateProgress();
        const unanswered = totalQuestions - answered;
        const promptMsg = unanswered > 0
            ? "You have " + unanswered + " unanswered question(s). Submit quiz anyway?"
            : "Are you sure you want to submit your quiz?";
        if (confirm(promptMsg)) {
            submitQuiz(false);
        }
    }

    function tickTimer() {
        const remaining = Math.max(0, Math.ceil((endTimeMs - Date.now()) / 1000));
        timerDisplay.textContent = formatTime(remaining);

        timerBox.classList.remove("bg-primary", "bg-warning", "text-dark", "bg-danger", "text-white", "timer-pulse");
        if (remaining <= 60) {
            timerBox.classList.add("bg-danger", "text-white", "timer-pulse");
        } else if (remaining <= Math.min(120, Math.floor(totalAllowed * 0.25))) {
            timerBox.classList.add("bg-warning", "text-dark");
        } else {
            timerBox.classList.add("bg-primary", "text-white");
        }

        if (remaining <= 0) {
            clearInterval(timerInterval);
            submitQuiz(true);
        }
    }

    document.querySelectorAll(".option-input").forEach(function(input) {
        input.addEventListener("change", updateProgress);
    });

    document.querySelectorAll(".clear-btn").forEach(function(btn) {
        btn.addEventListener("click", function() {
            const name = btn.getAttribute("data-qname");
            document.querySelectorAll("input[name='" + name + "']").forEach(function(r) {
                r.checked = false;
            });
            updateProgress();
        });
    });

    document.getElementById("topSubmitBtn").addEventListener("click", handleManualSubmit);
    document.getElementById("bottomSubmitBtn").addEventListener("click", handleManualSubmit);

    window.addEventListener("beforeunload", function(e) {
        if (!submitting) {
            e.preventDefault();
            e.returnValue = "";
        }
    });

    updateProgress();
    tickTimer();
    const timerInterval = setInterval(tickTimer, 500);
})();
</script>
</body>
</html>
