<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("pengguna") != null) {
        kantinku.model.Pengguna sudah = (kantinku.model.Pengguna) session.getAttribute("pengguna");
        response.sendRedirect(sudah.isAdmin() ? "menu.jsp" : "kasir.jsp");
        return;
    }
    String error = (String) session.getAttribute("error");
    session.removeAttribute("error");
%>
<!DOCTYPE html>
<html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Masuk - KantinKu</title>
        <meta name="theme-color" content="#f4f3f1">
        <link rel="icon" href="tanda.svg">
        <link rel="stylesheet" href="style.css">
    </head>
    <body>
        <main class="login-latar">
            <div class="kartu login">
                <img class="tanda" src="tanda.svg" alt="" width="36" height="36">
                <h1>Masuk ke KantinKu</h1>
                <% if (error != null) { %><p class="error" role="alert"><%= error.replace("&", "&amp;").replace("<", "&lt;") %></p><% } %>
                <form method="post" action="LoginServlet">
                    <div class="field">
                        <label for="username">Username</label>
                        <input type="text" id="username" name="username" autocomplete="username" autocapitalize="none" spellcheck="false" required autofocus>
                    </div>
                    <div class="field">
                        <label for="password">Password</label>
                        <input type="password" id="password" name="password" autocomplete="current-password" required>
                    </div>
                    <button type="submit" class="tombol-utama besar penuh">Masuk</button>
                </form>
            </div>
        </main>
    </body>
</html>
