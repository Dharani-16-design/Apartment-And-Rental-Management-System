package com.apartment.controller;

import com.apartment.model.User;
import com.apartment.service.DataStore;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");

        String role = request.getParameter("role");
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        DataStore dataStore = DataStore.getInstance();
        User authenticatedUser = dataStore.authenticate(username, password, role);

        if (authenticatedUser != null) {
            // Create HttpSession and save logged-in user details
            HttpSession session = request.getSession();
            session.setAttribute("user", authenticatedUser);

            // Redirect based on user role
            if ("ADMIN".equalsIgnoreCase(role)) {
                response.sendRedirect("admin_dashboard.jsp");
            } else if ("OWNER".equalsIgnoreCase(role)) {
                response.sendRedirect("owner_dashboard.jsp");
            } else if ("TENANT".equalsIgnoreCase(role)) {
                response.sendRedirect("tenant_dashboard.jsp");
            }
        } else {
            // Authentication failure: go back to the login page, which shows the error inside the page (no pop-up).
            // The password is never sent back; role and username are returned so the form stays filled in.
            response.sendRedirect("login.html?error=invalid"
                    + "&role=" + enc(role)
                    + "&username=" + enc(username));
        }
    }

    private static String enc(String value) {
        return URLEncoder.encode(value == null ? "" : value, StandardCharsets.UTF_8);
    }
}
