package com.exam.dao;

import com.exam.util.DBConnection;
import com.exam.util.PasswordUtil;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class AdminDAO {

    public boolean authenticate(String username, String password) throws SQLException {
        if (username == null || password == null) {
            return false;
        }
        String sql = "SELECT id, password FROM admin WHERE username = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, username.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return false;
                }
                int adminId = rs.getInt("id");
                String storedPassword = rs.getString("password");
                if (!PasswordUtil.verifyPassword(password, storedPassword)) {
                    return false;
                }
                if (PasswordUtil.needsRehash(storedPassword)) {
                    upgradePasswordHash(con, adminId, PasswordUtil.hashPassword(password));
                }
                return true;
            }
        }
    }

    private void upgradePasswordHash(Connection con, int adminId, String hashed) {
        String sql = "UPDATE admin SET password = ? WHERE id = ?";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, hashed);
            ps.setInt(2, adminId);
            ps.executeUpdate();
        } catch (SQLException ignored) {
            // Non-fatal: login still succeeded.
        }
    }
}
