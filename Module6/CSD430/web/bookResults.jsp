
<%--
    Name Zachary White
    Professor: Darrell Payne
    Date 11.29.2026
    Class: CSD430 Server-Side Development
    bookResults.jsp - Module 7: CRUD Create (adds the record, then displays all records).
    1. When addBook.jsp posts the form, this page checks the data and asks the bean to add it.
    2. It then redirects back to itself (Post/Redirect/Get) so refreshing the page
       cannot add the same book twice.
    3. The page then displays every record in a table with the field titles in the thead.
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.time.Year, csd430.BookBean, csd430.BookListBean" %>

<jsp:useBean id="listBean" class="csd430.BookListBean" scope="request" />
<%
    request.setCharacterEncoding("UTF-8");

    // ---- Step 1: if the form was posted, validate it and add the record ----
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String title = request.getParameter("title");
        String author = request.getParameter("author");
        String genre = request.getParameter("genre");
        String status = "invalid";

        try {
            title = (title == null) ? "" : title.trim();
            author = (author == null) ? "" : author.trim();
            int year = Integer.parseInt(request.getParameter("year").trim());
            double rating = Double.parseDouble(request.getParameter("rating").trim());
            rating = Math.round(rating * 10) / 10.0;

            // One genre field: if the typed genre matches an existing one (ignoring case),
            // reuse the existing genre exactly as stored; otherwise it is a new genre.
            List<String> validGenres = listBean.getGenres();
            genre = (genre == null) ? "" : genre.trim().replaceAll("\\s+", " ");
            for (String existing : validGenres) {
                if (existing.equalsIgnoreCase(genre)) {
                    genre = existing;
                    break;
                }
            }
            boolean genreOk = !genre.isEmpty() && genre.length() <= 40;

            boolean valid = !title.isEmpty() && title.length() <= 120
                         && !author.isEmpty() && author.length() <= 80
                         && genreOk
                         && year >= 1000 && year <= Year.now().getValue()
                         && rating >= 0 && rating <= 5;

            if (valid) {
                status = listBean.addBook(title, author, genre, year, rating) ? "added" : "error";
            }
        } catch (Exception e) {
            status = "invalid";   // missing or non-numeric year/rating
        }

        // Redirect so a page refresh does not submit the form again
        response.sendRedirect("bookResults.jsp?status=" + status);
        return;
    }

    // ---- Step 2: display. Read the outcome of the last add and every record ----
    String status = request.getParameter("status");
    if (status == null) status = "";

    List<BookBean> books = listBean.getAllBooks();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>CRUD Create - All Books</title>
    <style>
        body { font-family: Georgia, serif; background-color: #0f1226; color: #e8e6f0; margin: 0; padding: 24px; }
        .page { max-width: 960px; margin: 0 auto; padding: 24px 32px; }
        .success { color: #8fe3a1; font-weight: bold; }
        .error { color: #ff8a8a; font-weight: bold; }
    </style>
    <link rel="stylesheet" type="text/css" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
<div class="page">
    <h1>My Favorite Books: All Records</h1>

    <p class="description">
        This page shows every record in the <strong>zachary_library_data</strong> table of the
        CSD430 database, read through a JavaBean. New books added with the form appear at the
        bottom with the next available Book ID.
    </p>

    <% if (status.equals("added")) { %>
        <p class="success">Your book was added to the table.</p>
    <% } else if (status.equals("invalid")) { %>
        <p class="error">The book was not added because some of the data was missing or not valid. Please try again.</p>
    <% } else if (status.equals("error")) { %>
        <p class="error">The book could not be saved because of a database problem. Please try again.</p>
    <% } %>

    <% if (!listBean.getErrorMessage().isEmpty()) { %>
        <p class="error"><%= BookBean.escape(listBean.getErrorMessage()) %></p>
    <% } %>

    <h2>Book Records</h2>
    <p class="description">
        Each row is one book. The columns are the Book ID (primary key), title, author, genre,
        year first published, and my personal rating out of 5.
    </p>
    <table>
        <thead>
            <tr>
                <th>Book ID</th>
                <th>Title</th>
                <th>Author</th>
                <th>Genre</th>
                <th>Year Published</th>
                <th>My Rating</th>
            </tr>
        </thead>
        <tbody>
            <% for (BookBean b : books) { %>
                <tr>
                    <td><%= b.getBookId() %></td>
                    <td><%= BookBean.escape(b.getTitle()) %></td>
                    <td><%= BookBean.escape(b.getAuthor()) %></td>
                    <td><%= BookBean.escape(b.getGenre()) %></td>
                    <td><%= b.getPublicationYear() %></td>
                    <td><%= b.getMyRating() %> / 5</td>
                </tr>
            <% } %>
            <% if (books.isEmpty()) { %>
                <tr><td colspan="6" class="note">No books found.</td></tr>
            <% } %>
        </tbody>
    </table>
    <p class="note"><%= books.size() %> record(s) shown.</p>

    <p>
        <a class="button" href="addBook.jsp">Add Another Book</a>
        <a class="button" href="index.jsp">&larr; Back to Home</a>
    </p>
    <p class="footer">CSD 430 - Modules 5, 6 and 7 - Zachary White</p>
</div>
</body>
</html>
