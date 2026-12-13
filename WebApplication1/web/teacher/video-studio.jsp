<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.*, com.capacityconnect.model.Teacher" %>
<%
    Teacher teacher = (Teacher) request.getAttribute("teacher");
    if (teacher == null) {
        response.sendRedirect(request.getContextPath() + "/TeacherServlet?action=studio");
        return;
    }
    @SuppressWarnings("unchecked")
    List<String[]> courses = (List<String[]>) request.getAttribute("courses");
    String tName = (teacher.getName() != null && !teacher.getName().isEmpty()) ? teacher.getName() : ("Teacher #" + teacher.getId());
    request.setAttribute("tActivePage", "studio");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Teacher Video Studio | Capacity Connect</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/teacher.css">
</head>
<body>
<div class="teacher-layout">
    <jsp:include page="/includes/teacher-sidebar.jsp" />

    <main class="teacher-main">
        <header class="teacher-topbar">
            <div>
                <span class="topbar-label">CREATOR STUDIO</span>
                <h1 data-i18n="studio_heading">Teacher Video Recording Studio</h1>
                <p style="font-size:13px;color:#64748B;margin-top:4px;" data-i18n="studio_subheading">
                    Record real webcam or screen lectures and publish automatically to the Student Dashboard.
                </p>
            </div>
            <div class="teacher-topbar-actions">
                <button type="button" class="teacher-lang-pill" onclick="window.CC_I18N.openSettingsModal()">
                    <i class="fa-solid fa-globe" style="color:#3157e8;"></i>
                    <span id="activeLangChipLabel">English</span>
                </button>
            </div>
        </header>

        <div class="studio-grid">
            <!-- Left: Live Recorder & Preview Monitor -->
            <div class="studio-card">
                <div class="studio-mode-tabs">
                    <button type="button" class="studio-mode-btn active" data-mode="camera"><i class="fa-solid fa-camera"></i> Camera + Mic</button>
                    <button type="button" class="studio-mode-btn" data-mode="screen"><i class="fa-solid fa-desktop"></i> Screen + Mic</button>
                    <button type="button" class="studio-mode-btn" data-mode="upload"><i class="fa-solid fa-cloud-arrow-up"></i> Upload MP4/WebM</button>
                </div>

                <div class="studio-monitor">
                    <video id="studioPreviewVideo" autoplay muted playsinline></video>
                    <div class="studio-rec-badge" id="studioRecBadge">
                        <i class="fa-solid fa-circle fa-beat"></i>
                        <span>REC</span>
                        <span id="studioTimerText">00:00</span>
                    </div>
                </div>

                <div id="studioRecorderControls" style="display:flex;gap:10px;flex-wrap:wrap;align-items:center;">
                    <button type="button" class="studio-btn primary" id="btnPrepareStream">
                        <i class="fa-solid fa-video"></i> Connect Camera / Screen
                    </button>
                    <button type="button" class="studio-btn danger" id="btnStartRec" disabled>
                        <i class="fa-solid fa-record-vinyl"></i>
                        <span data-i18n="studio_start_rec">Start Recording</span>
                    </button>
                    <button type="button" class="studio-btn ghost" id="btnStopRec" disabled>
                        <i class="fa-solid fa-stop"></i>
                        <span data-i18n="studio_stop_rec">Stop Recording</span>
                    </button>
                    <span id="studioStatusText" style="font-size:12.5px;color:#64748B;font-weight:600;">Ready to record</span>
                </div>

                <div id="studioFileUploadBox" style="display:none;margin-top:12px;padding:16px;border:2px dashed #CBD5E1;border-radius:14px;text-align:center;">
                    <input type="file" id="studioFileInput" accept="video/mp4,video/webm,video/*">
                    <p style="font-size:12px;color:#64748B;margin-top:6px;">Select an .mp4 or .webm lecture video from your computer</p>
                </div>
            </div>

            <!-- Right: Publish Metadata Form -->
            <div class="studio-card">
                <h3 style="font-size:17px;font-weight:800;color:#111827;margin-bottom:14px;">
                    <i class="fa-solid fa-paper-plane" style="color:#3157e8;margin-right:6px;"></i>
                    Publish Lecture Details
                </h3>

                <form id="publishLectureForm" style="display:flex;flex-direction:column;gap:13px;">
                    <div>
                        <label class="studio-label">Lecture Title *</label>
                        <input type="text" id="pubTitle" class="studio-input" placeholder="e.g. Java Multithreading Deep Dive" required>
                    </div>

                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;">
                        <div>
                            <label class="studio-label">Subject / Topic *</label>
                            <select id="pubTopic" class="studio-input">
                                <option value="Java">Java</option>
                                <option value="Python">Python</option>
                                <option value="Data Structures">Data Structures</option>
                                <option value="AI & ML">AI &amp; ML</option>
                                <option value="Agriculture">Agriculture</option>
                                <option value="Web Development">Web Development</option>
                                <option value="Database & SQL">Database &amp; SQL</option>
                                <option value="Cloud & DevOps">Cloud &amp; DevOps</option>
                                <option value="Cybersecurity">Cybersecurity</option>
                            </select>
                        </div>
                        <div>
                            <label class="studio-label">Video Language *</label>
                            <select id="pubLang" class="studio-input">
                                <option value="English">English</option>
                                <option value="Bengali">বাংলা (Bengali)</option>
                                <option value="Hindi">हिन्दी (Hindi)</option>
                                <option value="Tamil">தமிழ் (Tamil)</option>
                                <option value="Spanish">Español (Spanish)</option>
                            </select>
                        </div>
                    </div>

                    <div>
                        <label class="studio-label">Link to Course (Optional)</label>
                        <select id="pubCourseId" class="studio-input">
                            <option value="">Standalone Topic Video (All Students)</option>
                            <% if (courses != null) {
                                for (String[] c : courses) { %>
                                <option value="<%= c[0] %>"><%= c[1] %></option>
                            <% } } %>
                        </select>
                    </div>

                    <div>
                        <label class="studio-label">Lecture Description</label>
                        <textarea id="pubDesc" class="studio-input" rows="3" placeholder="Explain what students will learn in this recorded lecture..."></textarea>
                    </div>

                    <div id="pubProgressWrap" style="display:none;">
                        <div style="height:8px;background:#E2E8F0;border-radius:999px;overflow:hidden;">
                            <div id="pubProgressBar" style="height:100%;width:0%;background:#10B981;transition:width 0.2s;"></div>
                        </div>
                    </div>

                    <button type="submit" class="studio-btn success" id="btnPublishVideo" style="justify-content:center;">
                        <i class="fa-solid fa-cloud-arrow-up"></i>
                        <span data-i18n="studio_publish">Publish to Student Dashboard</span>
                    </button>
                </form>
            </div>
        </div>

        <!-- Recently Published Videos by You -->
        <section class="studio-card" style="margin-top:24px;">
            <h3 style="font-size:17px;font-weight:800;color:#111827;margin-bottom:14px;">
                <i class="fa-solid fa-film" style="color:#3157e8;margin-right:6px;"></i>
                Your Published Student Lectures
            </h3>
            <div id="teacherPublishedGrid" style="display:grid;grid-template-columns:repeat(auto-fill,minmax(260px,1fr));gap:16px;"></div>
        </section>
    </main>
