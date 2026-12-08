package config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class JDBC {
    private static final String URL = "jdbc:mysql://localhost:3306/db_barang?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Jakarta";
    private static final String USER = "root";
    private static final String PASSWORD = "";

    private Connection con;
    private Statement stmt;
    private boolean isConnected;
    private String message;

    public void connect() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection(URL, USER, PASSWORD);
            stmt = con.createStatement();
            isConnected = true;
            message = "Database terhubung";
        } catch (ClassNotFoundException | SQLException e) {
            isConnected = false;
            message = "Koneksi gagal: " + e.getMessage();
        }
    }

    public void disconnect() {
        try {
            if (stmt != null) {
                stmt.close();
            }
            if (con != null) {
                con.close();
            }
            isConnected = false;
        } catch (SQLException e) {
            message = "Gagal menutup koneksi: " + e.getMessage();
        }
    }

    public void runQuery(String query) {
        try {
            connect();
            if (isConnected) {
                int result = stmt.executeUpdate(query);
                message = "Berhasil mengeksekusi query (" + result + " baris terpengaruh)";
            }
        } catch (SQLException e) {
            message = "Query gagal: " + e.getMessage();
        } finally {
            disconnect();
        }
    }

    public ResultSet getData(String query) {
        ResultSet rs = null;
        try {
            connect();
            if (isConnected) {
                rs = stmt.executeQuery(query);
            }
        } catch (SQLException e) {
            message = "Gagal mengambil data: " + e.getMessage();
        }
        return rs;
    }

    public Connection getConnection() {
        if (!isConnected || con == null) {
            connect();
        }
        return con;
    }

    public boolean isConnected() {
        return isConnected;
    }

    public String getMessage() {
        return message;
    }
}