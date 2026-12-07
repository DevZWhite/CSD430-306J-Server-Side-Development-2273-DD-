/**
 * BookUpdateBean - JavaBean that updates one record in the zachary_library_data
 * table of the CSD430 database (Module 8: CRUD Update).
 *
 * BookBean and BookListBean are left unchanged. BookBean supplies the key list and
 * loads one record, BookListBean supplies the genre suggestions, and this bean only
 * performs the UPDATE. The key (book_id) is never changed: it is used only to find
 * the record.
 *
 * The bean connects as the MySQL user student1 / pass (permissions are granted
 * in MySQL by zacharycreateTable.sql, not through this bean).
 *
 * @author Zachary White
 * @Professor Darrell Payne
 * Date 12.06.2026
 * Class: CSD430
 */
package csd430;

import java.io.Serializable;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class BookUpdateBean implements Serializable {

    private static final long serialVersionUID = 1L;

    // ---- Connection settings (same database, user, and table as the other beans) ----
    private static final String URL =
        "jdbc:mysql://localhost:3306/CSD430?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String USER = "student1";
    private static final String PASSWORD = "pass";
    private static final String TABLE = "zachary_library_data";

    /** Holds the last error message so the JSP can show it. Empty when all is well. */
    private String errorMessage = "";

    /** Required public no-argument constructor for a JavaBean. */
    public BookUpdateBean() { }

    /** Opens a connection to the CSD430 database. */
    private Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    /**
     * Updates every non-key field of the record with the given book_id.
     * @return true if the record exists and was updated, false otherwise
     */
    public boolean updateBook(int id, String title, String author, String genre,
                              int year, double rating) {
        String sql = "UPDATE " + TABLE + " SET title = ?, author = ?, genre = ?, "
                   + "publication_year = ?, my_rating = ? WHERE book_id = ?";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, title);
            ps.setString(2, author);
            ps.setString(3, genre);
            ps.setInt(4, year);
            ps.setDouble(5, rating);
            ps.setInt(6, id);
            if (ps.executeUpdate() > 0) {
                return true;
            }
            // 0 rows can mean "no such record" or "values were not changed", so check which
            return recordExists(con, id);
        } catch (Exception e) {
            errorMessage = "Could not update book: " + e.getMessage();
            return false;
        }
    }

    /** Returns true if a record with the given book_id exists. */
    private boolean recordExists(Connection con, int id) throws Exception {
        try (PreparedStatement ps = con.prepareStatement(
                "SELECT 1 FROM " + TABLE + " WHERE book_id = ?")) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public String getErrorMessage() { return errorMessage; }
}