</div>

<jsp:include page="/includes/teacher-settings-modal.jsp" />
<script>
    (function () {
        const ctx = '${pageContext.request.contextPath}';
        const teacherId = <%= teacher.getId() %>;
        const teacherName = '<%= tName.replace("'", "\\'") %>';

        let currentMode = 'camera';
        let activeStream = null;
        let mediaRecorder = null;
        let recordedChunks = [];
        let recordedBlob = null;
        let recordedSeconds = 0;
        let timerInterval = null;

        const previewVideo = document.getElementById('studioPreviewVideo');
        const btnPrepare = document.getElementById('btnPrepareStream');
        const btnStart = document.getElementById('btnStartRec');
        const btnStop = document.getElementById('btnStopRec');
        const recBadge = document.getElementById('studioRecBadge');
        const timerText = document.getElementById('studioTimerText');
        const statusText = document.getElementById('studioStatusText');
        const uploadBox = document.getElementById('studioFileUploadBox');
        const recControls = document.getElementById('studioRecorderControls');
        const fileInput = document.getElementById('studioFileInput');

        document.querySelectorAll('.studio-mode-btn').forEach(btn => {
            btn.addEventListener('click', () => {
                document.querySelectorAll('.studio-mode-btn').forEach(b => b.classList.remove('active'));
                btn.classList.add('active');
                currentMode = btn.getAttribute('data-mode');
                if (currentMode === 'upload') {
                    uploadBox.style.display = 'block';
                    recControls.style.display = 'none';
                } else {
                    uploadBox.style.display = 'none';
                    recControls.style.display = 'flex';
                }
            });
        });

        fileInput.addEventListener('change', () => {
            const file = fileInput.files[0];
            if (file) {
                recordedBlob = file;
                previewVideo.srcObject = null;
                previewVideo.src = URL.createObjectURL(file);
                previewVideo.muted = false;
                previewVideo.controls = true;
                statusText.textContent = 'File ready: ' + file.name;
            }
        });

        function stopActiveStream() {
            if (activeStream) {
                activeStream.getTracks().forEach(t => t.stop());
                activeStream = null;
            }
        }

        btnPrepare.addEventListener('click', async () => {
            stopActiveStream();
            recordedBlob = null;
            previewVideo.controls = false;
            previewVideo.muted = true;
            try {
                if (currentMode === 'camera') {
                    activeStream = await navigator.mediaDevices.getUserMedia({ video: true, audio: true });
                } else {
                    const screenStream = await navigator.mediaDevices.getDisplayMedia({ video: true, audio: true });
                    try {
                        const micStream = await navigator.mediaDevices.getUserMedia({ audio: true });
                        activeStream = new MediaStream([
                            ...screenStream.getVideoTracks(),
                            ...micStream.getAudioTracks()
                        ]);
                    } catch (_) {
                        activeStream = screenStream;
                    }
                }
                previewVideo.srcObject = activeStream;
                btnStart.disabled = false;
                statusText.textContent = 'Stream connected! Click Start Recording.';
            } catch (err) {
                statusText.textContent = 'Camera/Screen permission denied or unavailable: ' + err.message;
            }
        });

        btnStart.addEventListener('click', () => {
            if (!activeStream) return;
            recordedChunks = [];
            recordedBlob = null;
            recordedSeconds = 0;

            const mimeType = MediaRecorder.isTypeSupported('video/webm;codecs=vp9,opus')
                ? 'video/webm;codecs=vp9,opus'
                : 'video/webm';
            mediaRecorder = new MediaRecorder(activeStream, { mimeType });

            mediaRecorder.ondataavailable = (e) => {
                if (e.data && e.data.size > 0) recordedChunks.push(e.data);
            };
            mediaRecorder.onstop = () => {
                clearInterval(timerInterval);
                recBadge.classList.remove('live');
                recordedBlob = new Blob(recordedChunks, { type: 'video/webm' });
                stopActiveStream();
                previewVideo.srcObject = null;
                previewVideo.src = URL.createObjectURL(recordedBlob);
                previewVideo.muted = false;
                previewVideo.controls = true;
                statusText.textContent = 'Recording ready (' + formatDur(recordedSeconds) + ')! Fill details & Publish.';
                btnStart.disabled = true;
                btnStop.disabled = true;
            };

            mediaRecorder.start(500);
            recBadge.classList.add('live');
            btnStart.disabled = true;
            btnStop.disabled = false;
            statusText.textContent = 'Recording live lecture...';

            timerInterval = setInterval(() => {
                recordedSeconds++;
                timerText.textContent = formatDur(recordedSeconds);
            }, 1000);
        });

        btnStop.addEventListener('click', () => {
            if (mediaRecorder && mediaRecorder.state !== 'inactive') {
                mediaRecorder.stop();
            }
        });

        function formatDur(sec) {
            const m = Math.floor(sec / 60);
            const s = sec % 60;
            return (m < 10 ? '0' : '') + m + ':' + (s < 10 ? '0' : '') + s;
        }

        document.getElementById('publishLectureForm').addEventListener('submit', (e) => {
            e.preventDefault();
            if (!recordedBlob) {
                alert('Please record a video or select an MP4/WebM file first.');
                return;
            }
            const formData = new FormData();
            formData.append('action', 'upload');
            formData.append('teacherId', teacherId);
            formData.append('instructorName', teacherName);
            formData.append('title', document.getElementById('pubTitle').value.trim());
            formData.append('topic', document.getElementById('pubTopic').value);
            formData.append('language', document.getElementById('pubLang').value);
            formData.append('courseId', document.getElementById('pubCourseId').value);
            formData.append('description', document.getElementById('pubDesc').value.trim());
            formData.append('durationSeconds', recordedSeconds || 180);
            formData.append('durationLabel', recordedSeconds > 0 ? formatDur(recordedSeconds) : '03:00');
            formData.append('recordMode', currentMode === 'upload' ? 'upload' : 'recording');

            const fileName = recordedBlob.name ? recordedBlob.name : ('teacher_rec_' + Date.now() + '.webm');
            formData.append('videoFile', recordedBlob, fileName);

            const pWrap = document.getElementById('pubProgressWrap');
            const pBar = document.getElementById('pubProgressBar');
            pWrap.style.display = 'block';
            pBar.style.width = '30%';

            const xhr = new XMLHttpRequest();
            xhr.open('POST', ctx + '/VideoServlet?action=upload', true);
            xhr.upload.onprogress = (ev) => {
                if (ev.lengthComputable) {
                    pBar.style.width = Math.round((ev.loaded / ev.total) * 100) + '%';
                }
            };
            xhr.onload = () => {
                pWrap.style.display = 'none';
                try {
                    const res = JSON.parse(xhr.responseText);
                    if (res.ok) {
                        if (window.CC_I18N) window.CC_I18N.showToast('Video published live to Student Dashboard!');
                        document.getElementById('publishLectureForm').reset();
                        recordedBlob = null;
                        loadTeacherVideos();
                    } else {
                        alert(res.error || 'Publish failed');
                    }
                } catch (_) {
                    alert('Publish response error');
                }
            };
            xhr.send(formData);
        });

        function loadTeacherVideos() {
            fetch(ctx + '/VideoServlet?action=list&teacherId=' + teacherId)
                .then(r => r.json())
                .then(data => {
                    const grid = document.getElementById('teacherPublishedGrid');
                    if (!grid || !data || !data.ok) return;
                    const list = (data.videos || []).slice(0, 8);
                    grid.innerHTML = list.map(v => `
                        <div style="border:1px solid #E8EBF2;border-radius:16px;overflow:hidden;background:#F8FAFC;">
                            <div style="aspect-ratio:16/9;background:#0F172A;position:relative;">
                                <img src="\${v.thumbnailUrl}" style="width:100%;height:100%;object-fit:cover;">
                                <span style="position:absolute;top:8px;left:8px;background:#FFF;padding:3px 9px;border-radius:999px;font-size:10.5px;font-weight:800;">\${v.language}</span>
                            </div>
                            <div style="padding:12px;">
                                <span style="font-size:10.5px;font-weight:800;color:#3157e8;text-transform:uppercase;">\${v.topic}</span>
                                <h4 style="font-size:13.5px;font-weight:700;color:#111827;margin:4px 0 8px;">\${v.title}</h4>
                                <div style="display:flex;justify-content:space-between;font-size:11.5px;color:#64748B;">
                                    <span><i class="fa-regular fa-eye"></i> \${v.viewsCount}</span>
                                    <span><i class="fa-solid fa-thumbs-up"></i> \${v.likesCount}</span>
                                    <span><i class="fa-solid fa-star" style="color:#F59E0B;"></i> \${Number(v.avgRating || 5).toFixed(1)}</span>
                                </div>
                            </div>
                        </div>
                    `).join('');
                });
        }

        document.addEventListener('DOMContentLoaded', () => {
            loadTeacherVideos();
            if (window.CC_I18N) {
                const p = window.CC_I18N.getPrefs();
                if (p.videoLanguage && p.videoLanguage !== 'All') {
                    document.getElementById('pubLang').value = p.videoLanguage;
                }
            }
        });
    })();
</script>
</body>
</html>
