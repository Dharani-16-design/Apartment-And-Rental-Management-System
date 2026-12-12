package com.apartment.model;

public class Booking {
    private String bookingId;
    private String apartmentId;
    private String tenantUsername;
    private String ownerUsername;
    private String visitDate;
    private String status; // "PENDING", "CONFIRMED", "CANCELLED", or "PAID"

    // Empty Constructor
    public Booking() {}

    // Parameterized Constructor
    public Booking(String bookingId, String apartmentId, String tenantUsername, String ownerUsername, String visitDate) {
        this.bookingId = bookingId;
        this.apartmentId = apartmentId;
        this.tenantUsername = tenantUsername;
        this.ownerUsername = ownerUsername;
        this.visitDate = visitDate;
        this.status = "PENDING";
    }

    // Getters and Setters
    public String getBookingId() { return bookingId; }
    public void setBookingId(String bookingId) { this.bookingId = bookingId; }

    public String getApartmentId() { return apartmentId; }
    public void setApartmentId(String apartmentId) { this.apartmentId = apartmentId; }

    public String getTenantUsername() { return tenantUsername; }
    public void setTenantUsername(String tenantUsername) { this.tenantUsername = tenantUsername; }

    public String getOwnerUsername() { return ownerUsername; }
    public void setOwnerUsername(String ownerUsername) { this.ownerUsername = ownerUsername; }

    public String getVisitDate() { return visitDate; }
    public void setVisitDate(String visitDate) { this.visitDate = visitDate; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}