package kantinku.service;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class JDBC {

    private Connection con;
    private PreparedStatement stmt;
    private boolean connected;
    private String message;

    public JDBC() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection("jdbc:mysql://localhost:3306/db_kantinku", "root", "");
            connected = true;
            message = "DB connected";
        } catch (ClassNotFoundException | SQLException e) {
            connected = false;
            message = e.getMessage();
        }
    }

    public boolean isConnected() {
        return connected;
    }

    public String getMessage() {
        return message;
    }

    private void prepare(String query, boolean ambilKunci, Object... params) throws SQLException {
        if (stmt != null) {
            stmt.close();
        }
        if (ambilKunci) {
            stmt = con.prepareStatement(query, Statement.RETURN_GENERATED_KEYS);
        } else {
            stmt = con.prepareStatement(query);
        }
        for (int i = 0; i < params.length; i++) {
            stmt.setObject(i + 1, params[i]);
        }
    }

    public int runQuery(String query, Object... params) {
        try {
            prepare(query, false, params);
            int result = stmt.executeUpdate();
            message = "info: " + result + " rows affected";
            return result;
        } catch (SQLException e) {
            message = e.getMessage();
            return -1;
        }
    }

    public int insertAmbilId(String query, Object... params) {
        try {
            prepare(query, true, params);
            stmt.executeUpdate();
            try (ResultSet kunci = stmt.getGeneratedKeys()) {
                if (kunci.next()) {
                    return kunci.getInt(1);
                }
            }
            return -1;
        } catch (SQLException e) {
            message = e.getMessage();
            return -1;
        }
    }

    public ResultSet getData(String query, Object... params) {
        ResultSet rs = null;
        try {
            prepare(query, false, params);
            rs = stmt.executeQuery();
        } catch (SQLException e) {
            message = e.getMessage();
        }
        return rs;
    }

    public boolean mulaiTransaksi() {
        try {
            con.setAutoCommit(false);
            return true;
        } catch (SQLException e) {
            message = e.getMessage();
            return false;
        }
    }

    public boolean simpanTransaksi() {
        try {
            con.commit();
            con.setAutoCommit(true);
            return true;
        } catch (SQLException e) {
            message = e.getMessage();
            return false;
        }
    }

    public void batalkanTransaksi() {
        try {
            con.rollback();
            con.setAutoCommit(true);
        } catch (SQLException e) {
            message = e.getMessage();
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
            message = "DB disconnected";
        } catch (SQLException e) {
            message = e.getMessage();
        }
    }
}
