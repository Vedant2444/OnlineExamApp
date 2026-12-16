package com.exam.dao;

import com.exam.model.Exam;
import com.exam.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class ExamDAO {

    public int createExam(Exam exam) throws SQLException {
        String sql = "INSERT INTO exams (title, description, duration_minutes, passing_percentage, is_active) VALUES (?, ?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, exam.getTitle().trim());
            ps.setString(2, exam.getDescription() != null ? exam.getDescription().trim() : "");
            ps.setInt(3, exam.getDurationMinutes());
            ps.setInt(4, exam.getPassingPercentage());
            ps.setBoolean(5, exam.isActive());
            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet keys = ps.getGeneratedKeys()) {
                    if (keys.next()) {
                        return keys.getInt(1);
                    }
                }
            }
        }
        return -1;
    }

    public boolean updateExam(Exam exam) throws SQLException {
        String sql = "UPDATE exams SET title = ?, description = ?, duration_minutes = ?, passing_percentage = ?, is_active = ? WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, exam.getTitle().trim());
            ps.setString(2, exam.getDescription() != null ? exam.getDescription().trim() : "");
            ps.setInt(3, exam.getDurationMinutes());
            ps.setInt(4, exam.getPassingPercentage());
            ps.setBoolean(5, exam.isActive());
            ps.setInt(6, exam.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean toggleExamStatus(int examId) throws SQLException {
        String sql = "UPDATE exams SET is_active = NOT is_active WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, examId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteExam(int examId) throws SQLException {
        String sql = "DELETE FROM exams WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, examId);
            return ps.executeUpdate() > 0;
        }
    }

    public List<Exam> getAllExams() {
        List<Exam> list = new ArrayList<>();
        String sql = "SELECT e.id, e.title, e.description, e.duration_minutes, e.passing_percentage, e.is_active, e.created_at, "
                + "COUNT(q.id) AS question_count "
                + "FROM exams e LEFT JOIN questions q ON q.exam_id = e.id "
                + "GROUP BY e.id, e.title, e.description, e.duration_minutes, e.passing_percentage, e.is_active, e.created_at "
                + "ORDER BY e.created_at DESC, e.id DESC";
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapExam(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Exam> getActiveExams() {
        List<Exam> list = new ArrayList<>();
        String sql = "SELECT e.id, e.title, e.description, e.duration_minutes, e.passing_percentage, e.is_active, e.created_at, "
                + "COUNT(q.id) AS question_count "
                + "FROM exams e LEFT JOIN questions q ON q.exam_id = e.id "
                + "WHERE e.is_active = 1 "
                + "GROUP BY e.id, e.title, e.description, e.duration_minutes, e.passing_percentage, e.is_active, e.created_at "
                + "ORDER BY e.created_at DESC, e.id DESC";
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                list.add(mapExam(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Exam getExamById(int examId) {
        String sql = "SELECT e.id, e.title, e.description, e.duration_minutes, e.passing_percentage, e.is_active, e.created_at, "
                + "COUNT(q.id) AS question_count "
                + "FROM exams e LEFT JOIN questions q ON q.exam_id = e.id "
                + "WHERE e.id = ? "
                + "GROUP BY e.id, e.title, e.description, e.duration_minutes, e.passing_percentage, e.is_active, e.created_at";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, examId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapExam(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    private Exam mapExam(ResultSet rs) throws SQLException {
        Exam exam = new Exam();
        exam.setId(rs.getInt("id"));
        exam.setTitle(rs.getString("title"));
        exam.setDescription(rs.getString("description"));
        exam.setDurationMinutes(rs.getInt("duration_minutes"));
        exam.setPassingPercentage(rs.getInt("passing_percentage"));
        exam.setActive(rs.getBoolean("is_active"));
        exam.setCreatedAt(rs.getTimestamp("created_at"));
        exam.setQuestionCount(rs.getInt("question_count"));
        return exam;
    }
}
