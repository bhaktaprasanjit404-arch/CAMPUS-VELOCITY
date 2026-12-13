<%@ page contentType="text/html;charset=UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="com.capacityconnect.model.Teacher" %>

<%
    Teacher teacher =
        (Teacher) request.getAttribute("teacher");

    if (teacher == null) {
        response.sendRedirect(request.getContextPath() + "/TeacherServlet?action=notifications");
        return;
    }

    List<String[]> assignments =
        (List<String[]>) request.getAttribute("assignments");
%>

<!DOCTYPE html>
<html>

<head>

    <meta charset="UTF-8">

    <title>Notifications | Capacity Connect</title>

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/teacher.css">

</head>

<body>

<div class="teacher-layout">

<% request.setAttribute("tActivePage", "notifications"); %>
<jsp:include page="/includes/teacher-sidebar.jsp" />


<main class="teacher-main">

<header class="teacher-topbar">

    <div>

        <span class="topbar-label">
            TEACHER PORTAL
        </span>

        <h1>Notifications</h1>

    </div>

    <div class="mini-avatar">
        <%= (teacher != null && teacher.getName() != null && !teacher.getName().isEmpty()) ? teacher.getName().substring(0,1).toUpperCase() : "T" %>
    </div>

</header>


<section class="page-intro">

    <span>UPDATES & ACTIVITY</span>

    <h2>Recent Activity</h2>

    <p>
        Stay updated with your latest learning activities.
    </p>

</section>


<div class="notification-list">

<%
    if (assignments != null &&
        !assignments.isEmpty()) {

        for (String[] a : assignments) {
%>

<div class="notification-card">

    <div class="notification-icon">

        <i class="fa-solid fa-file-circle-plus"></i>

    </div>

    <div class="notification-content">

        <span>ASSIGNMENT</span>

        <h3>
            <%= a[0] %>
        </h3>

        <p>
            Course: <strong><%= a[1] %></strong>
        </p>

        <small>
            Due: <%= a[2] %>
        </small>

    </div>

</div>

<%
        }

    } else {
%>

<div class="empty-state">

    <i class="fa-solid fa-bell-slash"></i>

    <h3>No new notifications</h3>

    <p>
        You are all caught up.
    </p>

</div>

<%
    }
%>

</div>

</main>

</div>

<jsp:include page="/includes/teacher-settings-modal.jsp" />
</body>
</html>