package com.exam.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    private static final String URL = System.getenv().getOrDefault(
            "ONLINE_EXAM_DB_URL",
            "jdbc:mysql://localhost:3306/online_exam_portal?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
    );
    private static final String USER = System.getenv().getOrDefault("ONLINE_EXAM_DB_USER", "root");
    private static final String PASS = System.getenv().getOrDefault("ONLINE_EXAM_DB_PASSWORD", "root");

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC driver is missing", e);
        }
        return DriverManager.getConnection(URL, USER, PASS);
    }
}
