package com.apartment.service;

import com.apartment.model.Apartment;
import com.apartment.model.Booking;
import com.apartment.model.User;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;

import java.io.File;
import java.io.FileReader;
import java.io.FileWriter;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

public class DataStore {
    private static DataStore instance;

    private List<User> users = new ArrayList<>();
    private List<Apartment> apartments = new ArrayList<>();
    private List<Booking> bookings = new ArrayList<>();

    // File path where JSON will be saved on your computer
    private static final String FILE_PATH = System.getProperty("user.home") + File.separator + "apartment_data.json";
    private static final Gson gson = new GsonBuilder().setPrettyPrinting().create();

    // DTO class used specifically for Gson serialization/deserialization
    private static class DataContainer {
        List<User> users;
        List<Apartment> apartments;
        List<Booking> bookings;

        DataContainer(List<User> users, List<Apartment> apartments, List<Booking> bookings) {
            this.users = users;
            this.apartments = apartments;
            this.bookings = bookings;
        }
    }

    private DataStore() {
        loadFromJson();
    }

    public static synchronized DataStore getInstance() {
        if (instance == null) {
            instance = new DataStore();
        }
        return instance;
    }

    public List<User> getUsers() { 
        return users; 
    }

    public List<Apartment> getApartments() { 
        return apartments; 
    }

    public List<Booking> getBookings() { 
        return bookings; 
    }

    // Authenticate user by username, password, and role
    public User authenticate(String username, String password, String role) {
        for (User u : users) {
            if (u.getUsername().equals(username) 
                    && u.getPassword().equals(password) 
                    && u.getRole().equalsIgnoreCase(role)) {
                return u;
            }
        }
        return null;
    }

    // Check if a username is already registered
    public boolean isUsernameTaken(String username) {
        for (User u : users) {
            if (u.getUsername().equalsIgnoreCase(username)) {
                return true;
            }
        }
        return false;
    }

    // Save current memory state to JSON using DataContainer
    public synchronized void saveToJson() {
        try (FileWriter writer = new FileWriter(FILE_PATH)) {
            DataContainer container = new DataContainer(users, apartments, bookings);
            gson.toJson(container, writer);
            System.out.println("[DataStore] Data saved successfully to: " + FILE_PATH);
        } catch (IOException e) {
            e.printStackTrace();
        }
    }

    // Load data safely from JSON
    private void loadFromJson() {
        File file = new File(FILE_PATH);
        if (file.exists()) {
            try (FileReader reader = new FileReader(file)) {
                DataContainer container = gson.fromJson(reader, DataContainer.class);
                if (container != null) {
                    this.users = (container.users != null) ? container.users : new ArrayList<>();
                    this.apartments = (container.apartments != null) ? container.apartments : new ArrayList<>();
                    this.bookings = (container.bookings != null) ? container.bookings : new ArrayList<>();
                    
                    ensureDefaultAdminExists();
                    System.out.println("[DataStore] Data loaded successfully from JSON.");
                    return;
                }
            } catch (Exception e) {
                System.err.println("[DataStore] Error reading JSON file, re-initializing.");
                e.printStackTrace();
            }
        }

        // Default setup when application runs for the very first time
        ensureDefaultAdminExists();
        saveToJson();
    }

    // Helper method to guarantee constant admin credentials are never lost
    private void ensureDefaultAdminExists() {
        if (!isUsernameTaken("admin")) {
            users.add(new User("admin", "Admin@123", "ADMIN", "admin@system.com", "9876543210"));
        }
    }
}