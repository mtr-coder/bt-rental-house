package model.bo;

import java.sql.SQLException;
import java.util.List;
import model.bean.District;
import model.dao.DistrictDAO;

/**
 * Business Object quản lý danh mục quận / huyện.
 */
public class DistrictBO {

    private final DistrictDAO districtDAO = new DistrictDAO();

    public List<District> findAllWithCounts() throws SQLException {
        return districtDAO.findAllWithCounts();
    }
}
