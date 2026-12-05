package com.trotot.model;

import java.io.Serializable;

public class District implements Serializable {
    private static final long serialVersionUID = 1L;

    private int id;
    private String name;
    private String city;
    private int roomCount;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getCity() { return city; }
    public void setCity(String city) { this.city = city; }

    public int getRoomCount() { return roomCount; }
    public void setRoomCount(int roomCount) { this.roomCount = roomCount; }
}
