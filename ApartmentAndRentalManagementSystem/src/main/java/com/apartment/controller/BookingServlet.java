package com.apartment.controller;

import com.apartment.model.Booking;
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

@WebServlet("/BookingServlet")
public class BookingServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        User loggedUser = (session != null) ? (User) session.getAttribute("user") : null;

        if (loggedUser == null || !"TENANT".equalsIgnoreCase(loggedUser.getRole())) {
            response.sendRedirect("login.html");
            return;
        }

        try {
            String apartmentId = request.getParameter("apartmentId");
            String ownerUsername = request.getParameter("ownerUsername");
            String visitDate = request.getParameter("visitDate");
            String visitTime = request.getParameter("visitTime");

            // Combine Date and Time into a single string
            String fullVisitSlot = visitDate + " at " + visitTime;

            String bookingId = "BK-" + UUID.randomUUID().toString().substring(0, 5).toUpperCase();

            Booking newBooking = new Booking(
                bookingId, 
                apartmentId, 
                loggedUser.getUsername(), 
                ownerUsername, 
                fullVisitSlot
            );

            // Add booking and save to apartment_data.json
            DataStore dataStore = DataStore.getInstance();
            dataStore.getBookings().add(newBooking);
            dataStore.saveToJson();

            out.println("<script>");
            out.println("alert('Visit request submitted successfully for " + fullVisitSlot + "!');");
            out.println("window.location.href='tenant_dashboard.jsp';");
            out.println("</script>");

        } catch (Exception e) {
            out.println("<script>");
            out.println("alert('Error submitting request. Please try again.');");
            out.println("window.location.href='tenant_dashboard.jsp';");
            out.println("</script>");
        }
    }
}