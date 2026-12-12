package com.apartment.controller;

import com.apartment.model.User;
import com.apartment.service.DataStore;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");

        String role = request.getParameter("role");
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String countryCode = request.getParameter("countryCode");

        if (countryCode == null || countryCode.trim().isEmpty()) {
            countryCode = "+91"; // India by default
        }
        countryCode = countryCode.trim();
        phone = (phone == null) ? "" : phone.trim();

        // Server-side phone check (the browser checks too): country code like +91, then exactly 10 digits
        if (!countryCode.matches("\\+[0-9]{1,4}")) {
            backToRegister(response, "cc", role, username, email, phone, countryCode);
            return;
        }
        if (!phone.matches("[0-9]{10}")) {
            backToRegister(response, "phone", role, username, email, phone, countryCode);
            return;
        }

        DataStore dataStore = DataStore.getInstance();

        // Check if username already exists
        if (dataStore.isUsernameTaken(username)) {
            backToRegister(response, "exists", role, username, email, phone, countryCode);
            return;
        }

        // Register new user (phone is stored with its country code, e.g. "+91 9876543210")
        User newUser = new User(username, password, role, email, countryCode + " " + phone);
        dataStore.getUsers().add(newUser);

        // Save updated data to apartment_data.json
        dataStore.saveToJson();

        // Success: show the message on the register page itself (no pop-up)
        response.sendRedirect("register.html?success=1");
    }

    /** Sends the person back to the register page with an error code; the page shows it next to the field. */
    private void backToRegister(HttpServletResponse response, String error, String role, String username,
                                String email, String phone, String countryCode) throws IOException {
        response.sendRedirect("register.html?error=" + error
                + "&role=" + enc(role)
                + "&username=" + enc(username)
                + "&email=" + enc(email)
                + "&cc=" + enc(countryCode)
                + "&phone=" + enc(phone));
    }

    private static String enc(String value) {
        return URLEncoder.encode(value == null ? "" : value, StandardCharsets.UTF_8);
    }
}
