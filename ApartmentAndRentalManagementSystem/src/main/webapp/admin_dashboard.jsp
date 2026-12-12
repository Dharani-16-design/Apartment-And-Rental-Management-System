<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.apartment.model.User" %>
<%@ page import="com.apartment.model.Apartment" %>
<%@ page import="com.apartment.model.Booking" %>
<%@ page import="com.apartment.service.DataStore" %>
<%@ page import="java.util.List" %>

<%
    User loggedUser = (User) session.getAttribute("user");
    if (loggedUser == null || !"ADMIN".equalsIgnoreCase(loggedUser.getRole())) {
        response.sendRedirect("login.html");
        return;
    }
    DataStore dataStore = DataStore.getInstance();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        body { display: block; padding: 30px; min-height: auto; }
        .container { max-width: 1100px; margin: 0 auto; background: white; padding: 25px; border-radius: 12px; box-shadow: 0 10px 25px rgba(0,0,0,0.1); }
        .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #e5e7eb; padding-bottom: 15px; margin-bottom: 20px; }
        .stats-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 15px; margin-bottom: 25px; }
        .stat-card { background: #4f46e5; color: white; padding: 20px; border-radius: 8px; text-align: center; }
        .stat-card h3 { margin: 0 0 5px 0; font-size: 2rem; }
        .stat-card p { margin: 0; font-size: 0.9rem; opacity: 0.9; }
        .section-card { background: #f9fafb; border: 1px solid #e5e7eb; border-radius: 8px; padding: 20px; margin-bottom: 25px; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { border: 1px solid #e5e7eb; padding: 10px; text-align: left; font-size: 0.9rem; }
        th { background: #4f46e5; color: white; }
        .logout-btn { background: #ef4444; width: auto; padding: 8px 16px; text-decoration: none; color: white; border-radius: 6px; font-weight: 600; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>Admin System Overview</h2>
            <div>
                <span>Logged in as: <strong><%= loggedUser.getUsername() %></strong></span> |
                <a href="login.html" class="logout-btn">Logout</a>
            </div>
        </div>

        <!-- Summary Cards -->
        <div class="stats-grid">
            <div class="stat-card">
                <h3><%= dataStore.getUsers().size() %></h3>
                <p>Total Registered Users</p>
            </div>
            <div class="stat-card" style="background: #06b6d4;">
                <h3><%= dataStore.getApartments().size() %></h3>
                <p>Total Apartment Listings</p>
            </div>
            <div class="stat-card" style="background: #10b981;">
                <h3><%= dataStore.getBookings().size() %></h3>
                <p>Total Booking Requests</p>
            </div>
        </div>

        <!-- Registered Users Table -->
        <div class="section-card">
            <h3>Registered Users</h3>
            <table>
                <thead>
                    <tr>
                        <th>Username</th>
                        <th>Role</th>
                        <th>Email</th>
                        <th>Phone</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        List<User> users = dataStore.getUsers();
                        for (User u : users) {
                    %>
                    <tr>
                        <td><%= u.getUsername() %></td>
                        <td><strong><%= u.getRole() %></strong></td>
                        <td><%= u.getEmail() %></td>
                        <td><%= u.getPhone() %></td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>

        <!-- All Apartments Table -->
        <div class="section-card">
            <h3>All Apartment Listings</h3>
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Owner</th>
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
                        if (apartments.isEmpty()) {
                    %>
                    <tr><td colspan="8">No apartments registered in the system yet.</td></tr>
                    <%  } else {
                            for (Apartment apt : apartments) {
                    %>
                    <tr>
                        <td><%= apt.getId() %></td>
                        <td><%= apt.getOwnerUsername() %></td>
                        <td><%= apt.getArea() %></td>
                        <td>Rs <%= apt.getRentAmount() %></td>
                        <td><%= apt.getUnits() %></td>
                        <td><%= apt.getParkingType() %></td>
                        <td><%= apt.getCategory() %></td>
                        <td><%= apt.getStatus() %></td>
                    </tr>
                    <%      }
                        }
                    %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>