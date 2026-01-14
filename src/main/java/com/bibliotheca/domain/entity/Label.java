package com.bibliotheca.domain.entity;

import jakarta.persistence.*;
import java.util.HashSet;
import java.util.Set;

/**
 * Label entity for free-form tagging of books.
 * Provides flexible organization beyond hierarchical categories.
 */
@Entity
@Table(name = "labels", indexes = {
    @Index(name = "idx_label_name", columnList = "name", unique = true)
})
public class Label extends BaseEntity {

    @Column(name = "name", nullable = false, unique = true, length = 50)
    private String name;

    @Column(name = "color", length = 7)
    private String color = "#6c757d"; // Default gray, hex format

    @Column(name = "description", length = 200)
    private String description;

    @ManyToMany(mappedBy = "labels", fetch = FetchType.LAZY)
    private Set<Book> books = new HashSet<>();

    public Label() {
    }

    public Label(String name) {
        this.name = name.toLowerCase().trim();
    }

    public Label(String name, String color) {
        this(name);
        this.color = color;
    }

    // Business methods

    public int getBookCount() {
        return books.size();
    }

    // Getters and Setters

    public String getName() {
        return name;
    }

    public void setName(String name) {
        this.name = name.toLowerCase().trim();
    }

    public String getColor() {
        return color;
    }

    public void setColor(String color) {
        this.color = color;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Set<Book> getBooks() {
        return books;
    }

    @Override
    public String toString() {
        return "Label{name='" + name + "', color='" + color + "'}";
    }
}
