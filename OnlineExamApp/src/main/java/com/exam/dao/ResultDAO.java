package com.exam.dao;

import com.exam.model.ExamResult;
import com.exam.model.ResultAnswer;
import com.exam.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

public class ResultDAO {

    public int saveDetailedResult(ExamResult result, List<ResultAnswer> answers) {
        String insertResultSql = "INSERT INTO results "
                + "(student_id, exam_id, exam_title, score, total_questions, correct_count, wrong_count, "
                + "unanswered_count, passing_percentage, duration_minutes, time_taken_seconds, timed_out, exam_date) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())";
        String insertAnswerSql = "INSERT INTO result_answers "
                + "(result_id, question_id, question_text, opt_a, opt_b, opt_c, opt_d, correct_opt, selected_opt, is_correct) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection()) {
            con.setAutoCommit(false);
            try {
                int generatedResultId = -1;
                try (PreparedStatement ps = con.prepareStatement(insertResultSql, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, result.getStudentId());
                    ps.setInt(2, result.getExamId());
                    ps.setString(3, result.getExamTitle());
                    ps.setInt(4, result.getScore());
                    ps.setInt(5, result.getTotalQuestions());
                    ps.setInt(6, result.getCorrectCount());
                    ps.setInt(7, result.getWrongCount());
                    ps.setInt(8, result.getUnansweredCount());
                    ps.setInt(9, result.getPassingPercentage());
                    ps.setInt(10, result.getDurationMinutes());
                    ps.setInt(11, result.getTimeTakenSeconds());
                    ps.setBoolean(12, result.isTimedOut());
                    ps.executeUpdate();
                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (keys.next()) {
                            generatedResultId = keys.getInt(1);
                        }
                    }
                }

                if (generatedResultId <= 0) {
                    con.rollback();
                    return -1;
                }

                try (PreparedStatement psAns = con.prepareStatement(insertAnswerSql)) {
                    for (ResultAnswer ans : answers) {
                        psAns.setInt(1, generatedResultId);
                        if (ans.getQuestionId() != null) {
                            psAns.setInt(2, ans.getQuestionId());
                        } else {
                            psAns.setNull(2, Types.INTEGER);
                        }
                        psAns.setString(3, ans.getQuestionText());
                        psAns.setString(4, ans.getOptA());
                        psAns.setString(5, ans.getOptB());
                        psAns.setString(6, ans.getOptC());
                        psAns.setString(7, ans.getOptD());
                        psAns.setString(8, ans.getCorrectOpt());
                        if (ans.getSelectedOpt() != null && !ans.getSelectedOpt().isBlank()) {
                            psAns.setString(9, ans.getSelectedOpt());
                        } else {
                            psAns.setNull(9, Types.CHAR);
                        }
                        psAns.setBoolean(10, ans.isCorrect());
                        psAns.addBatch();
                    }
                    psAns.executeBatch();
                }

                con.commit();
                return generatedResultId;
            } catch (SQLException e) {
                con.rollback();
                throw e;
            } finally {
                con.setAutoCommit(true);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }

    public ExamResult getResultByIdForStudent(int resultId, int studentId) {
        String sql = "SELECT r.*, s.full_name, s.email "
                + "FROM results r JOIN students s ON r.student_id = s.id "
                + "WHERE r.id = ? AND r.student_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, resultId);
            ps.setInt(2, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResult(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public ExamResult getResultByIdForAdmin(int resultId) {
        String sql = "SELECT r.*, s.full_name, s.email "
                + "FROM results r JOIN students s ON r.student_id = s.id "
                + "WHERE r.id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, resultId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResult(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<ResultAnswer> getResultAnswers(int resultId) {
        List<ResultAnswer> list = new ArrayList<>();
        String sql = "SELECT * FROM result_answers WHERE result_id = ? ORDER BY id ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, resultId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ResultAnswer ans = new ResultAnswer();
                    ans.setId(rs.getInt("id"));
                    ans.setResultId(rs.getInt("result_id"));
                    int qId = rs.getInt("question_id");
                    ans.setQuestionId(rs.wasNull() ? null : qId);
                    ans.setQuestionText(rs.getString("question_text"));
                    ans.setOptA(rs.getString("opt_a"));
                    ans.setOptB(rs.getString("opt_b"));
                    ans.setOptC(rs.getString("opt_c"));
                    ans.setOptD(rs.getString("opt_d"));
                    ans.setCorrectOpt(rs.getString("correct_opt"));
                    ans.setSelectedOpt(rs.getString("selected_opt"));
                    ans.setCorrect(rs.getBoolean("is_correct"));
                    list.add(ans);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<ExamResult> getResultsByStudentId(int studentId) {
        List<ExamResult> list = new ArrayList<>();
        String sql = "SELECT r.*, s.full_name, s.email "
                + "FROM results r JOIN students s ON r.student_id = s.id "
                + "WHERE r.student_id = ? "
                + "ORDER BY r.exam_date DESC, r.id DESC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResult(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<ExamResult> getAllResults() {
        List<ExamResult> list = new ArrayList<>();
        String sql = "SELECT r.*, s.full_name, s.email "
                + "FROM results r JOIN students s ON r.student_id = s.id "
                + "ORDER BY r.exam_date DESC, r.id DESC";
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapResult(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    private ExamResult mapResult(ResultSet rs) throws SQLException {
        ExamResult r = new ExamResult();
        r.setId(rs.getInt("id"));
        r.setStudentId(rs.getInt("student_id"));
        r.setStudentName(rs.getString("full_name"));
        r.setStudentEmail(rs.getString("email"));
        r.setExamId(rs.getInt("exam_id"));
        r.setExamTitle(rs.getString("exam_title"));
        r.setScore(rs.getInt("score"));
        r.setTotalQuestions(rs.getInt("total_questions"));
        r.setCorrectCount(rs.getInt("correct_count"));
        r.setWrongCount(rs.getInt("wrong_count"));
        r.setUnansweredCount(rs.getInt("unanswered_count"));
        r.setPassingPercentage(rs.getInt("passing_percentage"));
        r.setDurationMinutes(rs.getInt("duration_minutes"));
        r.setTimeTakenSeconds(rs.getInt("time_taken_seconds"));
        r.setTimedOut(rs.getBoolean("timed_out"));
        r.setExamDate(rs.getTimestamp("exam_date"));
        return r;
    }
}
