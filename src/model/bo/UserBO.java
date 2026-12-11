package model.bo;

import java.sql.SQLException;
import java.util.List;
import model.bean.User;
import model.dao.UserDAO;

/**
 * Business Object xử lý nghiệp vụ người dùng & phân quyền (Controller -> BO -> DAO).
 */
public class UserBO {

    private final UserDAO userDAO = new UserDAO();

    public User authenticate(String username, String rawPassword) throws SQLException {
        User user = userDAO.findByUsername(username);
        if (user == null) {
            return null;
        }
        if (!PasswordUtil.verifyPassword(rawPassword, user.getPasswordHash())) {
            return null;
        }
        return user;
    }

    public User findByUsername(String username) throws SQLException {
        return userDAO.findByUsername(username);
    }

    public User findByEmail(String email) throws SQLException {
        return userDAO.findByEmail(email);
    }

    public void resetPassword(int userId, String rawPassword) throws SQLException {
        userDAO.updatePasswordHash(userId, PasswordUtil.hashPassword(rawPassword));
    }

    public boolean existsEmailForOtherUser(String email, int excludeUserId) throws SQLException {
        return userDAO.existsEmailForOtherUser(email, excludeUserId);
    }

    public void updateProfile(int userId, String fullName, String phone, String email, String avatarUrl) throws SQLException {
        userDAO.updateProfile(userId, fullName, phone, email, avatarUrl);
    }

    public User findById(int id) throws SQLException {
        return userDAO.findById(id);
    }

    public boolean existsByUsernameOrEmail(String username, String email) throws SQLException {
        return userDAO.existsByUsernameOrEmail(username, email);
    }

    public int registerUser(String username, String rawPassword, String fullName, String phone, String email)
            throws SQLException {
        User user = new User();
        user.setUsername(username);
        user.setPasswordHash(PasswordUtil.hashPassword(rawPassword));
        user.setFullName(fullName);
        user.setPhone(phone);
        user.setEmail(email);
        user.setRole("USER");
        user.setStatus("ACTIVE");
        return userDAO.create(user);
    }

    public void ensureSeedPasswords() {
        try {
            User admin = userDAO.findByUsername("admin");
            if (admin != null && "SEED_ADMIN".equals(admin.getPasswordHash())) {
                userDAO.updatePasswordHash(admin.getId(), PasswordUtil.hashPassword("Admin@123"));
            }
            for (User u : userDAO.findAll(null)) {
                if ("SEED_USER".equals(u.getPasswordHash())) {
                    userDAO.updatePasswordHash(u.getId(), PasswordUtil.hashPassword("User@123"));
                }
            }
        } catch (SQLException e) {
            System.err.println("[UserBO] Lỗi chuẩn hóa mật khẩu mẫu: " + e.getMessage());
        }
    }

    public List<User> findAll(String keyword) throws SQLException {
        return userDAO.findAll(keyword);
    }

    public String toggleRole(int userId) throws SQLException {
        User target = userDAO.findById(userId);
        if (target == null) return null;
        String nextRole = "ADMIN".equals(target.getRole()) ? "USER" : "ADMIN";
        userDAO.updateRole(userId, nextRole);
        return target.getUsername() + " -> " + nextRole;
    }

    public String toggleStatus(int userId) throws SQLException {
        User target = userDAO.findById(userId);
        if (target == null) return null;
        String nextStatus = "ACTIVE".equals(target.getStatus()) ? "LOCKED" : "ACTIVE";
        userDAO.updateStatus(userId, nextStatus);
        return target.getUsername() + " -> " + nextStatus;
    }

    public String deleteUser(int userId) throws SQLException {
        User target = userDAO.findById(userId);
        if (target == null) return null;
        userDAO.deleteById(userId);
        return target.getUsername();
    }

    public int countAll() throws SQLException {
        return userDAO.countAll();
    }
}
