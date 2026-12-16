package com.exam.controller;

import com.exam.dao.ExamDAO;
import com.exam.model.Exam;
import com.exam.util.HtmlUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/ExamServlet")
public class ExamServlet extends HttpServlet {
    private final ExamDAO examDAO = new ExamDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect("admin_dashboard.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("adminUser") == null) {
            response.sendRedirect("admin_login.jsp?error=" + HtmlUtil.urlEncode("Please login first"));
            return;
        }

        String action = request.getParameter("action");
        try {
            if ("create".equals(action)) {
                Exam exam = parseAndValidateExam(request, false);
                if (exam == null) {
                    redirectError(response, "Invalid quiz details. Title is required, duration must be 1-300 min, passing % must be 1-100.");
                    return;
                }
                int newId = examDAO.createExam(exam);
                if (newId > 0) {
                    response.sendRedirect("admin_dashboard.jsp?tab=questions&examId=" + newId + "&msg="
                            + HtmlUtil.urlEncode("Quiz '" + exam.getTitle() + "' created! You can now add questions to it."));
                } else {
                    redirectError(response, "Failed to create quiz test.");
                }
            } else if ("update".equals(action)) {
                Exam exam = parseAndValidateExam(request, true);
                if (exam == null) {
                    redirectError(response, "Invalid quiz update data.");
                    return;
                }
                if (examDAO.updateExam(exam)) {
                    redirectSuccess(response, "Quiz updated successfully.");
                } else {
                    redirectError(response, "Quiz not found or failed to update.");
                }
            } else if ("toggle".equals(action)) {
                Integer id = parsePositiveInt(request.getParameter("id"));
                if (id == null) {
                    redirectError(response, "Invalid quiz ID.");
                    return;
                }
                if (examDAO.toggleExamStatus(id)) {
                    redirectSuccess(response, "Quiz visibility updated.");
                } else {
                    redirectError(response, "Failed to update quiz status.");
                }
            } else if ("delete".equals(action)) {
                Integer id = parsePositiveInt(request.getParameter("id"));
                if (id == null) {
                    redirectError(response, "Invalid quiz ID.");
                    return;
                }
                if (examDAO.deleteExam(id)) {
                    redirectSuccess(response, "Quiz and its questions deleted successfully.");
                } else {
                    redirectError(response, "Failed to delete quiz.");
                }
            } else {
                redirectError(response, "Unknown quiz action.");
            }
        } catch (SQLException e) {
            getServletContext().log("Exam management error", e);
            redirectError(response, "Database error while managing quiz.");
        }
    }

    private Exam parseAndValidateExam(HttpServletRequest request, boolean requireId) {
        Integer id = null;
        if (requireId) {
            id = parsePositiveInt(request.getParameter("id"));
            if (id == null) {
                return null;
            }
        }
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        Integer duration = parsePositiveInt(request.getParameter("durationMinutes"));
        Integer passing = parsePositiveInt(request.getParameter("passingPercentage"));
        boolean active = "on".equalsIgnoreCase(request.getParameter("isActive"))
                || "true".equalsIgnoreCase(request.getParameter("isActive"))
                || "1".equals(request.getParameter("isActive"));

        if (title == null || title.trim().isEmpty() || title.trim().length() > 150) {
            return null;
        }
        if (duration == null || duration < 1 || duration > 300) {
            return null;
        }
        if (passing == null || passing < 1 || passing > 100) {
            return null;
        }

        Exam exam = new Exam();
        if (id != null) {
            exam.setId(id);
        }
        exam.setTitle(title.trim());
        exam.setDescription(description != null ? description.trim() : "");
        exam.setDurationMinutes(duration);
        exam.setPassingPercentage(passing);
        exam.setActive(active);
        return exam;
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

    private void redirectSuccess(HttpServletResponse response, String message) throws IOException {
        response.sendRedirect("admin_dashboard.jsp?tab=exams&msg=" + HtmlUtil.urlEncode(message));
    }

    private void redirectError(HttpServletResponse response, String message) throws IOException {
        response.sendRedirect("admin_dashboard.jsp?tab=exams&error=" + HtmlUtil.urlEncode(message));
    }
}
