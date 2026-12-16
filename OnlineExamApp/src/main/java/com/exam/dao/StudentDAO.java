package com.exam.dao;

import com.exam.model.Student;
import com.exam.util.DBConnection;
import com.exam.util.PasswordUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;

public class StudentDAO {

    public boolean registerStudent(Student s) throws SQLException {
        String sql = "INSERT INTO students (full_name, email, password) VALUES (?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, s.getFullName().trim());
            ps.setString(2, s.getEmail().trim().toLowerCase());
            ps.setString(3, PasswordUtil.hashPassword(s.getPassword()));
            return ps.executeUpdate() > 0;
        } catch (SQLIntegrityConstraintViolationException e) {
            return false;
        }
    }

    public Student loginStudent(String email, String password) throws SQLException {
        if (email == null || password == null) {
            return null;
        }
        String sql = "SELECT id, full_name, email, password FROM students WHERE email = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                String storedPassword = rs.getString("password");
                if (!PasswordUtil.verifyPassword(password, storedPassword)) {
                    return null;
                }
                int studentId = rs.getInt("id");
                if (PasswordUtil.needsRehash(storedPassword)) {
                    upgradePasswordHash(con, studentId, PasswordUtil.hashPassword(password));
                }
                Student s = new Student();
                s.setId(studentId);
                s.setFullName(rs.getString("full_name"));
                s.setEmail(rs.getString("email"));
                return s;
            }
        }
    }

    private void upgradePasswordHash(Connection con, int studentId, String hashed) {
        String sql = "UPDATE students SET password = ? WHERE id = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, hashed);
            ps.setInt(2, studentId);
            ps.executeUpdate();
        } catch (SQLException ignored) {
            // Non-fatal: login still succeeded.
        }
    }
}
