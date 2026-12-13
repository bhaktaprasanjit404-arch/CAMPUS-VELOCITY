/**
 * CAPACITY CONNECT - GLOBAL MULTI-LANGUAGE i18n & PREFERENCES ENGINE
 * Supports: English (en), Bengali (bn), Hindi (hi), Tamil (ta), Spanish (es)
 * Automatically translates Student Dashboard, all Student Sidebar Pages,
 * Teacher Dashboard, Video Studio, and Reviews Hub, and syncs Video Language.
 */
(function (window, document) {
    'use strict';

    const TRANSLATIONS = {
        en: {
            // Brand & Common
            brand_top: "CAPACITY",
            brand_sub: "CONNECT",
            nav_dashboard: "Dashboard",
            nav_my_courses: "My Courses",
            nav_learning_videos: "Learning Videos",
            nav_resources: "Resources",
            nav_assignments: "Assignments",
            nav_doubt_forum: "Doubt Forum",
            nav_my_progress: "My Progress",
            nav_certificates: "Certificates",
            nav_notifications: "Notifications",
            nav_settings: "Settings",
            nav_logout: "Logout",
            nav_ai_advisor: "AI Advisor",
            promo_title: "Dream Big",
            promo_sub: "Learn More",
            promo_btn: "Explore Courses →",

            // Topbar & Hero
            search_placeholder: "Search 130+ videos (Java, Python, AI, Agriculture...), courses, resources...",
            role_student: "Student",
            role_teacher: "Teacher",
            hero_badge: "Welcome to Capacity Connect",
            hero_greeting_prefix: "Hey",
            hero_subtext: "Keep learning, keep growing. Your goals are within reach!",
            hero_cta: "Continue Learning →",

            // KPIs
            kpi_enrolled: "Courses Enrolled",
            kpi_resources: "Resources Available",
            kpi_assignments: "Pending Assignments",
            kpi_progress: "Overall Progress",

            // Dashboard Panels
            panel_continue_learning: "Continue Learning",
            panel_your_courses: "Your Courses",
            panel_upcoming_schedule: "Upcoming Schedule",
            panel_download_resources: "Download Resources",
            panel_submit_doubt: "Submit Your Doubt",
            panel_assignments: "Assignments",
            panel_trending_videos: "130+ Interactive Learning Videos",
            view_all: "View All →",
            view_calendar: "View Calendar →",
            watch_now: "Watch Now",
            join_now: "Join Now",
            view_btn: "View",
            join_btn: "Join",
            progress_label: "Progress",
            doubt_prompt: "+ Ask anything related to your course...",
            doubt_placeholder: "Type your doubt here...",
            doubt_attach: "Attach Screenshot (Optional)",
            doubt_submit: "Submit Doubt →",
            due_soon: "Due Soon",
            open_tag: "Open",

            // Video Library & Player
            videos_hub_title: "Learning Videos Library",
            videos_hub_sub: "130+ Real Playable Lectures & Teacher Recordings across Java, Python, DSA, AI, Agriculture & More",
            filter_all_topics: "All Topics",
            filter_all_langs: "All Languages",
            video_lang_label: "Video Language",
            ui_lang_label: "Dashboard Language",
            reviews_comments_title: "Student Reviews & Comments",
            rate_this_video: "Rate this video",
            write_comment_placeholder: "Write a review or ask a question about this lecture...",
            post_review_btn: "Post Review",
            up_next_title: "Recommended & Up Next",
            teacher_recorded_badge: "Teacher Live Recording",
            likes_label: "Likes",
            views_label: "Views",

            // Settings Modal & Page
            settings_title: "Settings & Language Preferences",
            settings_sub: "Customize your dashboard interface language, preferred video lecture language, and account session.",
            settings_ui_lang: "Dashboard Interface Language",
            settings_ui_hint: "Instantly translates all menus, cards, buttons, and labels across your entire workspace.",
            settings_video_lang: "Preferred Video Language",
            settings_video_hint: "Automatically shifts video recommendations and the Learning Videos library to your chosen language.",
            settings_save: "Save Preferences",
            settings_saved_toast: "Preferences updated! Dashboard & videos switched.",
            settings_account_section: "Account & Session",
            btn_logout_now: "Logout from Account",

            // Teacher Dashboard & Studio
            teacher_portal: "TEACHER PORTAL",
            teacher_welcome: "Welcome back,",
            teacher_hero_tag: "TEACHER OVERVIEW",
            teacher_hero_title: "Inspire. Teach. Transform.",
            teacher_hero_desc: "Record real video lectures, manage courses, track student progress, and respond to student reviews from one workspace.",
            t_nav_dashboard: "Dashboard",
            t_nav_studio: "Video Studio",
            t_nav_reviews: "Video Reviews",
            t_nav_courses: "My Courses",
            t_nav_students: "Students",
            t_nav_attendance: "Attendance",
            t_nav_progress: "Student Progress",
            t_nav_performance: "Performance",
            t_nav_notifications: "Notifications",
            t_nav_profile: "Profile",
            t_nav_settings: "Settings",
            t_stat_courses: "MY COURSES",
            t_stat_students: "STUDENTS",
            t_stat_assignments: "ASSIGNMENTS",
            t_stat_performance: "PERFORMANCE",
            t_quick_actions: "Quick Actions",
            t_record_video_title: "Record & Publish Lecture",
            t_record_video_desc: "Record camera or screen video and publish directly to Student Dashboard.",
            t_reviews_title: "Video Reviews & Comments",
            t_reviews_desc: "Read 5-star student ratings, feedback, and reply to questions.",
            studio_heading: "Teacher Video Recording Studio",
            studio_subheading: "Record real webcam or screen lectures and publish automatically to the Student Dashboard.",
            studio_start_rec: "Start Recording",
            studio_stop_rec: "Stop Recording",
            studio_publish: "Publish to Student Dashboard",
            reviews_heading: "Student Video Reviews & Comments",
            reviews_subheading: "Monitor ratings and reply directly to student feedback on every lecture."
        },

        bn: {
            brand_top: "CAPACITY",
            brand_sub: "CONNECT",
            nav_dashboard: "ড্যাশবোর্ড",
            nav_my_courses: "আমার কোর্স",
            nav_learning_videos: "লার্নিং ভিডিও",
            nav_resources: "রিসোর্স",
            nav_assignments: "অ্যাসাইনমেন্ট",
            nav_doubt_forum: "ডাউট ফোরাম",
            nav_my_progress: "আমার অগ্রগতি",
            nav_certificates: "সার্টিফিকেট",
            nav_notifications: "নোটিফিকেশন",
            nav_settings: "সেটিংস",
            nav_logout: "লগআউট",
            nav_ai_advisor: "AI উপদেষ্টা",
            promo_title: "বড় স্বপ্ন দেখো",
            promo_sub: "আরও শিখো",
            promo_btn: "কোর্স দেখুন →",

            search_placeholder: "১৩০+ ভিডিও (Java, Python, AI, কৃষি...), কোর্স বা নোট খুঁজুন...",
            role_student: "শিক্ষার্থী",
            role_teacher: "শিক্ষক",
            hero_badge: "Capacity Connect-এ স্বাগতম",
            hero_greeting_prefix: "হ্যালো",
            hero_subtext: "শিখতে থাকো, এগিয়ে যাও। তোমার লক্ষ্য হাতের নাগালেই!",
            hero_cta: "শেখা চালিয়ে যান →",

            kpi_enrolled: "ভর্তিকৃত কোর্স",
            kpi_resources: "উপলব্ধ রিসোর্স",
            kpi_assignments: "বাকি অ্যাসাইনমেন্ট",
            kpi_progress: "সামগ্রিক অগ্রগতি",

            panel_continue_learning: "শেখা চালিয়ে যান",
            panel_your_courses: "আপনার কোর্সসমূহ",
            panel_upcoming_schedule: "আসন্ন সময়সূচী",
            panel_download_resources: "রিসোর্স ডাউনলোড",
            panel_submit_doubt: "আপনার প্রশ্ন জমা দিন",
            panel_assignments: "অ্যাসাইনমেন্ট",
            panel_trending_videos: "১৩০+ ইন্টারেক্টিভ লার্নিং ভিডিও",
            view_all: "সব দেখুন →",
            view_calendar: "ক্যালেন্ডার দেখুন →",
            watch_now: "এখনই দেখুন",
            join_now: "এখনই যোগ দিন",
            view_btn: "দেখুন",
            join_btn: "যোগ দিন",
            progress_label: "অগ্রগতি",
            doubt_prompt: "+ আপনার কোর্স সম্পর্কিত যেকোনো প্রশ্ন লিখুন...",
            doubt_placeholder: "এখানে আপনার প্রশ্ন বা ডাউট লিখুন...",
            doubt_attach: "স্ক্রিনশট যুক্ত করুন (ঐচ্ছিক)",
            doubt_submit: "প্রশ্ন পাঠান →",
            due_soon: "শীঘ্রই শেষ",
            open_tag: "খোলা",

            videos_hub_title: "লার্নিং ভিডিও লাইব্রেরি",
            videos_hub_sub: "Java, Python, DSA, AI, কৃষি ও আরও বিষয়ে ১৩০+ প্লে-যোগ্য লেকচার এবং শিক্ষকের রেকর্ডিং",
            filter_all_topics: "সব বিষয়",
            filter_all_langs: "সব ভাষা",
            video_lang_label: "ভিডিওর ভাষা",
            ui_lang_label: "ড্যাশবোর্ড ভাষা",
            reviews_comments_title: "শিক্ষার্থীদের রিভিউ ও মন্তব্য",
            rate_this_video: "ভিডিওটি রেট করুন",
            write_comment_placeholder: "এই লেকচার সম্পর্কে আপনার মতামত বা প্রশ্ন লিখুন...",
            post_review_btn: "রিভিউ পোস্ট করুন",
            up_next_title: "সুপারিশকৃত ও পরবর্তী ভিডিও",
            teacher_recorded_badge: "শিক্ষকের রেকর্ডিং",
            likes_label: "লাইক",
            views_label: "ভিউ",

            settings_title: "সেটিংস ও ভাষা নির্বাচন",
            settings_sub: "আপনার ড্যাশবোর্ডের ভাষা, ভিডিও লেকচারের ভাষা এবং অ্যাকাউন্ট সেশন নিয়ন্ত্রণ করুন।",
            settings_ui_lang: "ড্যাশবোর্ড ইন্টারফেস ভাষা",
            settings_ui_hint: "সমস্ত মেনু, কার্ড, বাটন এবং লেখা স্বয়ংক্রিয়ভাবে নির্বাচিত ভাষায় পরিবর্তিত হবে।",
            settings_video_lang: "পছন্দের ভিডিও ভাষা",
            settings_video_hint: "ভিডিও লাইব্রেরি এবং সুপারিশগুলো স্বয়ংক্রিয়ভাবে নির্বাচিত ভাষায় চলে আসবে।",
            settings_save: "সেটিংস সংরক্ষণ করুন",
            settings_saved_toast: "পছন্দ সংরক্ষিত হয়েছে! ড্যাশবোর্ড ও ভিডিও ভাষা পরিবর্তিত হয়েছে।",
            settings_account_section: "অ্যাকাউন্ট ও সেশন",
            btn_logout_now: "অ্যাকাউন্ট থেকে লগআউট করুন",

            teacher_portal: "শিক্ষক পোর্টাল",
            teacher_welcome: "স্বাগতম,",
            teacher_hero_tag: "শিক্ষক ওভারভিউ",
            teacher_hero_title: "অনুপ্রেরণা দিন। শেখান। পরিবর্তন আনুন।",
            teacher_hero_desc: "লাইভ ভিডিও লেকচার রেকর্ড করুন, কোর্স পরিচালনা করুন এবং শিক্ষার্থীদের রিভিউ ও প্রশ্নের উত্তর দিন।",
            t_nav_dashboard: "ড্যাশবোর্ড",
            t_nav_studio: "ভিডিও স্টুডিও",
            t_nav_reviews: "ভিডিও রিভিউ",
            t_nav_courses: "আমার কোর্স",
            t_nav_students: "শিক্ষার্থীবৃন্দ",
            t_nav_attendance: "উপস্থিতি",
            t_nav_progress: "শিক্ষার্থীর অগ্রগতি",
            t_nav_performance: "পারফরম্যান্স",
            t_nav_notifications: "নোটিফিকেশন",
            t_nav_profile: "প্রোফাইল",
            t_nav_settings: "সেটিংস",
            t_stat_courses: "আমার কোর্স",
            t_stat_students: "শিক্ষার্থী",
            t_stat_assignments: "অ্যাসাইনমেন্ট",
            t_stat_performance: "পারফরম্যান্স",
            t_quick_actions: "দ্রুত অ্যাকশন",
            t_record_video_title: "লেকচার রেকর্ড ও প্রকাশ করুন",
            t_record_video_desc: "ক্যামেরা বা স্ক্রিন ভিডিও রেকর্ড করে সরাসরি স্টুডেন্ট ড্যাশবোর্ডে যুক্ত করুন।",
            t_reviews_title: "ভিডিও রিভিউ ও মন্তব্য",
            t_reviews_desc: "শিক্ষার্থীদের ৫-স্টার রেটিং দেখুন এবং সরাসরি উত্তর দিন।",
            studio_heading: "শিক্ষক ভিডিও রেকর্ডিং স্টুডিও",
            studio_subheading: "ক্যামেরা বা স্ক্রিন লেকচার রেকর্ড করুন এবং স্বয়ংক্রিয়ভাবে স্টুডেন্ট ড্যাশবোর্ডে প্রকাশ করুন।",
            studio_start_rec: "রেকর্ডিং শুরু করুন",
            studio_stop_rec: "রেকর্ডিং থামান",
            studio_publish: "স্টুডেন্ট ড্যাশবোর্ডে প্রকাশ করুন",
            reviews_heading: "শিক্ষার্থীদের ভিডিও রিভিউ ও মন্তব্য",
            reviews_subheading: "প্রতিটি লেকচারের রেটিং দেখুন এবং সরাসরি শিক্ষার্থীদের মন্তব্যের উত্তর দিন।"
        },

        hi: {
            brand_top: "CAPACITY",
            brand_sub: "CONNECT",
            nav_dashboard: "डैशबोर्ड",
            nav_my_courses: "मेरे कोर्स",
            nav_learning_videos: "लर्निंग वीडियो",
            nav_resources: "संसाधन",
            nav_assignments: "असाइनमेंट",
            nav_doubt_forum: "डाउट फ़ोरम",
            nav_my_progress: "मेरी प्रगति",
            nav_certificates: "प्रमाणपत्र",
            nav_notifications: "सूचनाएँ",
            nav_settings: "सेटिंग्स",
            nav_logout: "लॉगआउट",
            nav_ai_advisor: "AI सलाहकार",
            promo_title: "बड़े सपने देखें",
            promo_sub: "और सीखें",
            promo_btn: "कोर्स देखें →",

            search_placeholder: "130+ वीडियो (Java, Python, AI, कृषि...), कोर्स या नोट्स खोजें...",
            role_student: "छात्र",
            role_teacher: "शिक्षक",
            hero_badge: "Capacity Connect में आपका स्वागत है",
            hero_greeting_prefix: "नमस्ते",
            hero_subtext: "सीखते रहें, आगे बढ़ते रहें। आपके लक्ष्य आपकी पहुँच में हैं!",
            hero_cta: "सीखना जारी रखें →",

            kpi_enrolled: "नामांकित कोर्स",
            kpi_resources: "उपलब्ध संसाधन",
            kpi_assignments: "लंबित असाइनमेंट",
            kpi_progress: "कुल प्रगति",

            panel_continue_learning: "सीखना जारी रखें",
            panel_your_courses: "आपके कोर्स",
            panel_upcoming_schedule: "आगामी समय-सारणी",
            panel_download_resources: "संसाधन डाउनलोड",
            panel_submit_doubt: "अपना संदेह पूछें",
            panel_assignments: "असाइनमेंट",
            panel_trending_videos: "130+ इंटरैक्टिव लर्निंग वीडियो",
            view_all: "सभी देखें →",
            view_calendar: "कैलेंडर देखें →",
            watch_now: "अभी देखें",
            join_now: "अभी जुड़ें",
            view_btn: "देखें",
            join_btn: "जुड़ें",
            progress_label: "प्रगति",
            doubt_prompt: "+ अपने कोर्स से जुड़ा कोई भी प्रश्न पूछें...",
            doubt_placeholder: "यहाँ अपना प्रश्न या डाउट लिखें...",
            doubt_attach: "स्क्रीनशॉट संलग्न करें (वैकल्पिक)",
            doubt_submit: "प्रश्न भेजें →",
            due_soon: "जल्द अंतिम तिथि",
            open_tag: "खुला",

            videos_hub_title: "लर्निंग वीडियो लाइब्रेरी",
            videos_hub_sub: "Java, Python, DSA, AI, कृषि और अन्य विषयों पर 130+ प्ले करने योग्य लेक्चर और शिक्षक रिकॉर्डिंग",
            filter_all_topics: "सभी विषय",
            filter_all_langs: "सभी भाषाएँ",
            video_lang_label: "वीडियो भाषा",
            ui_lang_label: "डैशबोर्ड भाषा",
            reviews_comments_title: "छात्र समीक्षाएँ और टिप्पणियाँ",
            rate_this_video: "इस वीडियो को रेट करें",
            write_comment_placeholder: "इस लेक्चर पर अपनी समीक्षा या प्रश्न लिखें...",
            post_review_btn: "समीक्षा पोस्ट करें",
            up_next_title: "सुझाए गए और अगले वीडियो",
            teacher_recorded_badge: "शिक्षक रिकॉर्डिंग",
            likes_label: "लाइक्स",
            views_label: "व्यूज़",

            settings_title: "सेटिंग्स और भाषा प्राथमिकताएँ",
            settings_sub: "अपने डैशबोर्ड की भाषा, वीडियो लेक्चर की भाषा और लॉगआउट नियंत्रित करें।",
            settings_ui_lang: "डैशबोर्ड इंटरफ़ेस भाषा",
            settings_ui_hint: "पूरे डैशबोर्ड के सभी मेनू, कार्ड और बटन तुरंत चुनी गई भाषा में बदल जाते हैं।",
            settings_video_lang: "पसंदीदा वीडियो भाषा",
            settings_video_hint: "वीडियो लाइब्रेरी और सुझाव स्वचालित रूप से चुनी गई भाषा में शिफ्ट हो जाते हैं।",
            settings_save: "सेटिंग्स सहेजें",
            settings_saved_toast: "प्राथमिकताएँ सहेजी गईं! डैशबोर्ड और वीडियो भाषा बदल गई।",
            settings_account_section: "खाता और सत्र",
            btn_logout_now: "खाते से लॉगआउट करें",

            teacher_portal: "शिक्षक पोर्टल",
            teacher_welcome: "वापसी पर स्वागत है,",
            teacher_hero_tag: "शिक्षक अवलोकन",
            teacher_hero_title: "प्रेरित करें। सिखाएँ। बदलाव लाएँ।",
            teacher_hero_desc: "रियल वीडियो लेक्चर रिकॉर्ड करें, कोर्स प्रबंधित करें और छात्रों की समीक्षाओं का उत्तर दें।",
            t_nav_dashboard: "डैशबोर्ड",
            t_nav_studio: "वीडियो स्टूडियो",
            t_nav_reviews: "वीडियो समीक्षाएँ",
            t_nav_courses: "मेरे कोर्स",
            t_nav_students: "छात्र",
            t_nav_attendance: "उपस्थिति",
            t_nav_progress: "छात्र प्रगति",
            t_nav_performance: "प्रदर्शन",
            t_nav_notifications: "सूचनाएँ",
            t_nav_profile: "प्रोफ़ाइल",
            t_nav_settings: "सेटिंग्स",
            t_stat_courses: "मेरे कोर्स",
            t_stat_students: "छात्र",
            t_stat_assignments: "असाइनमेंट",
            t_stat_performance: "प्रदर्शन",
            t_quick_actions: "त्वरित कार्य",
            t_record_video_title: "लेक्चर रिकॉर्ड व प्रकाशित करें",
            t_record_video_desc: "कैमरा या स्क्रीन वीडियो रिकॉर्ड करें और सीधे छात्र डैशबोर्ड पर प्रकाशित करें।",
            t_reviews_title: "वीडियो समीक्षाएँ व टिप्पणियाँ",
            t_reviews_desc: "छात्रों की 5-स्टार रेटिंग देखें और सीधे उत्तर दें।",
            studio_heading: "शिक्षक वीडियो रिकॉर्डिंग स्टूडियो",
            studio_subheading: "असली वेबकैम या स्क्रीन लेक्चर रिकॉर्ड करें और छात्र डैशबोर्ड में जोड़ें।",
            studio_start_rec: "रिकॉर्डिंग शुरू करें",
            studio_stop_rec: "रिकॉर्डिंग रोकें",
            studio_publish: "छात्र डैशबोर्ड पर प्रकाशित करें",
            reviews_heading: "छात्र वीडियो समीक्षाएँ और टिप्पणियाँ",
            reviews_subheading: "हर लेक्चर की रेटिंग देखें और छात्रों के प्रश्नों का उत्तर दें।"
        },

        ta: {
            brand_top: "CAPACITY",
            brand_sub: "CONNECT",
            nav_dashboard: "டாஷ்போர்டு",
            nav_my_courses: "என் பாடங்கள்",
            nav_learning_videos: "கற்றல் வீடியோக்கள்",
            nav_resources: "வளங்கள்",
            nav_assignments: "பணிகள்",
            nav_doubt_forum: "சந்தேக மன்றம்",
            nav_my_progress: "முன்னேற்றம்",
            nav_certificates: "சான்றிதழ்கள்",
            nav_notifications: "அறிவிப்புகள்",
            nav_settings: "அமைப்புகள்",
            nav_logout: "வெளியேறு",
            hero_badge: "Capacity Connect-க்கு வரவேற்கிறோம்",
            hero_greeting_prefix: "வணக்கம்",
            hero_subtext: "தொடர்ந்து கற்றுக்கொள்ளுங்கள், வளருங்கள்!",
            hero_cta: "கற்றலைத் தொடரவும் →",
            kpi_enrolled: "சேர்ந்த பாடங்கள்",
            kpi_resources: "கிடைக்கும் வளங்கள்",
            kpi_assignments: "நிலுவை பணிகள்",
            kpi_progress: "மொத்த முன்னேற்றம்",
            panel_continue_learning: "கற்றலைத் தொடரவும்",
            panel_your_courses: "உங்கள் பாடங்கள்",
            panel_upcoming_schedule: "வரவிருக்கும் அட்டவணை",
            panel_download_resources: "வளங்களைப் பதிவிறக்கவும்",
            panel_submit_doubt: "சந்தேகத்தைக் கேளுங்கள்",
            panel_assignments: "பணிகள்",
            panel_trending_videos: "130+ கற்றல் வீடியோக்கள்",
            watch_now: "இப்போது பார்க்கவும்",
            settings_title: "அமைப்புகள் மற்றும் மொழி",
            settings_ui_lang: "டாஷ்போர்டு மொழி",
            settings_video_lang: "வீடியோ மொழி",
            settings_save: "சேமிக்கவும்",
            btn_logout_now: "வெளியேறவும்",
            t_nav_dashboard: "டாஷ்போர்டு",
            t_nav_studio: "வீடியோ ஸ்டுடியோ",
            t_nav_reviews: "மதிப்புரைகள்",
            t_nav_settings: "அமைப்புகள்"
        },

        es: {
            brand_top: "CAPACITY",
            brand_sub: "CONNECT",
            nav_dashboard: "Panel",
            nav_my_courses: "Mis Cursos",
            nav_learning_videos: "Videos de Aprendizaje",
            nav_resources: "Recursos",
            nav_assignments: "Tareas",
            nav_doubt_forum: "Foro de Dudas",
            nav_my_progress: "Mi Progreso",
            nav_certificates: "Certificados",
            nav_notifications: "Notificaciones",
            nav_settings: "Configuración",
            nav_logout: "Cerrar Sesión",
            hero_badge: "Bienvenido a Capacity Connect",
            hero_greeting_prefix: "Hola",
            hero_subtext: "Sigue aprendiendo, sigue creciendo. ¡Tus metas están a tu alcance!",
            hero_cta: "Continuar Aprendiendo →",
            kpi_enrolled: "Cursos Inscritos",
            kpi_resources: "Recursos Disponibles",
            kpi_assignments: "Tareas Pendientes",
            kpi_progress: "Progreso General",
            panel_continue_learning: "Continuar Aprendiendo",
            panel_your_courses: "Tus Cursos",
            panel_upcoming_schedule: "Próximo Horario",
            panel_download_resources: "Descargar Recursos",
            panel_submit_doubt: "Envía tu Duda",
            panel_assignments: "Tareas",
            panel_trending_videos: "130+ Videos Educativos",
            watch_now: "Ver Ahora",
            settings_title: "Configuración e Idioma",
            settings_ui_lang: "Idioma del Panel",
            settings_video_lang: "Idioma de Videos",
            settings_save: "Guardar Preferencias",
            btn_logout_now: "Cerrar Sesión",
            t_nav_dashboard: "Panel",
            t_nav_studio: "Estudio de Video",
            t_nav_reviews: "Reseñas",
            t_nav_settings: "Configuración"
        }
    };

    const LANG_LABELS = {
        en: "English",
        bn: "বাংলা (Bengali)",
        hi: "हिन्दी (Hindi)",
        ta: "தமிழ் (Tamil)",
        es: "Español (Spanish)"
    };

    function getContextPath() {
        if (window.CC_CTX !== undefined) return window.CC_CTX;
        const path = window.location.pathname;
        const markers = ['/user/', '/teacher/', '/admin/'];
        for (const m of markers) {
            if (path.includes(m)) return path.substring(0, path.indexOf(m));
        }
        return '';
    }

    function getPrefs() {
        return {
            uiLanguage: localStorage.getItem('cc_ui_lang') || 'en',
            videoLanguage: localStorage.getItem('cc_video_lang') || 'All'
        };
    }

    function t(key) {
        const lang = getPrefs().uiLanguage;
        const dict = TRANSLATIONS[lang] || TRANSLATIONS.en;
        return dict[key] || TRANSLATIONS.en[key] || key;
    }

    function applyTranslations(lang) {
        const activeLang = lang || getPrefs().uiLanguage;
        document.documentElement.setAttribute('lang', activeLang);
        const dict = TRANSLATIONS[activeLang] || TRANSLATIONS.en;

        document.querySelectorAll('[data-i18n]').forEach(el => {
            const key = el.getAttribute('data-i18n');
            if (dict[key] || TRANSLATIONS.en[key]) {
                el.textContent = dict[key] || TRANSLATIONS.en[key];
            }
        });

        document.querySelectorAll('[data-i18n-placeholder]').forEach(el => {
            const key = el.getAttribute('data-i18n-placeholder');
            if (dict[key] || TRANSLATIONS.en[key]) {
                el.setAttribute('placeholder', dict[key] || TRANSLATIONS.en[key]);
            }
        });

        // Update greeting if structured
        const greetPrefix = document.getElementById('heroGreetingPrefix');
        if (greetPrefix) {
            greetPrefix.textContent = dict.hero_greeting_prefix || 'Hey';
        }

        // Sync any language dropdowns on page
        const uiSelect = document.getElementById('settingsUiLangSelect');
        if (uiSelect) uiSelect.value = activeLang;
        const topLangChip = document.getElementById('activeLangChipLabel');
        if (topLangChip) topLangChip.textContent = LANG_LABELS[activeLang] || 'English';
    }

    function savePreferences(uiLang, videoLang, silent) {
        const current = getPrefs();
        const nextUi = uiLang || current.uiLanguage;
        const nextVid = videoLang || current.videoLanguage;

        localStorage.setItem('cc_ui_lang', nextUi);
        localStorage.setItem('cc_video_lang', nextVid);
        applyTranslations(nextUi);

        // Sync dropdowns
        const vidSelect = document.getElementById('settingsVideoLangSelect');
        if (vidSelect) vidSelect.value = nextVid;

        // Persist to server session & DB
        const ctx = getContextPath();
        const body = new URLSearchParams({ uiLanguage: nextUi, videoLanguage: nextVid });
        fetch(ctx + '/PreferencesServlet', {
            method: 'POST',
            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
            body: body.toString()
        }).catch(() => {});

        window.dispatchEvent(new CustomEvent('cc:prefs-changed', {
            detail: { uiLanguage: nextUi, videoLanguage: nextVid }
        }));

        if (!silent) {
            showToast(t('settings_saved_toast'));
        }
    }

    function showToast(msg) {
        let toast = document.getElementById('ccGlobalToast');
        if (!toast) {
            toast = document.createElement('div');
            toast.id = 'ccGlobalToast';
            toast.style.cssText = [
                'position:fixed', 'bottom:24px', 'right:24px', 'z-index:99999',
                'background:linear-gradient(135deg,#0F172A,#1E293B)', 'color:#FFFFFF',
                'padding:13px 20px', 'border-radius:14px', 'font-size:13px', 'font-weight:700',
                'box-shadow:0 16px 40px rgba(15,23,42,0.28)', 'display:flex', 'align-items:center',
                'gap:10px', 'transform:translateY(20px)', 'opacity:0', 'transition:all 0.25s ease'
            ].join(';');
            document.body.appendChild(toast);
        }
        toast.innerHTML = '<i class="fa-solid fa-circle-check" style="color:#10B981;font-size:16px;"></i><span>' + msg + '</span>';
        requestAnimationFrame(() => {
            toast.style.opacity = '1';
            toast.style.transform = 'translateY(0)';
        });
        clearTimeout(toast._timer);
        toast._timer = setTimeout(() => {
            toast.style.opacity = '0';
            toast.style.transform = 'translateY(20px)';
        }, 3200);
    }

    function openSettingsModal() {
        const modal = document.getElementById('ccSettingsModalOverlay');
        if (!modal) return;
        const prefs = getPrefs();
        const uiSel = document.getElementById('settingsUiLangSelect');
        const vidSel = document.getElementById('settingsVideoLangSelect');
        if (uiSel) uiSel.value = prefs.uiLanguage;
        if (vidSel) vidSel.value = prefs.videoLanguage;
        modal.classList.add('active');
    }

    function closeSettingsModal() {
        const modal = document.getElementById('ccSettingsModalOverlay');
        if (modal) modal.classList.remove('active');
    }

    document.addEventListener('DOMContentLoaded', () => {
        applyTranslations(getPrefs().uiLanguage);

        // Hydrate from server if available
        const ctx = getContextPath();
        fetch(ctx + '/PreferencesServlet')
            .then(r => r.ok ? r.json() : null)
            .then(data => {
                if (data && data.ok) {
                    const local = getPrefs();
                    if (!localStorage.getItem('cc_ui_lang') && data.uiLanguage) {
                        localStorage.setItem('cc_ui_lang', data.uiLanguage);
                        applyTranslations(data.uiLanguage);
                    }
                    if (!localStorage.getItem('cc_video_lang') && data.videoLanguage) {
                        localStorage.setItem('cc_video_lang', data.videoLanguage);
                    }
                    const vidSel = document.getElementById('settingsVideoLangSelect');
                    if (vidSel) vidSel.value = local.videoLanguage;
                }
            })
            .catch(() => {});
    });

    window.CC_I18N = {
        TRANSLATIONS,
        getPrefs,
        t,
        applyTranslations,
        savePreferences,
        openSettingsModal,
        closeSettingsModal,
        showToast,
        getContextPath
    };
})(window, document);
