<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.capacityconnect.model.Teacher" %>
<%
    Teacher teacher = (Teacher) request.getAttribute("teacher");
    if (teacher == null) {
        response.sendRedirect(request.getContextPath() + "/TeacherServlet?action=reviews");
        return;
    }
    request.setAttribute("tActivePage", "reviews");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Video Reviews &amp; Comments | Capacity Connect</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/teacher.css">
</head>
<body>
<div class="teacher-layout">
    <jsp:include page="/includes/teacher-sidebar.jsp" />

    <main class="teacher-main">
        <header class="teacher-topbar">
            <div>
                <span class="topbar-label">STUDENT FEEDBACK</span>
                <h1 data-i18n="reviews_heading">Student Video Reviews &amp; Comments</h1>
                <p style="font-size:13px;color:#64748B;margin-top:4px;" data-i18n="reviews_subheading">
                    Monitor ratings and reply directly to student feedback on every lecture.
                </p>
            </div>
            <div class="teacher-topbar-actions">
                <button type="button" class="teacher-lang-pill" onclick="window.CC_I18N.openSettingsModal()">
                    <i class="fa-solid fa-globe" style="color:#3157e8;"></i>
                    <span id="activeLangChipLabel">English</span>
                </button>
            </div>
        </header>

        <div id="teacherReviewsFeed"></div>
    </main>
</div>

<jsp:include page="/includes/teacher-settings-modal.jsp" />
<script>
    (function () {
        const ctx = '${pageContext.request.contextPath}';
        const teacherId = <%= teacher.getId() %>;

        function esc(s) {
            return String(s || '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
        }

        function loadReviews() {
            fetch(ctx + '/VideoServlet?action=teacherReviews&teacherId=' + teacherId)
                .then(r => r.json())
                .then(data => {
                    const feed = document.getElementById('teacherReviewsFeed');
                    if (!feed || !data || !data.ok) return;
                    const list = data.reviews || [];
                    if (list.length === 0) {
                        feed.innerHTML = '<div class="review-item-card">No student reviews or comments yet.</div>';
                        return;
                    }
                    feed.innerHTML = list.map(c => {
                        const stars = '★'.repeat(c.rating || 5) + '☆'.repeat(5 - (c.rating || 5));
                        return `
                            <div class="review-item-card">
                                <div style="display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px;">
                                    <div>
                                        <strong style="font-size:15px;color:#111827;">\${esc(c.userName)}</strong>
                                        <span style="color:#F59E0B;margin-left:10px;font-size:15px;">\${stars}</span>
                                        <span style="font-size:11.5px;color:#94A3B8;margin-left:10px;">\${esc((c.createdAt || '').slice(0,16))}</span>
                                    </div>
                                    <span style="background:#EEF2FF;color:#3157e8;padding:4px 12px;border-radius:999px;font-size:11.5px;font-weight:700;">
                                        \${esc(c.videoTitle || 'Lecture')} &bull; \${esc(c.videoLanguage || 'English')}
                                    </span>
                                </div>
                                <p style="font-size:14px;color:#334155;margin:10px 0 12px;line-height:1.5;">\${esc(c.commentText)}</p>

                                \${c.teacherReply ? `
                                    <div style="padding:10px 14px;background:#F0FDF4;border-left:3px solid #10B981;border-radius:8px;margin-bottom:10px;">
                                        <strong style="font-size:11.5px;color:#047857;">Your Reply:</strong>
                                        <p style="font-size:13px;color:#065F46;margin-top:2px;">\${esc(c.teacherReply)}</p>
                                    </div>
                                ` : ''}

                                <form class="reply-form" data-cid="\${c.id}" style="display:flex;gap:10px;flex-wrap:wrap;">
                                    <input type="text" class="studio-input" style="flex:1;min-width:220px;" placeholder="Write your instructor reply to this student..." required>
                                    <button type="submit" class="studio-btn primary" style="padding:9px 16px;">
                                        <i class="fa-solid fa-reply"></i> Reply
                                    </button>
                                </form>
                            </div>
                        `;
                    }).join('');

                    feed.querySelectorAll('.reply-form').forEach(f => {
                        f.addEventListener('submit', (e) => {
                            e.preventDefault();
                            const cid = f.getAttribute('data-cid');
                            const replyText = f.querySelector('input').value.trim();
                            if (!replyText) return;
                            const body = new URLSearchParams({
                                action: 'replyComment',
                                commentId: cid,
                                replyText: replyText
                            });
                            fetch(ctx + '/VideoServlet', {
                                method: 'POST',
                                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                                body: body.toString()
                            })
                            .then(r => r.json())
                            .then(res => {
                                if (res.ok) {
                                    if (window.CC_I18N) window.CC_I18N.showToast('Reply sent to student!');
                                    loadReviews();
                                }
                            });
                        });
                    });
                });
        }

        document.addEventListener('DOMContentLoaded', loadReviews);
    })();
</script>
</body>
</html>
