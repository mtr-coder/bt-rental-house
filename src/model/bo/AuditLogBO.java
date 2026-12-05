package model.bo;

import java.sql.SQLException;
import java.util.List;
import model.bean.AuditLog;
import model.dao.AuditLogDAO;

/**
 * Business Object ghi và truy vấn nhật ký bảo mật / quản trị (Audit Logs).
 */
public class AuditLogBO {

    private final AuditLogDAO auditLogDAO = new AuditLogDAO();

    public void log(Integer userId, String username, String action, String detail, String ipAddress) {
        auditLogDAO.log(userId, username, action, detail, ipAddress);
    }

    public List<AuditLog> findRecent(int limit) throws SQLException {
        return auditLogDAO.findRecent(limit);
    }
}
