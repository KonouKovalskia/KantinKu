package kantinku.model;

import java.io.Serializable;

public class Pengguna implements Serializable {

    private int id;
    private String username;
    private String nama;
    private String role;

    public Pengguna(int id, String username, String nama, String role) {
        this.id = id;
        this.username = username;
        this.nama = nama;
        this.role = role;
    }

    public int getId() {
        return id;
    }

    public String getUsername() {
        return username;
    }

    public String getNama() {
        return nama;
    }

    public String getRole() {
        return role;
    }

    public boolean isAdmin() {
        return "admin".equals(role);
    }
}
