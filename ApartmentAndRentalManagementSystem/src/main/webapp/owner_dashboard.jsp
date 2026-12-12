<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.apartment.model.User" %>
<%@ page import="com.apartment.model.Apartment" %>
<%@ page import="com.apartment.model.Booking" %>
<%@ page import="com.apartment.service.DataStore" %>
<%@ page import="java.util.List" %>

<%
    User loggedUser = (User) session.getAttribute("user");
    if (loggedUser == null || !"OWNER".equalsIgnoreCase(loggedUser.getRole())) {
        response.sendRedirect("login.html");
        return;
    }
    DataStore dataStore = DataStore.getInstance();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Owner Dashboard</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        body { display: block; padding: 30px; min-height: auto; }
        .container { max-width: 1000px; margin: 0 auto; background: white; padding: 25px; border-radius: 12px; box-shadow: 0 10px 25px rgba(0,0,0,0.1); }
        .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #e5e7eb; padding-bottom: 15px; margin-bottom: 20px; }
        .section-card { background: #f9fafb; border: 1px solid #e5e7eb; border-radius: 8px; padding: 20px; margin-bottom: 25px; }
        .grid-form { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 15px; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { border: 1px solid #e5e7eb; padding: 10px; text-align: left; font-size: 0.9rem; }
        th { background: #4f46e5; color: white; }
        .logout-btn { background: #ef4444; width: auto; padding: 8px 16px; text-decoration: none; color: white; border-radius: 6px; font-weight: 600; }
        .btn-small { padding: 5px 10px; font-size: 0.8rem; width: auto; cursor: pointer; color: white; border: none; border-radius: 4px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>Owner Dashboard</h2>
            <div>
                <span>Welcome, <strong><%= loggedUser.getUsername() %></strong>!</span> |
                <a href="login.html" class="logout-btn">Logout</a>
            </div>
        </div>

        <!-- Section 1: Add Apartment Form -->
        <div class="section-card">
            <h3>Add New Apartment</h3>
            <form action="ApartmentServlet" method="POST" class="grid-form">
                <div>
                    <label>Area / Location</label>
                    <input type="text" name="area" required>
                </div>
                <div>
                    <label>Rent Amount (Rs)</label>
                    <input type="number" step="0.01" name="rentAmount" required>
                </div>
                <div>
                    <label>Number of Units</label>
                    <input type="number" name="units" required>
                </div>
                <div>
                    <label>Parking Type</label>
                    <select name="parkingType">
                        <option value="Covered">Covered</option>
                        <option value="Open">Open</option>
                        <option value="None">None</option>
                    </select>
                </div>
                <div>
                    <label>Tenant Category</label>
                    <select name="category">
                        <option value="Family">Family</option>
                        <option value="Bachelor">Bachelor</option>
                        <option value="Women-only">Women-only</option>
                    </select>
                </div>
                <div style="grid-column: 1 / -1;">
                    <button type="submit" class="btn">Post Apartment Listing</button>
                </div>
            </form>
        </div>

        <!-- Section 2: Listed Apartments -->
        <div class="section-card">
            <h3>My Apartments</h3>
            <table>
                <thead>
                    <tr>
                        <th>Apartment ID</th>
                        <th>Area</th>
                        <th>Rent</th>
                        <th>Units</th>
                        <th>Parking</th>
                        <th>Category</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        List<Apartment> apartments = dataStore.getApartments();
                        boolean foundApt = false;
                        for (Apartment apt : apartments) {
                            if (apt.getOwnerUsername().equals(loggedUser.getUsername())) {
                                foundApt = true;
                    %>
                    <tr>
                        <td><%= apt.getId() %></td>
                        <td><%= apt.getArea() %></td>
                        <td>Rs <%= apt.getRentAmount() %></td>
                        <td><%= apt.getUnits() %></td>
                        <td><%= apt.getParkingType() %></td>
                        <td><%= apt.getCategory() %></td>
                        <td><%= apt.getStatus() %></td>
                    </tr>
                    <%      }
                        }
                        if (!foundApt) {
                    %>
                    <tr><td colspan="7">No apartments listed yet.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>

        <!-- Section 3: Booking Requests & Actions -->
        <div class="section-card">
            <h3>Booking & Visit Requests</h3>
            <table>
                <thead>
                    <tr>
                        <th>Booking ID</th>
                        <th>Apartment ID</th>
                        <th>Tenant</th>
                        <th>Visit Date & Time</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        List<Booking> bookings = dataStore.getBookings();
                        boolean foundBk = false;
                        for (Booking bk : bookings) {
                            if (bk.getOwnerUsername().equals(loggedUser.getUsername())) {
                                foundBk = true;
                    %>
                    <tr>
                        <td><%= bk.getBookingId() %></td>
                        <td><%= bk.getApartmentId() %></td>
                        <td><%= bk.getTenantUsername() %></td>
                        <td><%= bk.getVisitDate() %></td>
                        <td><strong><%= bk.getStatus() %></strong></td>
                        <td>
                            <% if ("PENDING".equalsIgnoreCase(bk.getStatus())) { %>
                                <form action="BookingActionServlet" method="POST" style="display: inline-block;">
                                    <input type="hidden" name="bookingId" value="<%= bk.getBookingId() %>">
                                    <input type="hidden" name="action" value="CONFIRMED">
                                    <button type="submit" class="btn-small" style="background: #10b981;">Accept</button>
                                </form>
                                <form action="BookingActionServlet" method="POST" style="display: inline-block;">
                                    <input type="hidden" name="bookingId" value="<%= bk.getBookingId() %>">
                                    <input type="hidden" name="action" value="CANCELLED">
                                    <button type="submit" class="btn-small" style="background: #ef4444;">Reject</button>
                                </form>
                            <% } else { %>
                                <span style="color: #6b7280; font-size: 0.85rem;">Completed</span>
                            <% } %>
                        </td>
                    </tr>
                    <%      }
                        }
                        if (!foundBk) {
                    %>
                    <tr><td colspan="6">No booking requests found.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>