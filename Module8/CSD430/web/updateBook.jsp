<%--
    Name Zachary White
    Professor: Darrell Payne
    Date 12.04.2026
    Class: CSD430 Server-Side Development
    updateBook.jsp - Module 8: CRUD Update (pick a record and edit it).
    1. The dropdown lists every book_id (the key) found in zachary_library_data.
    2. Choosing a key reloads this same page with the record's values in input fields.
    3. The key is shown read-only so it cannot be changed. All other fields can be edited.
    4. Submitting the form sends the data (POST) to updateResult.jsp, which saves the changes
       and displays the updated record.
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.time.Year, csd430.BookBean, csd430.BookListBean" %>

<jsp:useBean id="bookBean" class="csd430.BookBean" scope="request" />
<jsp:useBean id="listBean" class="csd430.BookListBean" scope="request" />
<%
    // Every key value for the dropdown menu (the bean talks to MySQL)
    List<Integer> bookIds = bookBean.getAllIds();

    // Genres already in the table, offered as suggestions in the genre field
    List<String> genres = listBean.getGenres();

    // Latest allowed publication year for the year field
    int maxYear = Year.now().getValue();

    // Read the key the user picked (null the first time the page loads)
    String selectedParam = request.getParameter("bookId");
    boolean picked = (selectedParam != null && !selectedParam.isEmpty());
    boolean found = false;

    // Ask the bean to load the chosen record into its properties
    if (picked) {
        try {
            found = bookBean.loadBook(Integer.parseInt(selectedParam));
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
    <title>CRUD Update - Edit a Book</title>
    <style>
        body { font-family: Georgia, serif; background-color: #0f1226; color: #e8e6f0; margin: 0; padding: 24px; }
        .page { max-width: 960px; margin: 0 auto; padding: 24px 32px; }
        .entry { display: grid; gap: 26px; max-width: 560px; margin: 24px 0; }
        .entry label { display: block; margin-bottom: 8px; font-weight: bold; color: #ffd479; }
        .entry input[type="text"], .entry input[type="number"], .entry select {
            width: 100%; box-sizing: border-box; padding: 12px;
            background: #0f1226; color: #e8e6f0; border: 1px solid #3a4180; border-radius: 6px; font-size: 1em; }
        .entry input[readonly] { background: #23274d; color: #9a98b5; cursor: not-allowed; }
        .entry .hint { font-size: 0.85em; color: #9a98b5; margin-top: 8px; line-height: 1.4; }
        .entry .buttons { display: flex; gap: 12px; margin-top: 8px; }
        .picker { display: flex; gap: 12px; flex-wrap: wrap; align-items: center; margin: 16px 0 24px; }
        .error { color: #ff8a8a; font-weight: bold; }
    </style>
    <link rel="stylesheet" type="text/css" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
<div class="page">
    <h1>My Favorite Books: Update a Book</h1>

    <p class="description">
        Use this page to change a record in the <strong>zachary_library_data</strong> table in the
        CSD430 database. The table holds my favorite books: Carl Sagan, astronomy, and the
        Dungeon Crawler Carl series. First choose the Book ID of the record to update, then edit
        its values and save. The updated record is displayed after you submit.
    </p>

    <h2>Step 1: Choose a Record</h2>
    <form method="get" action="updateBook.jsp" class="picker">
        <label for="bookId">Book ID:</label>
        <select name="bookId" id="bookId" required>
            <option value="">-- Select an ID --</option>
            <% for (Integer id : bookIds) { %>
                <option value="<%= id %>" <%= String.valueOf(id).equals(selectedParam) ? "selected" : "" %>><%= id %></option>
            <% } %>
        </select>
        <button type="submit">Load Record</button>
    </form>

    <% if (!bookBean.getErrorMessage().isEmpty()) { %>
        <p class="error"><%= BookBean.escape(bookBean.getErrorMessage()) %></p>
    <% } %>
    <% if (!listBean.getErrorMessage().isEmpty()) { %>
        <p class="error"><%= BookBean.escape(listBean.getErrorMessage()) %></p>
    <% } %>

    <% if (picked && found) { %>
        <h2>Step 2: Edit the Record</h2>
        <p class="description">
            The Book ID is the primary key and is shown for reference only; it cannot be changed.
            Every other field can be edited, and every field is required.
        </p>

        <form method="post" action="updateResult.jsp" class="entry">
            <div>
                <label for="key">Book ID (not editable)</label>
                <input type="text" id="key" name="bookId" value="<%= bookBean.getBookId() %>" readonly>
                <div class="hint">The primary key that identifies this record.</div>
            </div>
            <div>
                <label for="title">Title</label>
                <input type="text" id="title" name="title" maxlength="120"
                       value="<%= BookBean.escape(bookBean.getTitle()) %>" required>
                <div class="hint">The name of the book (up to 120 characters).</div>
            </div>
            <div>
                <label for="author">Author</label>
                <input type="text" id="author" name="author" maxlength="80"
                       value="<%= BookBean.escape(bookBean.getAuthor()) %>" required>
                <div class="hint">Who wrote it (up to 80 characters).</div>
            </div>
            <div>
                <label for="genre">Genre</label>
                <input type="text" id="genre" name="genre" list="genreList" maxlength="40" autocomplete="off"
                       value="<%= BookBean.escape(bookBean.getGenre()) %>" required>
                <datalist id="genreList">
                    <% for (String g : genres) { %>
                        <option value="<%= BookBean.escape(g) %>"></option>
                    <% } %>
                </datalist>
                <div class="hint">Clear the box to see every existing genre, or type a new one (up to 40 characters).
                    A genre that already exists is reused, not changed.</div>
            </div>
            <div>
                <label for="year">Year Published</label>
                <input type="number" id="year" name="year" min="1000" max="<%= maxYear %>"
                       value="<%= bookBean.getPublicationYear() %>" required>
                <div class="hint">Four-digit year the book was first published.</div>
            </div>
            <div>
                <label for="rating">My Rating</label>
                <input type="number" id="rating" name="rating" min="0" max="5" step="0.5"
                       value="<%= bookBean.getMyRating() %>" required>
                <div class="hint">Your rating from 0 to 5, in half-point steps.</div>
            </div>
            <div class="buttons">
                <button type="submit">Update Book</button>
                <a class="button" href="updateBook.jsp">Cancel</a>
            </div>
        </form>
    <% } else if (picked) { %>
        <p class="note">No book was found for that ID.</p>
    <% } %>

    <p><a class="button" href="index.jsp">&larr; Back to Home</a></p>
    <p class="footer">CSD 430 - Modules 5 to 8 - Zachary White</p>
</div>
</body>
</html>
