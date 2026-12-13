<%@ page contentType="text/html;charset=UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="com.capacityconnect.model.Teacher" %>

<%
    Teacher teacher =
        (Teacher) request.getAttribute("teacher");

    List<String[]> courses =
        (List<String[]>) request.getAttribute("courses");
%>

<!DOCTYPE html>
<html>

<head>

    <meta charset="UTF-8">

    <title>Class Details | Capacity Connect</title>

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/teacher.css">

</head>

<body>

<div class="teacher-layout">

<% request.setAttribute("tActivePage", "courses"); %>
<jsp:include page="/includes/teacher-sidebar.jsp" />


<main class="teacher-main">

<header class="teacher-topbar">

    <div>

        <span class="topbar-label">
            CLASSROOM
        </span>

        <h1>Class Details</h1>

    </div>

</header>


<section class="page-intro">

    <span>YOUR LEARNING PROGRAMS</span>

    <h2>Class Overview</h2>

    <p>
        Select a course to manage and view classroom information.
    </p>

</section>


<div class="class-detail-grid">

<%
    if (courses != null && !courses.isEmpty()) {

        for (String[] c : courses) {
%>

<div class="class-detail-card">

    <div class="class-icon">

        <i class="fa-solid fa-chalkboard"></i>

    </div>

    <span class="course-status">
        <%= c[5] %>
    </span>

    <h3>
        <%= c[1] %>
    </h3>

    <p>
        <%= c[2] %>
    </p>

    <div class="class-meta">

        <span>
            <i class="fa-solid fa-signal"></i>
            <%= c[3] %>
        </span>

        <span>
            <i class="fa-regular fa-clock"></i>
            <%= c[4] %>
        </span>

    </div>

    <a href="${pageContext.request.contextPath}/TeacherServlet?action=students"
       class="teacher-view-btn">

        View Learners
        <i class="fa-solid fa-arrow-right"></i>

    </a>

</div>

<%
        }

    } else {
%>

<div class="empty-state">

    <i class="fa-solid fa-chalkboard"></i>

    <h3>No classes available</h3>

    <p>
        Courses assigned to you will appear here.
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