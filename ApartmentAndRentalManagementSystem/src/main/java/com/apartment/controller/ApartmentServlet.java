package com.apartment.controller;

import com.apartment.model.Apartment;
import com.apartment.model.User;
import com.apartment.service.DataStore;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.UUID;

@WebServlet("/ApartmentServlet")
public class ApartmentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        User loggedUser = (session != null) ? (User) session.getAttribute("user") : null;

        // Security check: ensure user is logged in as OWNER
        if (loggedUser == null || !"OWNER".equalsIgnoreCase(loggedUser.getRole())) {
            response.sendRedirect("login.html");
            return;
        }

        try {
            String area = request.getParameter("area");
            double rentAmount = Double.parseDouble(request.getParameter("rentAmount"));
            int units = Integer.parseInt(request.getParameter("units"));
            String parkingType = request.getParameter("parkingType");
            String category = request.getParameter("category");

            // Generate unique ID for apartment
            String apartmentId = "APT-" + UUID.randomUUID().toString().substring(0, 5).toUpperCase();

            Apartment newApartment = new Apartment(
                apartmentId, 
                loggedUser.getUsername(), 
                area, 
                rentAmount, 
                units, 
                parkingType, 
                category
            );

            // Store in central DataStore & persist to JSON
            DataStore dataStore = DataStore.getInstance();
            dataStore.getApartments().add(newApartment);
            dataStore.saveToJson();

            out.println("<script>");
            out.println("alert('Apartment listing added successfully!');");
            out.println("window.location.href='owner_dashboard.jsp';");
            out.println("</script>");

        } catch (Exception e) {
            out.println("<script>");
            out.println("alert('Invalid input! Please check form values.');");
            out.println("window.location.href='owner_dashboard.jsp';");
            out.println("</script>");
        }
    }
}