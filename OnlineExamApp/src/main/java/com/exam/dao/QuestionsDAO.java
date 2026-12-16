package com.exam.dao;

import com.exam.model.Question;
import com.exam.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class QuestionsDAO {

    public boolean addQuestion(Question q) {
        String query = "INSERT INTO questions (exam_id, question, opt_a, opt_b, opt_c, opt_d, correct_opt) VALUES (?,?,?,?,?,?,?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {
            ps.setInt(1, q.getExamId());
            ps.setString(2, q.getQuestion().trim());
            ps.setString(3, q.getOpt_a().trim());
            ps.setString(4, q.getOpt_b().trim());
            ps.setString(5, q.getOpt_c().trim());
            ps.setString(6, q.getOpt_d().trim());
            ps.setString(7, q.getCorrect_opt().trim().toUpperCase());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public List<Question> getAllQuestions() {
        List<Question> list = new ArrayList<>();
        String query = "SELECT q.id, q.exam_id, e.title AS exam_title, q.question, q.opt_a, q.opt_b, q.opt_c, q.opt_d, q.correct_opt "
                + "FROM questions q JOIN exams e ON q.exam_id = e.id "
                + "ORDER BY q.exam_id ASC, q.id ASC";
        try (Connection con = DBConnection.getConnection();
             Statement st = con.createStatement();
             ResultSet rs = st.executeQuery(query)) {
            while (rs.next()) {
                list.add(mapQuestion(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Question> getQuestionsByExamId(int examId) {
        List<Question> list = new ArrayList<>();
        String query = "SELECT q.id, q.exam_id, e.title AS exam_title, q.question, q.opt_a, q.opt_b, q.opt_c, q.opt_d, q.correct_opt "
                + "FROM questions q JOIN exams e ON q.exam_id = e.id "
                + "WHERE q.exam_id = ? "
                + "ORDER BY q.id ASC";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {
            ps.setInt(1, examId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapQuestion(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean deleteQuestion(int id) {
        String sql = "DELETE FROM questions WHERE id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateQuestion(Question q) {
        String sql = "UPDATE questions SET exam_id=?, question=?, opt_a=?, opt_b=?, opt_c=?, opt_d=?, correct_opt=? WHERE id=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, q.getExamId());
            ps.setString(2, q.getQuestion().trim());
            ps.setString(3, q.getOpt_a().trim());
            ps.setString(4, q.getOpt_b().trim());
            ps.setString(5, q.getOpt_c().trim());
            ps.setString(6, q.getOpt_d().trim());
            ps.setString(7, q.getCorrect_opt().trim().toUpperCase());
            ps.setInt(8, q.getId());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private Question mapQuestion(ResultSet rs) throws SQLException {
        Question q = new Question();
        q.setId(rs.getInt("id"));
        q.setExamId(rs.getInt("exam_id"));
        q.setExamTitle(rs.getString("exam_title"));
        q.setQuestion(rs.getString("question"));
        q.setOpt_a(rs.getString("opt_a"));
        q.setOpt_b(rs.getString("opt_b"));
        q.setOpt_c(rs.getString("opt_c"));
        q.setOpt_d(rs.getString("opt_d"));
        q.setCorrect_opt(rs.getString("correct_opt"));
        return q;
    }
}
