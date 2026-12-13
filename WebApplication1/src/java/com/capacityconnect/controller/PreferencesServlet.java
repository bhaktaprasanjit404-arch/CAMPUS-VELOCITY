package com.capacityconnect.controller;

import com.capacityconnect.dao.VideoDAO;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.Map;

/**
 * Persists Student & Teacher UI Language and Video Content Language preferences
 * in both HTTP Session and MySQL user_preferences.
 */
@WebServlet("/PreferencesServlet")
public class PreferencesServlet extends HttpServlet {

    private VideoDAO videoDAO;

    @Override
    public void init() {
        videoDAO = new VideoDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(true);
        int userId = session.getAttribute("userId") instanceof Integer ? (Integer) session.getAttribute("userId") : 1;

        Map<String, String> prefs = videoDAO.getPreferences(userId);
        if (session.getAttribute("uiLanguage") != null) {
            prefs.put("uiLanguage", String.valueOf(session.getAttribute("uiLanguage")));
        }
        if (session.getAttribute("videoLanguage") != null) {
            prefs.put("videoLanguage", String.valueOf(session.getAttribute("videoLanguage")));
        }

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        out.print("{\"ok\":true,\"uiLanguage\":\"" + escape(prefs.get("uiLanguage"))
                + "\",\"videoLanguage\":\"" + escape(prefs.get("videoLanguage")) + "\"}");
        out.flush();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(true);
        int userId = session.getAttribute("userId") instanceof Integer ? (Integer) session.getAttribute("userId") : 1;

        String uiLang = request.getParameter("uiLanguage");
        String vidLang = request.getParameter("videoLanguage");

        if (uiLang == null || uiLang.trim().isEmpty()) {
            uiLang = session.getAttribute("uiLanguage") != null ? String.valueOf(session.getAttribute("uiLanguage")) : "en";
        }
        if (vidLang == null || vidLang.trim().isEmpty()) {
            vidLang = session.getAttribute("videoLanguage") != null ? String.valueOf(session.getAttribute("videoLanguage")) : "All";
        }

        session.setAttribute("uiLanguage", uiLang.trim());
        session.setAttribute("videoLanguage", vidLang.trim());
        videoDAO.savePreferences(userId, uiLang.trim(), vidLang.trim());

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();
        out.print("{\"ok\":true,\"uiLanguage\":\"" + escape(uiLang.trim())
                + "\",\"videoLanguage\":\"" + escape(vidLang.trim()) + "\"}");
        out.flush();
    }

    private String escape(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
