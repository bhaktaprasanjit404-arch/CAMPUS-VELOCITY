<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!-- Global Settings, Language Switcher & Logout Modal -->
<div class="modal-overlay" id="ccSettingsModalOverlay">
    <div class="modal-card-dialog" style="max-width: 620px;">
        <div class="modal-card-header">
            <h3>
                <i class="fa-solid fa-sliders" style="color: #FF385C;"></i>
                <span data-i18n="settings_title">Settings &amp; Language Preferences</span>
            </h3>
            <button type="button" class="btn-modal-close-icon" onclick="window.CC_I18N.closeSettingsModal()">&times;</button>
        </div>

        <div class="modal-card-body">
            <p style="font-size: 12.5px; color: #64748B; margin-bottom: 16px;" data-i18n="settings_sub">
                Customize your dashboard interface language, preferred video lecture language, and account session.
            </p>

            <div class="settings-card-grid">
                <div class="settings-option-box">
                    <label for="settingsUiLangSelect">
                        <i class="fa-solid fa-globe" style="color: #FF385C;"></i>
                        <span data-i18n="settings_ui_lang">Dashboard Interface Language</span>
                    </label>
                    <select id="settingsUiLangSelect" class="modal-form-input">
                        <option value="en">English (Default)</option>
                        <option value="bn">বাংলা (Bengali)</option>
                        <option value="hi">हिन्दी (Hindi)</option>
                        <option value="ta">தமிழ் (Tamil)</option>
                        <option value="es">Español (Spanish)</option>
                    </select>
                    <small data-i18n="settings_ui_hint">
                        Instantly translates all menus, cards, buttons, and labels across your entire workspace.
                    </small>
                </div>

                <div class="settings-option-box">
                    <label for="settingsVideoLangSelect">
                        <i class="fa-solid fa-film" style="color: #14B8A6;"></i>
                        <span data-i18n="settings_video_lang">Preferred Video Language</span>
                    </label>
                    <select id="settingsVideoLangSelect" class="modal-form-input">
                        <option value="All">All Languages (130+ Videos)</option>
                        <option value="English">English</option>
                        <option value="Bengali">বাংলা (Bengali)</option>
                        <option value="Hindi">हिन्दी (Hindi)</option>
                        <option value="Tamil">தமிழ் (Tamil)</option>
                        <option value="Spanish">Español (Spanish)</option>
                    </select>
                    <small data-i18n="settings_video_hint">
                        Automatically shifts video recommendations and the Learning Videos library to your chosen language.
                    </small>
                </div>
            </div>

            <div class="settings-option-box" style="margin-top: 16px; display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 12px;">
                <div>
                    <strong style="font-size: 13px; color: #0F172A; display: block;" data-i18n="settings_account_section">Account &amp; Session</strong>
                    <a href="${pageContext.request.contextPath}/user/profile.jsp" style="font-size: 12px; color: #FF385C; font-weight: 700; text-decoration: none;">
                        Edit Profile &amp; Password &rarr;
                    </a>
                </div>
                <a href="${pageContext.request.contextPath}/LogoutServlet" class="btn-logout-danger">
                    <i class="fa-solid fa-arrow-right-from-bracket"></i>
                    <span data-i18n="btn_logout_now">Logout from Account</span>
                </a>
            </div>
        </div>

        <div class="modal-card-footer">
            <button type="button" class="btn-modal-secondary" onclick="window.CC_I18N.closeSettingsModal()">Close</button>
            <button type="button" class="btn-modal-primary" onclick="window.CC_I18N.savePreferences(document.getElementById('settingsUiLangSelect').value, document.getElementById('settingsVideoLangSelect').value); window.CC_I18N.closeSettingsModal();">
                <i class="fa-solid fa-check"></i>
                <span data-i18n="settings_save">Save Preferences</span>
            </button>
        </div>
    </div>
</div>

<script>
    window.CC_CTX = '${pageContext.request.contextPath}';
    document.addEventListener('DOMContentLoaded', () => {
        const mobileBtn = document.getElementById('mobileMenuBtn');
        const sidebar = document.getElementById('studentSidebar');
        const backdrop = document.getElementById('sidebarBackdrop');
        if (mobileBtn && sidebar && backdrop) {
            mobileBtn.addEventListener('click', () => {
                sidebar.classList.toggle('open');
                backdrop.classList.toggle('active');
            });
            backdrop.addEventListener('click', () => {
                sidebar.classList.remove('open');
                backdrop.classList.remove('active');
            });
        }
        const fsBtn = document.getElementById('fullscreenToggleBtn');
        if (fsBtn) {
            fsBtn.addEventListener('click', () => {
                if (!document.fullscreenElement) {
                    document.documentElement.requestFullscreen().catch(() => {});
                } else if (document.exitFullscreen) {
                    document.exitFullscreen().catch(() => {});
                }
            });
        }
        const settingsOverlay = document.getElementById('ccSettingsModalOverlay');
        if (settingsOverlay) {
            settingsOverlay.addEventListener('click', (e) => {
                if (e.target === settingsOverlay) window.CC_I18N.closeSettingsModal();
            });
        }
    });
</script>
<script src="${pageContext.request.contextPath}/js/app-i18n.js"></script>
