<%--
    Name Zachary White
    Professor: Darrell Payne
    Date 11.29.2026
    Class: CSD430 Server-Side Development
    addBook.jsp - Module 7: CRUD Create (the entry form).
    1. Gathers the data for one new book. The Book ID is not entered: MySQL assigns it on insert.
    2. The genre box is one field: it suggests the genres already in the table (filled by the
       bean) and also lets the user type a new genre.
    3. Submitting the form sends the data (POST) to bookResults.jsp, which adds the record
       and displays every record in a table.
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.time.Year, csd430.BookListBean" %>

<jsp:useBean id="listBean" class="csd430.BookListBean" scope="request" />
<%
    // Genres already in the table (the bean talks to MySQL)
    List<String> genres = listBean.getGenres();

    // Latest allowed publication year for the year field
    int maxYear = Year.now().getValue();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>CRUD Create - Add a Book</title>
    <style>
        body { font-family: Georgia, serif; background-color: #0f1226; color: #e8e6f0; margin: 0; padding: 24px; }
        .page { max-width: 960px; margin: 0 auto; padding: 24px 32px; }
        .entry { display: grid; gap: 26px; max-width: 560px; margin: 24px 0; }
        .entry label { display: block; margin-bottom: 8px; font-weight: bold; color: #ffd479; }
        .entry input[type="text"], .entry input[type="number"], .entry select {
            width: 100%; box-sizing: border-box; padding: 12px;
            background: #0f1226; color: #e8e6f0; border: 1px solid #3a4180; border-radius: 6px; font-size: 1em; }
        .entry .hint { font-size: 0.85em; color: #9a98b5; margin-top: 8px; line-height: 1.4; }
        .entry .buttons { display: flex; gap: 12px; margin-top: 8px; }
    </style>
    <link rel="stylesheet" type="text/css" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
<div class="page">
    <h1>My Favorite Books: Add a Book</h1>

    <p class="description">
        Use this form to add a new book to the <strong>zachary_library_data</strong> table in the
        CSD430 database. The table holds my favorite books: Carl Sagan, astronomy, and the
        Dungeon Crawler Carl series. After you submit, every record in the table is displayed,
        including the new one.
    </p>

    <h2>New Book Record</h2>
    <p class="description">
        Every field is required. The Book ID (the primary key) is assigned automatically
        when the record is saved.
    </p>

    <% if (!listBean.getErrorMessage().isEmpty()) { %>
        <p class="error"><%= csd430.BookBean.escape(listBean.getErrorMessage()) %></p>
    <% } %>

    <form method="post" action="bookResults.jsp" class="entry">
        <div>
            <label for="title">Title</label>
            <input type="text" id="title" name="title" maxlength="120" required>
            <div class="hint">The name of the book (up to 120 characters).</div>
        </div>
        <div>
            <label for="author">Author</label>
            <input type="text" id="author" name="author" maxlength="80" required>
            <div class="hint">Who wrote it (up to 80 characters).</div>
        </div>
        <div>
            <label for="genre">Genre</label>
            <input type="text" id="genre" name="genre" list="genreList" maxlength="40" autocomplete="off" required>
            <datalist id="genreList">
                <% for (String g : genres) { %>
                    <option value="<%= csd430.BookBean.escape(g) %>"></option>
                <% } %>
            </datalist>
            <div class="hint">Start typing to pick an existing genre, or type a new one (up to 40 characters).
                A genre that already exists is reused, not changed.</div>
        </div>
        <div>
            <label for="year">Year Published</label>
            <input type="number" id="year" name="year" min="1000" max="<%= maxYear %>" required>
            <div class="hint">Four-digit year the book was first published.</div>
        </div>
        <div>
            <label for="rating">My Rating</label>
            <input type="number" id="rating" name="rating" min="0" max="5" step="0.5" required>
            <div class="hint">Your rating from 0 to 5, in half-point steps.</div>
        </div>
        <div class="buttons">
            <button type="submit">Add Book</button>
            <a class="button" href="index.jsp">Cancel</a>
        </div>
    </form>

    <p class="footer">CSD 430 - Modules 5, 6 and 7 - Zachary White</p>
</div>
</body>
</html>
