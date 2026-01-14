package com.bibliotheca.service.dto;

import com.bibliotheca.domain.entity.BookFormat;

import java.util.Set;
import java.util.UUID;

/**
 * Data Transfer Object for Book creation and update operations.
 * Decouples the web layer from the domain model.
 */
public class BookDTO {

    private String title;
    private String subtitle;
    private String description;
    private String isbn;
    private Integer publicationYear;
    private String publisher;
    private String language;
    private Integer pageCount;
    private BookFormat format;
    private boolean physical;
    private Integer physicalQuantity;
    private String shelfLocation;
    private boolean favorite;
    private Set<UUID> authorIds;
    private Set<UUID> categoryIds;
    private Set<String> labelNames; // Labels can be created on-the-fly

    public BookDTO() {
    }

    // Getters and Setters

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getSubtitle() {
        return subtitle;
    }

    public void setSubtitle(String subtitle) {
        this.subtitle = subtitle;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getIsbn() {
        return isbn;
    }

    public void setIsbn(String isbn) {
        this.isbn = isbn;
    }

    public Integer getPublicationYear() {
        return publicationYear;
    }

    public void setPublicationYear(Integer publicationYear) {
        this.publicationYear = publicationYear;
    }

    public String getPublisher() {
        return publisher;
    }

    public void setPublisher(String publisher) {
        this.publisher = publisher;
    }

    public String getLanguage() {
        return language;
    }

    public void setLanguage(String language) {
        this.language = language;
    }

    public Integer getPageCount() {
        return pageCount;
    }

    public void setPageCount(Integer pageCount) {
        this.pageCount = pageCount;
    }

    public BookFormat getFormat() {
        return format;
    }

    public void setFormat(BookFormat format) {
        this.format = format;
    }

    public boolean isPhysical() {
        return physical;
    }

    public void setPhysical(boolean physical) {
        this.physical = physical;
    }

    public Integer getPhysicalQuantity() {
        return physicalQuantity;
    }

    public void setPhysicalQuantity(Integer physicalQuantity) {
        this.physicalQuantity = physicalQuantity;
    }

    public String getShelfLocation() {
        return shelfLocation;
    }

    public void setShelfLocation(String shelfLocation) {
        this.shelfLocation = shelfLocation;
    }

    public boolean isFavorite() {
        return favorite;
    }

    public void setFavorite(boolean favorite) {
        this.favorite = favorite;
    }

    public Set<UUID> getAuthorIds() {
        return authorIds;
    }

    public void setAuthorIds(Set<UUID> authorIds) {
        this.authorIds = authorIds;
    }

    public Set<UUID> getCategoryIds() {
        return categoryIds;
    }

    public void setCategoryIds(Set<UUID> categoryIds) {
        this.categoryIds = categoryIds;
    }

    public Set<String> getLabelNames() {
        return labelNames;
    }

    public void setLabelNames(Set<String> labelNames) {
        this.labelNames = labelNames;
    }
}
