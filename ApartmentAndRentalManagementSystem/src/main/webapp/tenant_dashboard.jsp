<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.apartment.model.User" %>
<%@ page import="com.apartment.model.Apartment" %>
<%@ page import="com.apartment.model.Booking" %>
<%@ page import="com.apartment.service.DataStore" %>
<%@ page import="java.util.List" %>

<%!
    // Helpers for the map & contact window
    private static String attr(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }
    private static String ownerPhone(DataStore ds, String ownerUsername) {
        for (User u : ds.getUsers()) {
            if (u.getUsername().equalsIgnoreCase(ownerUsername)) return u.getPhone() == null ? "" : u.getPhone();
        }
        return "";
    }
    private static String areaOf(DataStore ds, String apartmentId) {
        for (Apartment a : ds.getApartments()) {
            if (a.getId().equals(apartmentId)) return a.getArea() == null ? "" : a.getArea();
        }
        return "";
    }
%>

<%
    User loggedUser = (User) session.getAttribute("user");
    if (loggedUser == null || !"TENANT".equalsIgnoreCase(loggedUser.getRole())) {
        response.sendRedirect("login.html");
        return;
    }
    DataStore dataStore = DataStore.getInstance();
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Tenant Dashboard</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        body { display: block; padding: 30px; min-height: auto; }
        .container { max-width: 1000px; margin: 0 auto; background: white; padding: 25px; border-radius: 12px; box-shadow: 0 10px 25px rgba(0,0,0,0.1); }
        .header { display: flex; justify-content: space-between; align-items: center; border-bottom: 2px solid #e5e7eb; padding-bottom: 15px; margin-bottom: 20px; }
        .section-card { background: #f9fafb; border: 1px solid #e5e7eb; border-radius: 8px; padding: 20px; margin-bottom: 25px; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { border: 1px solid #e5e7eb; padding: 10px; text-align: left; font-size: 0.9rem; }
        th { background: #4f46e5; color: white; }
        .logout-btn { background: #ef4444; width: auto; padding: 8px 16px; text-decoration: none; color: white; border-radius: 6px; font-weight: 600; }
        .btn-small { padding: 6px 12px; font-size: 0.85rem; width: auto; margin: 0; }
        .date-input { width: auto; padding: 5px; display: inline-block; }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>Tenant Dashboard</h2>
            <div>
                <span>Welcome, <strong><%= loggedUser.getUsername() %></strong>!</span> |
                <a href="login.html" class="logout-btn">Logout</a>
            </div>
        </div>

        <!-- Section 1: Browse Available Apartments -->
        <div class="section-card">
            <h3>Available Apartments for Rent</h3>
            <table>
                <thead>
                    <tr>
                        <th>Apartment ID</th>
                        <th>Owner</th>
                        <th>Area</th>
                        <th>Rent</th>
                        <th>Parking</th>
                        <th>Category</th>
                        <th>Map &amp; Contact</th>
                        <th>Request Visit Slot</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        List<Apartment> apartments = dataStore.getApartments();
                        boolean foundApt = false;
                        for (Apartment apt : apartments) {
                            if ("AVAILABLE".equalsIgnoreCase(apt.getStatus())) {
                                foundApt = true;
                    %>
                    <tr>
                        <td><%= apt.getId() %></td>
                        <td><%= apt.getOwnerUsername() %></td>
                        <td><%= apt.getArea() %></td>
                        <td>Rs <%= apt.getRentAmount() %></td>
                        <td><%= apt.getParkingType() %></td>
                        <td><%= apt.getCategory() %></td>
                        <td>
                            <button type="button" class="btn-small btn-map"
                                    data-apt="<%= attr(apt.getId()) %>"
                                    data-area="<%= attr(apt.getArea()) %>"
                                    data-owner="<%= attr(apt.getOwnerUsername()) %>"
                                    data-phone="<%= attr(ownerPhone(dataStore, apt.getOwnerUsername())) %>">Map &amp; Call</button>
                        </td>
                        <td>
                            <form action="BookingServlet" method="POST" style="display: flex; gap: 5px; align-items: center; flex-wrap: wrap;">
                                <input type="hidden" name="apartmentId" value="<%= apt.getId() %>">
                                <input type="hidden" name="ownerUsername" value="<%= apt.getOwnerUsername() %>">
                                <label style="font-size: 0.8rem;">Date:</label>
                                <input type="date" name="visitDate" class="date-input" required>
                                <label style="font-size: 0.8rem;">Time:</label>
                                <input type="time" name="visitTime" class="date-input" required>
                                <button type="submit" class="btn btn-small">Book Visit</button>
                            </form>
                        </td>
                    </tr>
                    <%      }
                        }
                        if (!foundApt) {
                    %>
                    <tr><td colspan="8">No available apartments listed yet.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>

        <!-- Section 2: My Bookings -->
        <div class="section-card">
            <h3>My Visit & Booking Requests</h3>
            <table>
                <thead>
                    <tr>
                        <th>Booking ID</th>
                        <th>Apartment ID</th>
                        <th>Owner</th>
                        <th>Visit Date & Time</th>
                        <th>Status</th>
                        <th>Map &amp; Contact</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        List<Booking> bookings = dataStore.getBookings();
                        boolean foundBk = false;
                        for (Booking bk : bookings) {
                            if (bk.getTenantUsername().equals(loggedUser.getUsername())) {
                                foundBk = true;
                    %>
                    <tr>
                        <td><%= bk.getBookingId() %></td>
                        <td><%= bk.getApartmentId() %></td>
                        <td><%= bk.getOwnerUsername() %></td>
                        <td><%= bk.getVisitDate() %></td>
                        <td><strong><%= bk.getStatus() %></strong></td>
                        <td>
                            <button type="button" class="btn-small btn-map"
                                    data-apt="<%= attr(bk.getApartmentId()) %>"
                                    data-area="<%= attr(areaOf(dataStore, bk.getApartmentId())) %>"
                                    data-owner="<%= attr(bk.getOwnerUsername()) %>"
                                    data-phone="<%= attr(ownerPhone(dataStore, bk.getOwnerUsername())) %>">Map &amp; Call</button>
                        </td>
                    </tr>
                    <%      }
                        }
                        if (!foundBk) {
                    %>
                    <tr><td colspan="6">No active bookings placed yet.</td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

    <!-- Map and owner contact window -->
    <div class="modal" id="mapModal" role="dialog" aria-modal="true" aria-labelledby="mapTitle" hidden>
        <div class="modal-backdrop" data-close></div>
        <div class="modal-box">
            <button type="button" class="modal-close" data-close aria-label="Close">&times;</button>
            <h3 id="mapTitle">Visit location</h3>
            <p class="modal-sub" id="mapSub"></p>
            <div class="map-layout">
                <div class="map-frame">
                    <iframe id="mapFrame" title="Map of the apartment location" loading="lazy"
                            referrerpolicy="no-referrer-when-downgrade" allowfullscreen></iframe>
                    <div class="map-fallback">
                        <div class="pin"><strong id="mFallbackArea"></strong><br>
                            <small>The map needs an internet connection.</small></div>
                    </div>
                </div>
                <div class="contact">
                    <p class="label">Owner</p>
                    <p class="value" id="mOwner"></p>
                    <p class="label">Phone</p>
                    <p class="phone"><a id="mPhoneLink"><span id="mPhoneText"></span></a></p>
                    <a id="mCall" class="act primary">Call owner</a>
                    <a id="mWa" class="act ghost" target="_blank" rel="noopener">Message on WhatsApp</a>
                    <a id="mDir" class="act ghost" target="_blank" rel="noopener">Get directions</a>
                    <a id="mOpen" class="act ghost" target="_blank" rel="noopener">Open in Google Maps</a>
                </div>
            </div>
        </div>
    </div>
    <script src="js/map.js"></script>
</body>
</html>