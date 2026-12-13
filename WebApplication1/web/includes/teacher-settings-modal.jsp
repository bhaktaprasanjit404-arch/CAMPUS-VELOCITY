<%@ page contentType="text/html;charset=UTF-8" %>
<!-- Teacher Settings & Language Switcher Modal -->
<div class="t-modal-overlay" id="ccSettingsModalOverlay">
    <div class="t-modal-card">
        <div class="t-modal-head">
            <h3 style="font-size:17px;font-weight:800;color:#111827;display:flex;align-items:center;gap:8px;">
                <i class="fa-solid fa-sliders" style="color:#3157e8;"></i>
                <span data-i18n="settings_title">Settings &amp; Language Preferences</span>
            </h3>
            <button type="button" onclick="window.CC_I18N.closeSettingsModal()" style="background:none;border:none;font-size:22px;cursor:pointer;color:#64748B;">&times;</button>
        </div>

        <div class="t-modal-body">
            <p style="font-size:12.5px;color:#64748B;margin-bottom:16px;" data-i18n="settings_sub">
                Customize your dashboard interface language, preferred video lecture language, and account session.
            </p>

            <div style="display:grid;grid-template-columns:1fr 1fr;gap:14px;">
                <div style="background:#F8FAFC;border:1px solid #E8EBF2;border-radius:14px;padding:14px;">
                    <label for="settingsUiLangSelect" class="studio-label">
                        <i class="fa-solid fa-globe" style="color:#3157e8;"></i>
                        <span data-i18n="settings_ui_lang">Dashboard Interface Language</span>
                    </label>
                    <select id="settingsUiLangSelect" class="studio-input">
                        <option value="en">English (Default)</option>
                        <option value="bn">বাংলা (Bengali)</option>
                        <option value="hi">हिन्दी (Hindi)</option>
                        <option value="ta">தமிழ் (Tamil)</option>
                        <option value="es">Español (Spanish)</option>
                    </select>
                </div>

                <div style="background:#F8FAFC;border:1px solid #E8EBF2;border-radius:14px;padding:14px;">
                    <label for="settingsVideoLangSelect" class="studio-label">
                        <i class="fa-solid fa-video" style="color:#16a36a;"></i>
                        <span>Default Teaching Video Language</span>
                    </label>
                    <select id="settingsVideoLangSelect" class="studio-input">
                        <option value="English">English</option>
                        <option value="Bengali">বাংলা (Bengali)</option>
                        <option value="Hindi">हिन्दी (Hindi)</option>
                        <option value="Tamil">தமிழ் (Tamil)</option>
                        <option value="Spanish">Español (Spanish)</option>
                    </select>
                </div>
            </div>

            <div style="margin-top:16px;padding:14px;background:#F8FAFC;border:1px solid #E8EBF2;border-radius:14px;display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:10px;">
                <span style="font-size:13px;font-weight:700;color:#111827;" data-i18n="settings_account_section">Account &amp; Session</span>
                <a href="${pageContext.request.contextPath}/LogoutServlet" class="studio-btn danger" style="text-decoration:none;padding:8px 14px;">
                    <i class="fa-solid fa-right-from-bracket"></i>
                    <span data-i18n="btn_logout_now">Logout from Account</span>
                </a>
            </div>
        </div>

        <div class="t-modal-foot">
            <button type="button" class="studio-btn ghost" onclick="window.CC_I18N.closeSettingsModal()">Close</button>
            <button type="button" class="studio-btn primary" onclick="window.CC_I18N.savePreferences(document.getElementById('settingsUiLangSelect').value, document.getElementById('settingsVideoLangSelect').value); window.CC_I18N.closeSettingsModal();">
                <i class="fa-solid fa-check"></i>
                <span data-i18n="settings_save">Save Preferences</span>
            </button>
        </div>
    </div>
</div>

<script>
    window.CC_CTX = '${pageContext.request.contextPath}';
    document.addEventListener('DOMContentLoaded', () => {
        const overlay = document.getElementById('ccSettingsModalOverlay');
        if (overlay) {
            overlay.addEventListener('click', (e) => {
                if (e.target === overlay) window.CC_I18N.closeSettingsModal();
            });
        }
    });
</script>
<script src="${pageContext.request.contextPath}/js/app-i18n.js"></script>
