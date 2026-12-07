<%--
    Name Zachary White
    Professor: Darrell Payne
    Date 12.06.2026
    Class: CSD430 Server-Side Development
    updateResult.jsp - Module 8: CRUD Update (saves the changes and shows the updated record).
    1. When updateBook.jsp posts the form, this page checks the data and asks the bean to update.
    2. It then redirects back to itself (Post/Redirect/Get) so refreshing the page does not
       re-submit the form.
    3. The page then displays the updated record in a table with the field titles in the thead.
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.time.Year, csd430.BookBean, csd430.BookListBean, csd430.BookUpdateBean" %>

<jsp:useBean id="bookBean" class="csd430.BookBean" scope="request" />
<jsp:useBean id="listBean" class="csd430.BookListBean" scope="request" />
<jsp:useBean id="updateBean" class="csd430.BookUpdateBean" scope="request" />
<%
    request.setCharacterEncoding("UTF-8");

    // ---- Step 1: if the form was posted, validate it and update the record ----
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String status = "invalid";
        String idText = request.getParameter("bookId");
        String title = request.getParameter("title");
        String author = request.getParameter("author");
        String genre = request.getParameter("genre");

        try {
            int id = Integer.parseInt(idText.trim());
            title = (title == null) ? "" : title.trim();
            author = (author == null) ? "" : author.trim();
            int year = Integer.parseInt(request.getParameter("year").trim());
            double rating = Double.parseDouble(request.getParameter("rating").trim());
            rating = Math.round(rating * 10) / 10.0;

            // One genre field: if the typed genre matches an existing one (ignoring case),
            // reuse the existing genre exactly as stored; otherwise it is a new genre.
            genre = (genre == null) ? "" : genre.trim().replaceAll("\\s+", " ");
            for (String existing : listBean.getGenres()) {
                if (existing.equalsIgnoreCase(genre)) {
                    genre = existing;
                    break;
                }
            }

            boolean valid = !title.isEmpty() && title.length() <= 120
                         && !author.isEmpty() && author.length() <= 80
                         && !genre.isEmpty() && genre.length() <= 40
                         && year >= 1000 && year <= Year.now().getValue()
                         && rating >= 0 && rating <= 5;

            if (valid) {
                status = updateBean.updateBook(id, title, author, genre, year, rating)
                         ? "updated" : "error";
            }
            // Redirect so a page refresh does not submit the form again
            response.sendRedirect("updateResult.jsp?status=" + status + "&bookId=" + id);
        } catch (Exception e) {
            // Missing or non-numeric key, year, or rating
            response.sendRedirect("updateResult.jsp?status=invalid");
        }
        return;
    }

    // ---- Step 2: display. Read the outcome of the last update and load that record ----
    String status = request.getParameter("status");
    if (status == null) status = "";

    boolean found = false;
    if (status.equals("updated")) {
        try {
            found = bookBean.loadBook(Integer.parseInt(request.getParameter("bookId")));
        } catch (NumberFormatException e) {
            found = false;
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>CRUD Update - Updated Record</title>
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
    <h1>My Favorite Books: Updated Record</h1>

    <p class="description">
        This page confirms a change to the <strong>zachary_library_data</strong> table of the
        CSD430 database. The record below is read back from the database through a JavaBean, so
        it shows what is actually stored.
    </p>

    <% if (status.equals("updated") && found) { %>
        <p class="success">The record was updated.</p>

        <h2>Updated Book Record</h2>
        <p class="description">
            Each column is one field of the record: the Book ID (primary key, unchanged), title,
            author, genre, year first published, and my personal rating out of 5.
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
                <tr>
                    <td><%= bookBean.getBookId() %></td>
                    <td><%= BookBean.escape(bookBean.getTitle()) %></td>
                    <td><%= BookBean.escape(bookBean.getAuthor()) %></td>
                    <td><%= BookBean.escape(bookBean.getGenre()) %></td>
                    <td><%= bookBean.getPublicationYear() %></td>
                    <td><%= bookBean.getMyRating() %> / 5</td>
                </tr>
            </tbody>
        </table>
    <% } else if (status.equals("invalid")) { %>
        <p class="error">The record was not updated because some of the data was missing or not valid. Please try again.</p>
    <% } else if (status.equals("error")) { %>
        <p class="error">The record could not be updated because of a database problem or because it no longer exists. Please try again.</p>
    <% } else { %>
        <p class="note">No update to show. Choose a record on the update page first.</p>
    <% } %>

    <% if (!bookBean.getErrorMessage().isEmpty()) { %>
        <p class="error"><%= BookBean.escape(bookBean.getErrorMessage()) %></p>
    <% } %>

    <p>
        <a class="button" href="updateBook.jsp">Update Another Book</a>
        <a class="button" href="index.jsp">&larr; Back to Home</a>
    </p>
    <p class="footer">CSD 430 - Modules 5 to 8 - Zachary White</p>
</div>
</body>
</html>
