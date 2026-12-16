package com.exam.controller;

import com.exam.dao.ExamDAO;
import com.exam.dao.QuestionsDAO;
import com.exam.dao.ResultDAO;
import com.exam.model.Exam;
import com.exam.model.ExamResult;
import com.exam.model.Question;
import com.exam.model.ResultAnswer;
import com.exam.util.HtmlUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;

@WebServlet("/SubmitExamServlet")
public class SubmitExamServlet extends HttpServlet {
    private static final Set<String> VALID_OPTIONS = Set.of("A", "B", "C", "D");

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect("student_dashboard.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("studentId") == null) {
            response.sendRedirect("student_login.jsp?error=" + HtmlUtil.urlEncode("Please login first"));
            return;
        }
        int studentId = (Integer) session.getAttribute("studentId");

        Integer examId = parsePositiveInt(request.getParameter("examId"));
        if (examId == null) {
            response.sendRedirect("student_dashboard.jsp?error=" + HtmlUtil.urlEncode("Invalid exam submission."));
            return;
        }

        // Prevent duplicate submissions (e.g. double click or browser back/refresh)
        String tokenKey = "examAttemptToken_" + examId;
        String lastResultKey = "lastResultId_" + examId;
        String submittedToken = request.getParameter("attemptToken");
        Object expectedToken = session.getAttribute(tokenKey);
        if (expectedToken == null || !expectedToken.equals(submittedToken)) {
            Object existingResultId = session.getAttribute(lastResultKey);
            if (existingResultId != null) {
                response.sendRedirect("result.jsp?resultId=" + existingResultId);
                return;
            }
            response.sendRedirect("student_dashboard.jsp?error=" + HtmlUtil.urlEncode("This quiz session has expired or was already submitted."));
            return;
        }

        ExamDAO examDAO = new ExamDAO();
        Exam exam = examDAO.getExamById(examId);
        if (exam == null) {
            response.sendRedirect("student_dashboard.jsp?error=" + HtmlUtil.urlEncode("Selected quiz no longer exists."));
            return;
        }

        QuestionsDAO qDao = new QuestionsDAO();
        List<Question> questions = qDao.getQuestionsByExamId(examId);
        if (questions.isEmpty()) {
            response.sendRedirect("student_dashboard.jsp?error=" + HtmlUtil.urlEncode("This quiz has no questions to grade."));
            return;
        }

        String startKey = "examStartTime_" + examId;
        long nowMillis = System.currentTimeMillis();
        Object startAttr = session.getAttribute(startKey);
        int allowedSeconds = Math.max(1, exam.getDurationMinutes()) * 60;
        int timeTakenSeconds = 0;
        boolean timedOut = "true".equalsIgnoreCase(request.getParameter("timedOut"));
        if (startAttr instanceof Long startMillis) {
            long elapsedSeconds = Math.max(0L, (nowMillis - startMillis) / 1000L);
            if (elapsedSeconds > allowedSeconds + 5L) {
                timedOut = true;
            }
            timeTakenSeconds = (int) Math.min(elapsedSeconds, allowedSeconds);
        }

        int correctCount = 0;
        int wrongCount = 0;
        int unansweredCount = 0;
        List<ResultAnswer> answerDetails = new ArrayList<>(questions.size());

        for (Question q : questions) {
            String rawSelected = request.getParameter("q_" + q.getId());
            String selected = null;
            if (rawSelected != null && !rawSelected.trim().isEmpty()) {
                String candidate = rawSelected.trim().toUpperCase();
                if (VALID_OPTIONS.contains(candidate)) {
                    selected = candidate;
                }
            }

            boolean isCorrect = false;
            if (selected == null) {
                unansweredCount++;
            } else if (selected.equalsIgnoreCase(q.getCorrect_opt())) {
                correctCount++;
                isCorrect = true;
            } else {
                wrongCount++;
            }

            ResultAnswer ra = new ResultAnswer();
            ra.setQuestionId(q.getId());
            ra.setQuestionText(q.getQuestion());
            ra.setOptA(q.getOpt_a());
            ra.setOptB(q.getOpt_b());
            ra.setOptC(q.getOpt_c());
            ra.setOptD(q.getOpt_d());
            ra.setCorrectOpt(q.getCorrect_opt().toUpperCase());
            ra.setSelectedOpt(selected);
            ra.setCorrect(isCorrect);
            answerDetails.add(ra);
        }

        ExamResult examResult = new ExamResult();
        examResult.setStudentId(studentId);
        examResult.setExamId(exam.getId());
        examResult.setExamTitle(exam.getTitle());
        examResult.setScore(correctCount);
        examResult.setTotalQuestions(questions.size());
        examResult.setCorrectCount(correctCount);
        examResult.setWrongCount(wrongCount);
        examResult.setUnansweredCount(unansweredCount);
        examResult.setPassingPercentage(exam.getPassingPercentage());
        examResult.setDurationMinutes(exam.getDurationMinutes());
        examResult.setTimeTakenSeconds(timeTakenSeconds);
        examResult.setTimedOut(timedOut);

        int resultId = new ResultDAO().saveDetailedResult(examResult, answerDetails);
        session.removeAttribute(tokenKey);
        session.removeAttribute(startKey);

        if (resultId > 0) {
            session.setAttribute(lastResultKey, resultId);
            response.sendRedirect("result.jsp?resultId=" + resultId);
        } else {
            response.sendRedirect("student_dashboard.jsp?error="
                    + HtmlUtil.urlEncode("Failed to save your exam result. Please contact support."));
        }
    }

    private Integer parsePositiveInt(String val) {
        if (val == null || val.trim().isEmpty()) {
            return null;
        }
        try {
            int parsed = Integer.parseInt(val.trim());
            return parsed > 0 ? parsed : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
