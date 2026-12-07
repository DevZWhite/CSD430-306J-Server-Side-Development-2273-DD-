/**
 * BookListBean - JavaBean for adding books to, and listing books from, the
 * zachary_library_data table in the CSD430 database (Module 7: CRUD Create).
 *
 * This bean is separate from BookBean on purpose: BookBean.java is submitted
 * unchanged because it holds the original create, populate, and drop methods.
 * Each row read from the table is returned as a BookBean record holder.
 *
 * Methods: getGenres(), addBook(...), getAllBooks(), getErrorMessage().
 * The bean connects as the MySQL user student1 / pass (permissions are granted
 * in MySQL by zacharycreateTable.sql, not through this bean).
 *
 * @author Zachary White
 * @Professor Darrell Payne
 * Date 11.29.2026
 * Class: CSD430
 */
package csd430;

import java.io.Serializable;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;

public class BookListBean implements Serializable {

    private static final long serialVersionUID = 1L;

    // ---- Connection settings (same database, user, and table as BookBean) ----
    private static final String URL =
        "jdbc:mysql://localhost:3306/CSD430?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String USER = "student1";
    private static final String PASSWORD = "pass";
    private static final String TABLE = "zachary_library_data";

    /** Holds the last error message so the JSP can show it. Empty when all is well. */
    private String errorMessage = "";

    /** Required public no-argument constructor for a JavaBean. */
    public BookListBean() { }

    /** Opens a connection to the CSD430 database. */
    private Connection getConnection() throws Exception {
        Class.forName("com.mysql.cj.jdbc.Driver");
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    /** Returns each distinct genre already in the table, used to fill the form's genre dropdown. */
    public List<String> getGenres() {
        List<String> genres = new ArrayList<String>();
        String sql = "SELECT DISTINCT genre FROM " + TABLE + " ORDER BY genre";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                genres.add(rs.getString("genre"));
            }
        } catch (Exception e) {
            errorMessage = "Could not read genres: " + e.getMessage();
        }
        return genres;
    }

    /**
     * Adds one new book. The book_id is NOT supplied: MySQL assigns the next key
     * automatically (AUTO_INCREMENT) when the row is inserted.
     * @return true if the record was inserted, false otherwise
     */
    public boolean addBook(String title, String author, String genre, int year, double rating) {
        String sql = "INSERT INTO " + TABLE
                   + " (title, author, genre, publication_year, my_rating) VALUES (?, ?, ?, ?, ?)";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, title);
            ps.setString(2, author);
            ps.setString(3, genre);
            ps.setInt(4, year);
            ps.setDouble(5, rating);
            return ps.executeUpdate() == 1;
        } catch (Exception e) {
            errorMessage = "Could not add book: " + e.getMessage();
            return false;
        }
    }

    /** Returns every record in the table, in key order, as BookBean objects. */
    public List<BookBean> getAllBooks() {
        List<BookBean> books = new ArrayList<BookBean>();
        String sql = "SELECT book_id, title, author, genre, publication_year, my_rating "
                   + "FROM " + TABLE + " ORDER BY book_id";
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                BookBean b = new BookBean();
                b.setBookId(rs.getInt("book_id"));
                b.setTitle(rs.getString("title"));
                b.setAuthor(rs.getString("author"));
                b.setGenre(rs.getString("genre"));
                b.setPublicationYear(rs.getInt("publication_year"));
                b.setMyRating(rs.getDouble("my_rating"));
                books.add(b);
            }
        } catch (Exception e) {
            errorMessage = "Could not read books: " + e.getMessage();
        }
        return books;
    }

    public String getErrorMessage() { return errorMessage; }
}
