<%@ page contentType="text/html;charset=UTF-8" %>

<%@ page import="java.util.List" %>
<%@ page import="com.capacityconnect.model.Teacher" %>

<%
    Teacher teacher =
        (Teacher) request.getAttribute("teacher");

    if (teacher == null) {
        response.sendRedirect(request.getContextPath() + "/TeacherServlet?action=students");
        return;
    }

    List<String[]> students =
        (List<String[]>) request.getAttribute("students");
%>

<!DOCTYPE html>
<html>

<head>

    <meta charset="UTF-8">

    <title>Students | Capacity Connect</title>

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/teacher.css">

</head>

<body>

<div class="teacher-layout">

<% request.setAttribute("tActivePage", "students"); %>
<jsp:include page="/includes/teacher-sidebar.jsp" />


<main class="teacher-main">

    <header class="teacher-topbar">

        <div>
            <span class="topbar-label">TEACHER PORTAL</span>
            <h1>My Students</h1>
        </div>

        <div class="mini-avatar">
            <%= (teacher != null && teacher.getName() != null && !teacher.getName().isEmpty()) ? teacher.getName().substring(0,1).toUpperCase() : "T" %>
        </div>

    </header>


    <section class="page-intro">

        <span>LEARNER COMMUNITY</span>

        <h2>Students</h2>

        <p>
            Monitor learners enrolled in your courses.
        </p>

    </section>


    <div class="table-card">

        <div class="table-header">

            <div>
                <h3>Enrolled Students</h3>
                <p>Students connected to your courses</p>
            </div>

            <div class="table-icon">
                <i class="fa-solid fa-users"></i>
            </div>

        </div>


        <div class="table-responsive">

            <table class="teacher-table">

                <thead>

                <tr>

                    <th>Student</th>
                    <th>Email</th>
                    <th>Course</th>
                    <th>Progress</th>
                    <th>Status</th>

                </tr>

                </thead>

                <tbody>

                <%
                    if (students != null && !students.isEmpty()) {

                        for (String[] s : students) {
                %>

                <tr>

                    <td>

                        <div class="student-name">

                            <div class="student-avatar">
                                <%= s[1].substring(0,1).toUpperCase() %>
                            </div>

                            <strong><%= s[1] %></strong>

                        </div>

                    </td>

                    <td><%= s[2] %></td>

                    <td><%= s[3] %></td>

                    <td>

                        <div class="progress-wrapper">

                            <div class="progress-bar-small">

                                <span style="width: <%= s[4] + "%" %>;"></span>

                            </div>

                            <small><%= s[4] %>&#37;</small>

                        </div>

                    </td>

                    <td>

                        <span class="status-badge">
                            <%= s[5] %>
                        </span>

                    </td>

                </tr>

                <%
                        }

                    } else {
                %>

                <tr>

                    <td colspan="5"
                        class="empty-table">

                        No students found.

                    </td>

                </tr>

                <%
                    }
                %>

                </tbody>

            </table>

        </div>

    </div>

</main>

</div>

<jsp:include page="/includes/teacher-settings-modal.jsp" />
</body>
</html>