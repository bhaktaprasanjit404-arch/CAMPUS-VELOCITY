/**
 * CAPACITY CONNECT - REAL YOUTUBE-GRADE VIDEO PLAYER & REVIEWS ENGINE
 * Supports:
 *  1) Real Teacher-Recorded / Uploaded .webm / .mp4 streams (HTML5 <video> + HTTP 206 seeking)
 *  2) Real YouTube embeds
 *  3) 130+ Interactive HD Lecture Streams (Canvas captureStream + topic visuals + Multi-language Voice & CC)
 *  4) Live Views, Likes, 5-Star Student Reviews, Comments & Instructor Replies
 */
(function (window, document) {
    'use strict';

    const LANG_LOCALE_MAP = {
        'English': 'en-US',
        'Bengali': 'bn-IN',
        'Hindi': 'hi-IN',
        'Tamil': 'ta-IN',
        'Spanish': 'es-ES',
        'en': 'en-US',
        'bn': 'bn-IN',
        'hi': 'hi-IN',
        'ta': 'ta-IN',
        'es': 'es-ES'
    };

    const TOPIC_VISUALS = {
        'Java': {
            accent: '#FF385C',
            bg1: '#0F172A',
            bg2: '#1E1B4B',
            code: [
                'public class CampusVelocityApp {',
                '  public static void main(String[] args) {',
                '    var stream = List.of("JVM", "OOP", "Spring");',
                '    stream.parallelStream().forEach(System.out::println);',
                '  }',
                '}'
            ],
            nodes: ['JVM ClassLoader', 'Heap & Stack', 'JIT Compiler', 'REST API']
        },
        'Python': {
            accent: '#3B82F6',
            bg1: '#0B132B',
            bg2: '#1C2541',
            code: [
                'import pandas as pd',
                'def analyze_pipeline(df: pd.DataFrame):',
                '    cleaned = df.dropna().groupby("topic").mean()',
                '    return cleaned.sort_values(by="score", ascending=False)',
                '# FastAPI + Async Data Engineering'
            ],
            nodes: ['AST Parser', 'NumPy Vector', 'Pandas DF', 'FastAPI']
        },
        'Data Structures': {
            accent: '#14B8A6',
            bg1: '#042F2E',
            bg2: '#0F172A',
            code: [
                '// O(V + E) Shortest Path / Tree Traversal',
                'Queue<Node> bfs = new ArrayDeque<>();',
                'bfs.offer(root);',
                'while (!bfs.isEmpty()) {',
                '    Node cur = bfs.poll();',
                '    visit(cur);',
                '}'
            ],
            nodes: ['Root [50]', 'Left [25]', 'Right [75]', 'O(log N)']
        },
        'AI & ML': {
            accent: '#8B5CF6',
            bg1: '#1E1B4B',
            bg2: '#311042',
            code: [
                'import torch.nn as nn',
                'class TransformerBlock(nn.Module):',
                '  def forward(self, x):',
                '    attn = self.multihead(x, x, x)',
                '    return self.norm(x + attn)'
            ],
            nodes: ['Input Embeddings', 'Self-Attention', 'Hidden Layers', 'Prediction']
        },
        'Agriculture': {
            accent: '#10B981',
            bg1: '#052E16',
            bg2: '#064E3B',
            code: [
                '// Smart Agri IoT Telemetry Loop',
                'soil_moisture = read_sensor("NPK_ZONE_A")',
                'if soil_moisture < 38.0:',
                '    trigger_drip_valve(zone="A", liters=12.5)',
                'log_ndvi_drone_scan(health_index=0.89)'
            ],
            nodes: ['IoT Soil Sensor', 'Drone NDVI Scan', 'Drip Valve ON', 'Yield +34%']
        },
        'Web Development': {
            accent: '#0EA5E9',
            bg1: '#082F49',
            bg2: '#0F172A',
            code: [
                'function LearningCard({ course, progress }) {',
                '  const [active, setActive] = useState(true);',
                '  return <GlassPanel progress={progress} />;',
                '}'
            ],
            nodes: ['HTML5 DOM', 'React Hooks', 'Servlet JSON', 'Cloud CDN']
        },
        'Database & SQL': {
            accent: '#F59E0B',
            bg1: '#1C1917',
            bg2: '#292524',
            code: [
                'SELECT c.title, AVG(v.avg_rating) AS score',
                'FROM learning_videos v',
                'JOIN courses c ON v.course_id = c.id',
                'GROUP BY c.id ORDER BY score DESC;'
            ],
            nodes: ['B-Tree Index', 'Query Planner', 'ACID Lock', '0.4ms Read']
        },
        'Cloud & DevOps': {
            accent: '#6366F1',
            bg1: '#0F172A',
            bg2: '#1E293B',
            code: [
                'apiVersion: apps/v1',
                'kind: Deployment',
                'metadata: { name: capacity-connect }',
                'spec: { replicas: 4, strategy: RollingUpdate }'
            ],
            nodes: ['Git Push', 'Docker Build', 'K8s Cluster', 'AWS AutoScale']
        },
        'Cybersecurity': {
            accent: '#EF4444',
            bg1: '#18181B',
            bg2: '#27272A',
            code: [
                '// Parameterized Query + BCrypt Verification',
                'PreparedStatement ps = con.prepareStatement(sql);',
                'ps.setString(1, sanitizedInput);',
                'verifyJwtSignature(token, publicKey);'
            ],
            nodes: ['TLS 1.3', 'WAF Filter', 'JWT Verify', 'Zero Trust']
        }
    };

    function getTopicVisual(topic) {
        if (!topic) return TOPIC_VISUALS['Java'];
        for (const key of Object.keys(TOPIC_VISUALS)) {
            if (topic.toLowerCase().includes(key.toLowerCase().split(' ')[0])) {
                return TOPIC_VISUALS[key];
            }
        }
        return TOPIC_VISUALS['Java'];
    }

    function getLocalizedNarration(video, lang) {
        const title = video.title || 'Learning Lecture';
        const topic = video.topic || 'Technology';
        const inst = video.instructorName || 'Faculty';
        const desc = video.description || '';

        if (lang === 'Bengali' || lang === 'bn') {
            return [
                `স্বাগতম ${title} ক্লাসে। আমি ${inst}, আজ আমরা ${topic} সম্পর্কে বিস্তারিত শিখবো।`,
                `প্রথম অধ্যায়: মূল ধারণা ও আর্কিটেকচার। ${desc}`,
                `দ্বিতীয় অধ্যায়: বাস্তব উদাহরণ ও কোড বিশ্লেষণ। ডায়াগ্রাম এবং লাইভ ডেমো লক্ষ্য করুন।`,
                `শেষ অধ্যায়: অনুশীলন এবং সারাংশ। এই ভিডিওর নিচে আপনার রিভিউ এবং প্রশ্ন লিখতে পারেন।`
            ];
        }
        if (lang === 'Hindi' || lang === 'hi') {
            return [
                `नमस्ते! ${title} लेक्चर में आपका स्वागत है। मैं ${inst} हूँ और आज हम ${topic} सीखेंगे।`,
                `अध्याय एक: मुख्य सिद्धांत और आर्किटेक्चर। ${desc}`,
                `अध्याय दो: व्यावहारिक उदाहरण और लाइव कोड विश्लेषण को ध्यान से समझें।`,
                `अंतिम अध्याय: सारांश और अभ्यास। आप नीचे कमेंट बॉक्स में अपना प्रश्न और रिव्यू दे सकते हैं।`
            ];
        }
        if (lang === 'Tamil' || lang === 'ta') {
            return [
                `வணக்கம்! ${title} வகுப்பிற்கு வரவேற்கிறோம். இன்று நாம் ${topic} பற்றி கற்போம்.`,
                `பகுதி ஒன்று: அடிப்படை கட்டமைப்பு மற்றும் செயல்முறை.`,
                `பகுதி இரண்டு: நடைமுறை எடுத்துக்காட்டுகள் மற்றும் குறியீடு விளக்கம்.`,
                `இறுதி பகுதி: பயிற்சி மற்றும் உங்கள் மதிப்பீட்டை கீழே பகிரவும்.`
            ];
        }
        if (lang === 'Spanish' || lang === 'es') {
            return [
                `Bienvenidos a la clase ${title}. Hoy aprenderemos sobre ${topic} con ${inst}.`,
                `Capítulo uno: Arquitectura fundamental y conceptos clave. ${desc}`,
                `Capítulo dos: Demostración práctica paso a paso y análisis en tiempo real.`,
                `Capítulo final: Resumen y reto práctico. Deja tu reseña abajo.`
            ];
        }
        return [
            `Welcome to ${title}, presented by ${inst} on Capacity Connect.`,
            `Chapter One: Core Architecture and Foundations of ${topic}. ${desc}`,
            `Chapter Two: Step-by-step live walkthrough, code patterns, and visual pipeline analysis.`,
            `Chapter Three: Real-world production best practices. Leave your 5-star review and questions below!`
        ];
    }

    function formatTime(sec) {
        const s = Math.max(0, Math.floor(sec || 0));
        const m = Math.floor(s / 60);
        const r = s % 60;
        return m + ':' + (r < 10 ? '0' : '') + r;
    }

    function escapeHtml(str) {
        if (!str) return '';
        return String(str)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;');
    }

    function extractYouTubeId(url) {
        if (!url) return null;
        const m = String(url).trim().match(/(?:youtube\.com\/(?:watch\?.*v=|embed\/|shorts\/|live\/)|youtu\.be\/)([a-zA-Z0-9_-]{11})/);
        return m ? m[1] : null;
    }

    function toYouTubeWatchUrl(url) {
        const id = extractYouTubeId(url);
        return id ? ('https://www.youtube.com/watch?v=' + id) : null;
    }

    function toYouTubeEmbedUrl(url) {
        const id = extractYouTubeId(url);
        if (!id) return url;
        const originParam = (window.location && window.location.protocol && window.location.protocol.startsWith('http'))
            ? ('&origin=' + encodeURIComponent(window.location.origin))
            : '';
        return 'https://www.youtube.com/embed/' + id + '?autoplay=1&rel=0&modestbranding=1&playsinline=1&enablejsapi=1' + originParam;
    }

    let ytApiCallbacks = [];
    let ytApiLoading = false;
    function ensureYouTubeIframeApi(cb) {
        if (window.YT && typeof window.YT.Player === 'function') {
            cb();
            return;
        }
        ytApiCallbacks.push(cb);
        if (ytApiLoading) return;
        ytApiLoading = true;
        const prevReady = window.onYouTubeIframeAPIReady;
        window.onYouTubeIframeAPIReady = function () {
            if (typeof prevReady === 'function') {
                try { prevReady(); } catch (_) {}
            }
            const queue = ytApiCallbacks.slice();
            ytApiCallbacks = [];
            queue.forEach(fn => { try { fn(); } catch (_) {} });
        };
        const tag = document.createElement('script');
        tag.src = 'https://www.youtube.com/iframe_api';
        tag.async = true;
        tag.onerror = () => { ytApiLoading = false; };
        document.head.appendChild(tag);
    }

    class CapacityVideoPlayer {
        constructor(options) {
            this.ctx = options.contextPath || '';
            this.viewportEl = document.getElementById(options.viewportId);
            this.titleEl = document.getElementById(options.titleId);
            this.metaEl = document.getElementById(options.metaId);
            this.descEl = document.getElementById(options.descId);
            this.likeBtn = document.getElementById(options.likeBtnId);
            this.likeCountEl = document.getElementById(options.likeCountId);
            this.viewsEl = document.getElementById(options.viewsId);
            this.ratingEl = document.getElementById(options.ratingId);
            this.commentsListEl = document.getElementById(options.commentsListId);
            this.commentFormEl = document.getElementById(options.commentFormId);
            this.langSelectEl = document.getElementById(options.playerLangSelectId);
            this.youtubeLinkEl = options.youtubeLinkId ? document.getElementById(options.youtubeLinkId) : null;

            this.currentVideo = null;
            this.playerLang = 'English';
            this.voiceEnabled = true;
            this.isPlaying = false;
            this.playbackRate = 1.0;
            this.currentTime = 0;
            this.duration = 720;
            this.rafId = null;
            this.lastTick = 0;
            this.lastChapterSpoken = -1;
            this.selectedRating = 5;
            this.nativeVideoEl = null;
            this.ytPlayerInstance = null;

            this.bindCommentForm();
            this.bindLikeBtn();
            this.bindLangSelector();
        }

        bindLangSelector() {
            if (this.langSelectEl) {
                this.langSelectEl.addEventListener('change', () => {
                    this.playerLang = this.langSelectEl.value;
                    this.lastChapterSpoken = -1;
                    if (this.isPlaying && this.currentVideo && (this.currentVideo.videoUrl || '').startsWith('lecture://')) {
                        this.speakChapter(this.getCurrentChapterIndex());
                    }
                    this.updateSubtitleOverlay();
                });
            }
        }

        bindLikeBtn() {
            if (!this.likeBtn) return;
            this.likeBtn.addEventListener('click', () => {
                if (!this.currentVideo) return;
                fetch(this.ctx + '/VideoServlet?action=like&videoId=' + this.currentVideo.id, { method: 'POST' })
                    .then(r => r.json())
                    .then(data => {
                        if (data.ok) {
                            this.currentVideo.likesCount = data.likesCount;
                            this.currentVideo.likedByCurrentUser = data.liked;
                            if (this.likeCountEl) this.likeCountEl.textContent = data.likesCount;
                            this.likeBtn.classList.toggle('liked', !!data.liked);
                        }
                    })
                    .catch(() => {});
            });
        }

        bindCommentForm() {
            if (!this.commentFormEl) return;
            const stars = this.commentFormEl.querySelectorAll('.star-rate-btn');
            stars.forEach(btn => {
                btn.addEventListener('click', () => {
                    this.selectedRating = parseInt(btn.getAttribute('data-star'), 10) || 5;
                    stars.forEach(s => {
                        const val = parseInt(s.getAttribute('data-star'), 10);
                        s.classList.toggle('active', val <= this.selectedRating);
                    });
                });
            });

            this.commentFormEl.addEventListener('submit', (e) => {
                e.preventDefault();
                if (!this.currentVideo) return;
                const input = this.commentFormEl.querySelector('textarea, input[name="commentText"]');
                const text = input ? input.value.trim() : '';
                if (!text) return;

                const body = new URLSearchParams({
                    action: 'addComment',
                    videoId: this.currentVideo.id,
                    rating: this.selectedRating,
                    commentText: text
                });

                fetch(this.ctx + '/VideoServlet', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: body.toString()
                })
                .then(r => r.json())
                .then(data => {
                    if (data.ok) {
                        if (input) input.value = '';
                        if (data.avgRating && this.ratingEl) {
                            this.ratingEl.textContent = Number(data.avgRating).toFixed(1) + ' (' + data.reviewCount + ')';
                        }
                        this.loadComments(this.currentVideo.id);
                        if (window.CC_I18N) window.CC_I18N.showToast('Review & comment posted!');
                    }
                })
                .catch(() => {});
            });
        }

        loadVideo(video) {
            if (!video || !this.viewportEl) return;
            this.stop();
            this.currentVideo = video;
            this.playerLang = video.language || 'English';
            if (this.langSelectEl) {
                this.langSelectEl.value = this.playerLang;
            }
            this.duration = video.durationSeconds || 720;
            this.currentTime = 0;
            this.lastChapterSpoken = -1;

            // Update metadata UI
            if (this.titleEl) this.titleEl.textContent = video.title;
            if (this.descEl) this.descEl.textContent = video.description || '';
            if (this.viewsEl) this.viewsEl.textContent = (video.viewsCount || 0) + ' views';
            if (this.likeCountEl) this.likeCountEl.textContent = video.likesCount || 0;
            if (this.likeBtn) this.likeBtn.classList.toggle('liked', !!video.likedByCurrentUser);
            if (this.ratingEl) this.ratingEl.textContent = Number(video.avgRating || 4.8).toFixed(1) + ' (' + (video.reviewCount || 0) + ')';
            if (this.metaEl) {
                const isRec = video.sourceType === 'TEACHER_RECORDED' || video.sourceType === 'UPLOADED';
                const ytWatchUrl = toYouTubeWatchUrl(video.videoUrl);
                this.metaEl.innerHTML =
                    `<span class="yt-badge-topic"><i class="fa-solid fa-layer-group"></i> ${escapeHtml(video.topic)}</span>` +
                    `<span class="yt-badge-lang"><i class="fa-solid fa-language"></i> ${escapeHtml(video.language)}</span>` +
                    (isRec ? `<span class="yt-badge-live"><i class="fa-solid fa-video"></i> Teacher Recording</span>` : '') +
                    (ytWatchUrl ? `<span class="yt-badge-yt"><i class="fa-brands fa-youtube"></i> YouTube</span>` : '') +
                    `<span class="yt-instructor-tag"><i class="fa-solid fa-circle-check"></i> ${escapeHtml(video.instructorName || 'Instructor')}</span>`;
            }

            if (this.youtubeLinkEl) {
                const ytWatchUrl = toYouTubeWatchUrl(video.videoUrl);
                if (ytWatchUrl) {
                    this.youtubeLinkEl.href = ytWatchUrl;
                    this.youtubeLinkEl.style.display = 'inline-flex';
                } else {
                    this.youtubeLinkEl.href = '#';
                    this.youtubeLinkEl.style.display = 'none';
                }
            }

            // Increment real view count
            fetch(this.ctx + '/VideoServlet?action=view&videoId=' + video.id, { method: 'POST' })
                .then(r => r.json())
                .then(d => {
                    if (d.ok && this.viewsEl) {
                        video.viewsCount = d.viewsCount;
                        this.viewsEl.textContent = d.viewsCount + ' views';
                    }
                })
                .catch(() => {});

            this.loadComments(video.id);

            const url = (video.videoUrl || '').trim();
            if (url.includes('youtube.com') || url.includes('youtu.be')) {
                this.mountYouTubePlayer(url);
            } else if (url.startsWith('lecture://')) {
                this.mountInteractiveLecturePlayer(video);
            } else {
                this.mountNativeFilePlayer(url, video);
            }
        }

        mountYouTubePlayer(url) {
            const embedUrl = toYouTubeEmbedUrl(url);
            const watchUrl = toYouTubeWatchUrl(url) || url;
            const thumb = (this.currentVideo && this.currentVideo.thumbnailUrl) ? this.currentVideo.thumbnailUrl : '';
            const title = (this.currentVideo && this.currentVideo.title) ? this.currentVideo.title : 'YouTube Learning Video';
            const frameId = 'ccYtFrame_' + Date.now();

            this.viewportEl.innerHTML =
                `<div id="ccYtEmbedWrap" style="position:relative;width:100%;height:100%;background:#050816;">` +
                `<iframe id="${frameId}" src="${escapeHtml(embedUrl)}" title="${escapeHtml(title)}" referrerpolicy="strict-origin-when-cross-origin" allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share" allowfullscreen style="width:100%;height:100%;border:none;display:block;"></iframe>` +
                `</div>`;

            const showEmbedFallback = () => {
                const wrap = document.getElementById('ccYtEmbedWrap');
                if (!wrap) return;
                wrap.innerHTML = `
                    <div style="position:relative;width:100%;height:100%;display:flex;flex-direction:column;align-items:center;justify-content:center;padding:24px;text-align:center;background:#0F172A;color:#FFFFFF;gap:12px;">
                        ${thumb ? `<img src="${escapeHtml(thumb)}" alt="" style="position:absolute;inset:0;width:100%;height:100%;object-fit:cover;opacity:0.22;filter:blur(4px);">` : ''}
                        <div style="position:relative;z-index:2;max-width:460px;display:flex;flex-direction:column;align-items:center;gap:12px;">
                            <i class="fa-brands fa-youtube" style="font-size:44px;color:#FF0000;"></i>
                            <div style="font-size:15px;font-weight:800;line-height:1.35;">${escapeHtml(title)}</div>
                            <div style="font-size:12.5px;color:#CBD5E1;line-height:1.5;">YouTube restricted embedded playback for this video on external sites. Click below to watch it directly on YouTube.</div>
                            <a href="${escapeHtml(watchUrl)}" target="_blank" rel="noopener noreferrer" style="display:inline-flex;align-items:center;gap:8px;background:#FF0000;color:#FFFFFF;font-weight:800;font-size:13px;padding:10px 20px;border-radius:999px;text-decoration:none;box-shadow:0 8px 20px rgba(255,0,0,0.35);">
                                <i class="fa-brands fa-youtube" style="font-size:16px;"></i> Watch Directly on YouTube
                            </a>
                        </div>
                    </div>
                `;
            };

            const loadedVideoId = this.currentVideo ? this.currentVideo.id : null;
            ensureYouTubeIframeApi(() => {
                if (!this.currentVideo || this.currentVideo.id !== loadedVideoId) return;
                const el = document.getElementById(frameId);
                if (!el || !window.YT || typeof window.YT.Player !== 'function') return;
                try {
                    this.ytPlayerInstance = new window.YT.Player(frameId, {
                        events: {
                            onError: () => showEmbedFallback()
                        }
                    });
                } catch (_) {}
            });
        }

        mountNativeFilePlayer(url, video) {
            const poster = video.thumbnailUrl ? `poster="${escapeHtml(video.thumbnailUrl)}"` : '';
            this.viewportEl.innerHTML = `
                <div class="yt-native-wrap" style="position:relative;width:100%;height:100%;background:#000;display:flex;align-items:center;justify-content:center;">
                    <video id="ccNativeVideoEl" controls autoplay playsinline ${poster} style="width:100%;height:100%;max-height:100%;object-fit:contain;background:#000;">
                        <source src="${escapeHtml(url)}">
                    </video>
                </div>
            `;
            this.nativeVideoEl = document.getElementById('ccNativeVideoEl');
            if (this.nativeVideoEl) {
                this.nativeVideoEl.play().catch(() => {});
            }
        }

        mountInteractiveLecturePlayer(video) {
            this.viewportEl.innerHTML = `
                <div class="yt-studio-player" id="ccStudioPlayerRoot">
                    <canvas id="ccLectureCanvas" width="1280" height="720"></canvas>
                    <video id="ccStreamMirrorVideo" muted playsinline style="display:none;"></video>

                    <div class="yt-cc-overlay" id="ccSubtitleBar"></div>

                    <div class="yt-center-play-overlay" id="ccCenterPlayBtn" title="Play / Pause">
                        <i class="fa-solid fa-play"></i>
                    </div>

                    <div class="yt-controls-bar">
                        <div class="yt-scrubber-wrap" id="ccScrubberWrap">
                            <div class="yt-scrubber-bg">
                                <div class="yt-scrubber-fill" id="ccScrubberFill"></div>
                            </div>
                        </div>
                        <div class="yt-controls-row">
                            <div class="yt-ctrl-left">
                                <button type="button" class="yt-ctrl-btn" id="ccBtnPlayPause" title="Play / Pause">
                                    <i class="fa-solid fa-play"></i>
                                </button>
                                <button type="button" class="yt-ctrl-btn" id="ccBtnRewind" title="-10s">
                                    <i class="fa-solid fa-rotate-left"></i>
                                </button>
                                <button type="button" class="yt-ctrl-btn" id="ccBtnForward" title="+10s">
                                    <i class="fa-solid fa-rotate-right"></i>
                                </button>
                                <button type="button" class="yt-ctrl-btn" id="ccBtnVoiceToggle" title="Toggle Multi-Language Voice Narration">
                                    <i class="fa-solid fa-volume-high"></i>
                                </button>
                                <span class="yt-time-display" id="ccTimeDisplay">0:00 / ${formatTime(this.duration)}</span>
                            </div>
                            <div class="yt-ctrl-right">
                                <select id="ccInlineLangSwitch" class="yt-inline-select" title="Audio & Subtitle Language">
                                    <option value="English">EN</option>
                                    <option value="Bengali">বাংলা</option>
                                    <option value="Hindi">हिन्दी</option>
                                    <option value="Tamil">தமிழ்</option>
                                    <option value="Spanish">ES</option>
                                </select>
                                <select id="ccSpeedSwitch" class="yt-inline-select" title="Playback Speed">
                                    <option value="0.75">0.75x</option>
                                    <option value="1" selected>1x</option>
                                    <option value="1.25">1.25x</option>
                                    <option value="1.5">1.5x</option>
                                    <option value="2">2x</option>
                                </select>
                                <button type="button" class="yt-ctrl-btn" id="ccBtnDemoMp4" title="Switch to Real Sample MP4 Stream">
                                    <i class="fa-solid fa-film"></i>
                                </button>
                                <button type="button" class="yt-ctrl-btn" id="ccBtnFullscreen" title="Fullscreen">
                                    <i class="fa-solid fa-expand"></i>
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            `;

            const inlineLang = document.getElementById('ccInlineLangSwitch');
            if (inlineLang) {
                inlineLang.value = this.playerLang;
                inlineLang.addEventListener('change', () => {
                    this.playerLang = inlineLang.value;
                    if (this.langSelectEl) this.langSelectEl.value = this.playerLang;
                    this.lastChapterSpoken = -1;
                    if (this.isPlaying) this.speakChapter(this.getCurrentChapterIndex());
                    this.updateSubtitleOverlay();
                });
            }

            const speedSel = document.getElementById('ccSpeedSwitch');
            if (speedSel) {
                speedSel.addEventListener('change', () => {
                    this.playbackRate = parseFloat(speedSel.value) || 1.0;
                    if (this.isPlaying) this.speakChapter(this.getCurrentChapterIndex());
                });
            }

            const playBtn = document.getElementById('ccBtnPlayPause');
            const centerBtn = document.getElementById('ccCenterPlayBtn');
            const togglePlay = () => {
                if (this.isPlaying) this.pause();
                else this.play();
            };
            if (playBtn) playBtn.addEventListener('click', togglePlay);
            if (centerBtn) centerBtn.addEventListener('click', togglePlay);

            document.getElementById('ccBtnRewind')?.addEventListener('click', () => {
                this.seek(Math.max(0, this.currentTime - 10));
            });
            document.getElementById('ccBtnForward')?.addEventListener('click', () => {
                this.seek(Math.min(this.duration, this.currentTime + 10));
            });

            const voiceBtn = document.getElementById('ccBtnVoiceToggle');
            if (voiceBtn) {
                voiceBtn.addEventListener('click', () => {
                    this.voiceEnabled = !this.voiceEnabled;
                    voiceBtn.innerHTML = this.voiceEnabled
                        ? '<i class="fa-solid fa-volume-high"></i>'
                        : '<i class="fa-solid fa-volume-xmark"></i>';
                    if (!this.voiceEnabled && window.speechSynthesis) {
                        window.speechSynthesis.cancel();
                    } else if (this.isPlaying) {
                        this.speakChapter(this.getCurrentChapterIndex());
                    }
                });
            }

            const scrubber = document.getElementById('ccScrubberWrap');
            if (scrubber) {
                scrubber.addEventListener('click', (e) => {
                    const rect = scrubber.getBoundingClientRect();
                    const pct = Math.max(0, Math.min(1, (e.clientX - rect.left) / rect.width));
                    this.seek(pct * this.duration);
                });
            }

            document.getElementById('ccBtnDemoMp4')?.addEventListener('click', () => {
                this.stop();
                this.mountNativeFilePlayer(this.ctx + '/vedios/learning.mp4', video);
            });

            document.getElementById('ccBtnFullscreen')?.addEventListener('click', () => {
                const root = document.getElementById('ccStudioPlayerRoot');
                if (!document.fullscreenElement && root && root.requestFullscreen) {
                    root.requestFullscreen().catch(() => {});
                } else if (document.exitFullscreen) {
                    document.exitFullscreen().catch(() => {});
                }
            });

            // Connect canvas to a real MediaStream on hidden <video> for true captureStream pipeline
            const canvas = document.getElementById('ccLectureCanvas');
            const mirrorVid = document.getElementById('ccStreamMirrorVideo');
            if (canvas && mirrorVid && typeof canvas.captureStream === 'function') {
                try {
                    mirrorVid.srcObject = canvas.captureStream(30);
                } catch (_) {}
            }

            this.renderLectureFrame(0);
            this.updateSubtitleOverlay();
            this.play();
        }

        getCurrentChapterIndex() {
            const pct = this.duration > 0 ? (this.currentTime / this.duration) : 0;
            if (pct < 0.25) return 0;
            if (pct < 0.50) return 1;
            if (pct < 0.75) return 2;
            return 3;
        }

        updateSubtitleOverlay() {
            const subEl = document.getElementById('ccSubtitleBar');
            if (!subEl || !this.currentVideo) return;
            const lines = getLocalizedNarration(this.currentVideo, this.playerLang);
            const ch = this.getCurrentChapterIndex();
            subEl.textContent = lines[ch] || lines[0];
        }

        speakChapter(chIdx) {
            if (!this.voiceEnabled || !window.speechSynthesis || !this.currentVideo) return;
            try {
                window.speechSynthesis.cancel();
                const lines = getLocalizedNarration(this.currentVideo, this.playerLang);
                const text = lines[chIdx] || lines[0];
                const utter = new SpeechSynthesisUtterance(text);
                utter.lang = LANG_LOCALE_MAP[this.playerLang] || 'en-US';
                utter.rate = this.playbackRate;
                window.speechSynthesis.speak(utter);
                this.lastChapterSpoken = chIdx;
            } catch (_) {}
        }

        play() {
            this.isPlaying = true;
            this.lastTick = performance.now();
            const playBtn = document.getElementById('ccBtnPlayPause');
            const centerBtn = document.getElementById('ccCenterPlayBtn');
            if (playBtn) playBtn.innerHTML = '<i class="fa-solid fa-pause"></i>';
            if (centerBtn) centerBtn.style.opacity = '0';

            const ch = this.getCurrentChapterIndex();
            if (this.lastChapterSpoken !== ch) {
                this.speakChapter(ch);
            }

            const step = (now) => {
                if (!this.isPlaying) return;
                const dt = (now - this.lastTick) / 1000.0;
                this.lastTick = now;
                this.currentTime += dt * this.playbackRate;
                if (this.currentTime >= this.duration) {
                    this.currentTime = 0;
                    this.pause();
                }

                const newCh = this.getCurrentChapterIndex();
                if (newCh !== this.lastChapterSpoken) {
                    this.speakChapter(newCh);
                    this.updateSubtitleOverlay();
                }

                this.renderLectureFrame(now);
                this.updateTimeHud();
                this.rafId = requestAnimationFrame(step);
            };
            this.rafId = requestAnimationFrame(step);
        }

        pause() {
            this.isPlaying = false;
            if (this.rafId) cancelAnimationFrame(this.rafId);
            if (window.speechSynthesis) {
                try { window.speechSynthesis.cancel(); } catch (_) {}
            }
            const playBtn = document.getElementById('ccBtnPlayPause');
            const centerBtn = document.getElementById('ccCenterPlayBtn');
            if (playBtn) playBtn.innerHTML = '<i class="fa-solid fa-play"></i>';
            if (centerBtn) centerBtn.style.opacity = '1';
        }

        seek(sec) {
            this.currentTime = Math.max(0, Math.min(this.duration, sec));
            this.lastChapterSpoken = -1;
            this.updateSubtitleOverlay();
            this.updateTimeHud();
            this.renderLectureFrame(performance.now());
            if (this.isPlaying) {
                this.speakChapter(this.getCurrentChapterIndex());
            }
        }

        stop() {
            this.pause();
            if (this.ytPlayerInstance && typeof this.ytPlayerInstance.destroy === 'function') {
                try { this.ytPlayerInstance.destroy(); } catch (_) {}
                this.ytPlayerInstance = null;
            }
            if (this.nativeVideoEl) {
                try { this.nativeVideoEl.pause(); } catch (_) {}
                this.nativeVideoEl = null;
            }
            if (this.viewportEl) {
                this.viewportEl.innerHTML = '';
            }
        }

        updateTimeHud() {
            const fill = document.getElementById('ccScrubberFill');
            const disp = document.getElementById('ccTimeDisplay');
            const pct = this.duration > 0 ? (this.currentTime / this.duration) * 100 : 0;
            if (fill) fill.style.width = pct.toFixed(2) + '%';
            if (disp) disp.textContent = formatTime(this.currentTime) + ' / ' + formatTime(this.duration);
        }

        renderLectureFrame(nowMs) {
            const canvas = document.getElementById('ccLectureCanvas');
            if (!canvas || !this.currentVideo) return;
            const ctx = canvas.getContext('2d');
            const w = canvas.width;
            const h = canvas.height;
            const vis = getTopicVisual(this.currentVideo.topic);
            const ch = this.getCurrentChapterIndex();
            const t = (nowMs || 0) * 0.002;

            // Background Gradient
            const grad = ctx.createLinearGradient(0, 0, w, h);
            grad.addColorStop(0, vis.bg1);
            grad.addColorStop(1, vis.bg2);
            ctx.fillStyle = grad;
            ctx.fillRect(0, 0, w, h);

            // Subtle Grid
            ctx.strokeStyle = 'rgba(255,255,255,0.04)';
            ctx.lineWidth = 1;
            for (let gx = 0; gx < w; gx += 60) {
                ctx.beginPath(); ctx.moveTo(gx, 0); ctx.lineTo(gx, h); ctx.stroke();
            }
            for (let gy = 0; gy < h; gy += 60) {
                ctx.beginPath(); ctx.moveTo(0, gy); ctx.lineTo(w, gy); ctx.stroke();
            }

            // Ambient Glow Pulse
            const pulse = 180 + Math.sin(t) * 25;
            const rad = ctx.createRadialGradient(w * 0.78, h * 0.25, 10, w * 0.78, h * 0.25, pulse * 2);
            rad.addColorStop(0, vis.accent + '44');
            rad.addColorStop(1, 'transparent');
            ctx.fillStyle = rad;
            ctx.fillRect(0, 0, w, h);

            // Top Header Pill
            ctx.fillStyle = vis.accent;
            ctx.beginPath();
            ctx.roundRect(56, 44, 220, 36, 18);
            ctx.fill();
            ctx.fillStyle = '#FFFFFF';
            ctx.font = 'bold 16px Inter, sans-serif';
            ctx.fillText(this.currentVideo.topic.toUpperCase() + ' • ' + this.playerLang.toUpperCase(), 74, 68);

            // Chapter indicator
            const chapters = ['01. Concept Overview', '02. Core Architecture', '03. Live Implementation', '04. Real-World Summary'];
            ctx.fillStyle = 'rgba(255,255,255,0.75)';
            ctx.font = '600 18px Inter, sans-serif';
            ctx.fillText(chapters[ch], 300, 68);

            // Lecture Title
            ctx.fillStyle = '#FFFFFF';
            ctx.font = '800 34px Inter, sans-serif';
            const titleText = (this.currentVideo.title || '').slice(0, 58);
            ctx.fillText(titleText, 56, 130);

            // Left Panel: Live Animated Code / Telemetry Card
            ctx.fillStyle = 'rgba(15, 23, 42, 0.88)';
            ctx.strokeStyle = 'rgba(255,255,255,0.14)';
            ctx.lineWidth = 2;
            ctx.beginPath();
            ctx.roundRect(56, 175, 640, 390, 20);
            ctx.fill();
            ctx.stroke();

            // Window traffic dots
            ['#EF4444', '#F59E0B', '#10B981'].forEach((col, i) => {
                ctx.fillStyle = col;
                ctx.beginPath();
                ctx.arc(88 + i * 22, 205, 6, 0, Math.PI * 2);
                ctx.fill();
            });

            // Animated Code Lines
            ctx.font = '600 20px Consolas, monospace';
            vis.code.forEach((line, idx) => {
                const highlight = (Math.floor(this.currentTime / 3) % vis.code.length) === idx;
                if (highlight) {
                    ctx.fillStyle = vis.accent + '33';
                    ctx.fillRect(70, 235 + idx * 46, 610, 36);
                }
                ctx.fillStyle = highlight ? '#FFFFFF' : '#CBD5E1';
                ctx.fillText(line, 86, 260 + idx * 46);
            });

            // Right Panel: Interactive Pipeline Diagram Nodes
            const nodes = vis.nodes;
            nodes.forEach((label, idx) => {
                const nx = 755;
                const ny = 185 + idx * 96;
                const activeNode = Math.floor(this.currentTime / 2.5) % nodes.length === idx;

                if (idx < nodes.length - 1) {
                    ctx.strokeStyle = activeNode ? vis.accent : 'rgba(255,255,255,0.22)';
                    ctx.lineWidth = 3;
                    ctx.beginPath();
                    ctx.moveTo(nx + 220, ny + 64);
                    ctx.lineTo(nx + 220, ny + 96);
                    ctx.stroke();
                }

                ctx.fillStyle = activeNode ? vis.accent : 'rgba(255,255,255,0.08)';
                ctx.strokeStyle = activeNode ? '#FFFFFF' : 'rgba(255,255,255,0.2)';
                ctx.beginPath();
                ctx.roundRect(nx, ny, 440, 64, 16);
                ctx.fill();
                ctx.stroke();

                ctx.fillStyle = '#FFFFFF';
                ctx.font = 'bold 20px Inter, sans-serif';
                ctx.fillText((idx + 1) + '. ' + label, nx + 24, ny + 39);
            });

            // Bottom-Right Instructor PiP Badge
            ctx.fillStyle = 'rgba(15, 23, 42, 0.9)';
            ctx.strokeStyle = vis.accent;
            ctx.lineWidth = 2;
            ctx.beginPath();
            ctx.roundRect(910, 585, 315, 62, 16);
            ctx.fill();
            ctx.stroke();

            ctx.fillStyle = vis.accent;
            ctx.beginPath();
            ctx.arc(946, 616, 18, 0, Math.PI * 2);
            ctx.fill();
            ctx.fillStyle = '#FFF';
            ctx.font = 'bold 16px Inter, sans-serif';
            const inst = this.currentVideo.instructorName || 'Instructor';
            ctx.fillText(inst.charAt(0).toUpperCase(), 940, 622);
            ctx.fillText(inst, 976, 614);
            ctx.fillStyle = '#94A3B8';
            ctx.font = '500 13px Inter, sans-serif';
            ctx.fillText('HD Interactive Lecture • Live Audio', 976, 634);
        }

        loadComments(videoId) {
            if (!this.commentsListEl) return;
            this.commentsListEl.innerHTML = '<div style="padding:16px;color:#64748B;font-size:13px;">Loading reviews & comments...</div>';
            fetch(this.ctx + '/VideoServlet?action=comments&videoId=' + videoId)
                .then(r => r.json())
                .then(data => {
                    const list = (data && data.comments) ? data.comments : [];
                    if (list.length === 0) {
                        this.commentsListEl.innerHTML = '<div style="padding:18px;text-align:center;color:#94A3B8;font-size:13px;">No reviews yet. Be the first student to rate and review this lecture!</div>';
                        return;
                    }
                    this.commentsListEl.innerHTML = list.map(c => {
                        const stars = '★'.repeat(c.rating || 5) + '☆'.repeat(5 - (c.rating || 5));
                        const replyHtml = c.teacherReply
                            ? `<div class="yt-teacher-reply">
                                   <span class="yt-reply-badge"><i class="fa-solid fa-chalkboard-user"></i> Instructor Reply</span>
                                   <p>${escapeHtml(c.teacherReply)}</p>
                               </div>`
                            : '';
                        return `
                            <div class="yt-comment-item">
                                <div class="yt-comment-avatar">${escapeHtml((c.userName || 'S').charAt(0).toUpperCase())}</div>
                                <div class="yt-comment-body">
                                    <div class="yt-comment-head">
                                        <strong>${escapeHtml(c.userName)}</strong>
                                        <span class="yt-comment-stars">${stars}</span>
                                        <span class="yt-comment-date">${escapeHtml((c.createdAt || '').slice(0, 16))}</span>
                                    </div>
                                    <p class="yt-comment-text">${escapeHtml(c.commentText)}</p>
                                    ${replyHtml}
                                </div>
                            </div>
                        `;
                    }).join('');
                })
                .catch(() => {
                    this.commentsListEl.innerHTML = '';
                });
        }
    }

    window.CapacityVideoPlayer = CapacityVideoPlayer;
    window.CC_YOUTUBE_HELPERS = {
        extractYouTubeId,
        toYouTubeWatchUrl,
        toYouTubeEmbedUrl
    };
})(window, document);
