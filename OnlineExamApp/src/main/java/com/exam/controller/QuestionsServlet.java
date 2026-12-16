package com.exam.controller;

import com.exam.dao.QuestionsDAO;
import com.exam.model.Question;
import com.exam.util.HtmlUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Set;

@WebServlet("/QuestionServlet")
public class QuestionsServlet extends HttpServlet {
    private static final Set<String> VALID_OPTIONS = Set.of("A", "B", "C", "D");
    private final QuestionsDAO questionDAO = new QuestionsDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminUser") == null) {
            response.sendRedirect("admin_login.jsp?error=" + HtmlUtil.urlEncode("Please login first"));
            return;
        }

        String action = request.getParameter("action");
        String filterExamId = request.getParameter("filterExamId");

        if ("add".equals(action)) {
            Question q = parseAndValidateQuestion(request, false);
            if (q == null) {
                redirect(response, filterExamId, null, "Please fill all question fields, select a quiz, and choose a valid correct option.");
                return;
            }
            boolean ok = questionDAO.addQuestion(q);
            String redirectExam = (filterExamId != null && !filterExamId.isBlank()) ? filterExamId : String.valueOf(q.getExamId());
            if (ok) {
                redirect(response, redirectExam, "Question added successfully.", null);
            } else {
                redirect(response, redirectExam, null, "Failed to add question. Please verify the selected quiz exists.");
            }
        } else if ("update".equals(action)) {
            Question q = parseAndValidateQuestion(request, true);
            if (q == null) {
                redirect(response, filterExamId, null, "Invalid question update details.");
                return;
            }
            if (questionDAO.updateQuestion(q)) {
                redirect(response, filterExamId, "Question updated successfully.", null);
            } else {
                redirect(response, filterExamId, null, "Failed to update question.");
            }
        } else if ("delete".equals(action)) {
            Integer id = parsePositiveInt(request.getParameter("id"));
            if (id == null) {
                redirect(response, filterExamId, null, "Invalid question ID.");
                return;
            }
            if (questionDAO.deleteQuestion(id)) {
                redirect(response, filterExamId, "Question deleted successfully.", null);
            } else {
                redirect(response, filterExamId, null, "Failed to delete question.");
            }
        } else {
            redirect(response, filterExamId, null, "Unsupported question action.");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminUser") == null) {
            response.sendRedirect("admin_login.jsp?error=" + HtmlUtil.urlEncode("Please login first"));
            return;
        }
        response.sendRedirect("admin_dashboard.jsp?tab=questions");
    }

    private Question parseAndValidateQuestion(HttpServletRequest request, boolean requireId) {
        Integer id = null;
        if (requireId) {
            id = parsePositiveInt(request.getParameter("id"));
            if (id == null) {
                return null;
            }
        }
        Integer examId = parsePositiveInt(request.getParameter("examId"));
        String questionText = request.getParameter("questionText");
        String optA = request.getParameter("optionA");
        String optB = request.getParameter("optionB");
        String optC = request.getParameter("optionC");
        String optD = request.getParameter("optionD");
        String correct = request.getParameter("correctOption");

        if (examId == null || isBlank(questionText) || isBlank(optA) || isBlank(optB)
                || isBlank(optC) || isBlank(optD) || correct == null) {
            return null;
        }
        String cleanCorrect = correct.trim().toUpperCase();
        if (!VALID_OPTIONS.contains(cleanCorrect)) {
            return null;
        }

        Question q = new Question();
        if (id != null) {
            q.setId(id);
        }
        q.setExamId(examId);
        q.setQuestion(questionText.trim());
        q.setOpt_a(optA.trim());
        q.setOpt_b(optB.trim());
        q.setOpt_c(optC.trim());
        q.setOpt_d(optD.trim());
        q.setCorrect_opt(cleanCorrect);
        return q;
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

    private boolean isBlank(String val) {
        return val == null || val.trim().isEmpty();
    }

    private void redirect(HttpServletResponse response, String filterExamId, String msg, String error) throws IOException {
        StringBuilder url = new StringBuilder("admin_dashboard.jsp?tab=questions");
        if (filterExamId != null && !filterExamId.isBlank()) {
            url.append("&examId=").append(HtmlUtil.urlEncode(filterExamId.trim()));
        }
        if (msg != null) {
            url.append("&msg=").append(HtmlUtil.urlEncode(msg));
        }
        if (error != null) {
            url.append("&error=").append(HtmlUtil.urlEncode(error));
        }
        response.sendRedirect(url.toString());
    }
}
