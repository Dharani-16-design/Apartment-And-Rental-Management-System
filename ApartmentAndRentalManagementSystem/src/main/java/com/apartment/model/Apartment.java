package com.apartment.model;

public class Apartment {
    private String id;
    private String ownerUsername;
    private String area;
    private double rentAmount;
    private int units;
    private String parkingType;
    private String category; // "Family", "Bachelor", or "Women-only"
    private String status;   // "AVAILABLE" or "OCCUPIED"

    // Empty Constructor
    public Apartment() {}

    // Parameterized Constructor
    public Apartment(String id, String ownerUsername, String area, double rentAmount, int units, String parkingType, String category) {
        this.id = id;
        this.ownerUsername = ownerUsername;
        this.area = area;
        this.rentAmount = rentAmount;
        this.units = units;
        this.parkingType = parkingType;
        this.category = category;
        this.status = "AVAILABLE";
    }

    // Getters and Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }

    public String getOwnerUsername() { return ownerUsername; }
    public void setOwnerUsername(String ownerUsername) { this.ownerUsername = ownerUsername; }

    public String getArea() { return area; }
    public void setArea(String area) { this.area = area; }

    public double getRentAmount() { return rentAmount; }
    public void setRentAmount(double rentAmount) { this.rentAmount = rentAmount; }

    public int getUnits() { return units; }
    public void setUnits(int units) { this.units = units; }

    public String getParkingType() { return parkingType; }
    public void setParkingType(String parkingType) { this.parkingType = parkingType; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
   }