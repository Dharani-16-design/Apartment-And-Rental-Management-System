package com.apartment.controller;

import com.apartment.model.Booking;
import com.apartment.service.DataStore;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/BookingActionServlet")
public class BookingActionServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String bookingId = request.getParameter("bookingId");
        String action = request.getParameter("action");

        DataStore dataStore = DataStore.getInstance();
        for (Booking bk : dataStore.getBookings()) {
            if (bk.getBookingId().equals(bookingId)) {
                bk.setStatus(action); // Sets status to CONFIRMED or CANCELLED
                dataStore.saveToJson(); // Persists status change to apartment_data.json
                break;
            }
        }

        response.sendRedirect("owner_dashboard.jsp");
    }
}

