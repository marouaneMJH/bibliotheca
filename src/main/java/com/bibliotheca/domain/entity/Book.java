package com.bibliotheca.domain.entity;

import jakarta.persistence.*;
import java.time.LocalDate;
import java.util.HashSet;
import java.util.Set;

/**
 * Book entity - the central domain object of the library.
 * Supports both digital and physical books with full metadata.
 */
@Entity
@Table(name = "books", indexes = {
    @Index(name = "idx_book_title", columnList = "title"),
    @Index(name = "idx_book_isbn", columnList = "isbn"),
    @Index(name = "idx_book_publication_year", columnList = "publication_year"),
    @Index(name = "idx_book_language", columnList = "language")
})
public class Book extends BaseEntity {

    @Column(name = "title", nullable = false, length = 500)
    private String title;

    @Column(name = "subtitle", length = 500)
    private String subtitle;

    @Column(name = "description", columnDefinition = "TEXT")
    private String description;

    @Column(name = "isbn", length = 20)
    private String isbn;

    @Column(name = "publication_year")
    private Integer publicationYear;

    @Column(name = "publisher", length = 255)
    private String publisher;

    @Column(name = "language", length = 10)
    private String language = "en";

    @Column(name = "page_count")
    private Integer pageCount;

    // File storage
    @Enumerated(EnumType.STRING)
    @Column(name = "format")
    private BookFormat format;

    @Column(name = "file_path", length = 1000)
    private String filePath;

    @Column(name = "file_size")
    private Long fileSize; // in bytes

    @Column(name = "cover_image_path", length = 1000)
    private String coverImagePath;

    // Physical book inventory
    @Column(name = "is_physical")
    private boolean physical = false;

    @Column(name = "physical_quantity")
    private Integer physicalQuantity = 0;

    @Column(name = "shelf_location", length = 100)
    private String shelfLocation;

    // Reading progress
    @Column(name = "current_page")
    private Integer currentPage = 0;

    @Column(name = "last_read_at")
    private LocalDate lastReadAt;

    @Column(name = "is_favorite")
    private boolean favorite = false;

    // Relationships
    @ManyToMany(fetch = FetchType.LAZY)
    @JoinTable(
        name = "book_authors",
        joinColumns = @JoinColumn(name = "book_id"),
        inverseJoinColumns = @JoinColumn(name = "author_id")
    )
    private Set<Author> authors = new HashSet<>();

    @ManyToMany(fetch = FetchType.LAZY)
    @JoinTable(
        name = "book_categories",
        joinColumns = @JoinColumn(name = "book_id"),
        inverseJoinColumns = @JoinColumn(name = "category_id")
    )
    private Set<Category> categories = new HashSet<>();

    @ManyToMany(fetch = FetchType.LAZY)
    @JoinTable(
        name = "book_labels",
        joinColumns = @JoinColumn(name = "book_id"),
        inverseJoinColumns = @JoinColumn(name = "label_id")
    )
    private Set<Label> labels = new HashSet<>();

    public Book() {
    }

    public Book(String title) {
        this.title = title;
    }

    // Business methods

    public boolean hasDigitalCopy() {
        return filePath != null && !filePath.isEmpty();
    }

    /**
     * Alias for EL expression support - EL needs getXxx() or isXxx() format.
     */
    public boolean getHasDigitalCopy() {
        return hasDigitalCopy();
    }

    public boolean hasPhysicalCopy() {
        return physical && physicalQuantity != null && physicalQuantity > 0;
    }

    /**
     * Alias for EL expression support - EL needs getXxx() or isXxx() format.
     */
    public boolean getHasPhysicalCopy() {
        return hasPhysicalCopy();
    }

    public boolean isOutOfStock() {
        return physical && (physicalQuantity == null || physicalQuantity == 0);
    }

    /**
     * Alias for EL expression support.
     */
    public boolean getOutOfStock() {
        return isOutOfStock();
    }

    public double getReadingProgress() {
        if (pageCount == null || pageCount == 0 || currentPage == null) {
            return 0.0;
        }
        return (double) currentPage / pageCount * 100;
    }

    public String getFormattedFileSize() {
        if (fileSize == null) return "Unknown";
        if (fileSize < 1024) return fileSize + " B";
        if (fileSize < 1024 * 1024) return String.format("%.1f KB", fileSize / 1024.0);
        return String.format("%.1f MB", fileSize / (1024.0 * 1024));
    }

    public String getAuthorsDisplay() {
        if (authors.isEmpty()) return "Unknown Author";
        return authors.stream()
            .map(Author::getName)
            .reduce((a, b) -> a + ", " + b)
            .orElse("Unknown Author");
    }

    // Relationship management

    public void addAuthor(Author author) {
        authors.add(author);
        author.getBooks().add(this);
    }

    public void removeAuthor(Author author) {
        authors.remove(author);
        author.getBooks().remove(this);
    }

    public void addCategory(Category category) {
        categories.add(category);
        category.getBooks().add(this);
    }

    public void removeCategory(Category category) {
        categories.remove(category);
        category.getBooks().remove(this);
    }

    public void addLabel(Label label) {
        labels.add(label);
        label.getBooks().add(this);
    }

    public void removeLabel(Label label) {
        labels.remove(label);
        label.getBooks().remove(this);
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

    /**
     * Alias for format to support JSP views using fileType.
     */
    public String getFileType() {
        return format != null ? format.name() : null;
    }

    public String getFilePath() {
        return filePath;
    }

    public void setFilePath(String filePath) {
        this.filePath = filePath;
    }

    public Long getFileSize() {
        return fileSize;
    }

    public void setFileSize(Long fileSize) {
        this.fileSize = fileSize;
    }

    public String getCoverImagePath() {
        return coverImagePath;
    }

    public void setCoverImagePath(String coverImagePath) {
        this.coverImagePath = coverImagePath;
    }

    /**
     * Alias for coverImagePath to support JSP views using coverPath.
     */
    public String getCoverPath() {
        return coverImagePath;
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

    /**
     * Alias for physicalQuantity to support JSP views using copyCount.
     */
    public Integer getCopyCount() {
        return physicalQuantity;
    }

    public String getShelfLocation() {
        return shelfLocation;
    }

    public void setShelfLocation(String shelfLocation) {
        this.shelfLocation = shelfLocation;
    }

    /**
     * Alias for shelfLocation to support JSP views using physicalLocation.
     */
    public String getPhysicalLocation() {
        return shelfLocation;
    }

    public Integer getCurrentPage() {
        return currentPage;
    }

    public void setCurrentPage(Integer currentPage) {
        this.currentPage = currentPage;
    }

    public LocalDate getLastReadAt() {
        return lastReadAt;
    }

    public void setLastReadAt(LocalDate lastReadAt) {
        this.lastReadAt = lastReadAt;
    }

    public boolean isFavorite() {
        return favorite;
    }

    public void setFavorite(boolean favorite) {
        this.favorite = favorite;
    }

    public Set<Author> getAuthors() {
        return authors;
    }

    public Set<Category> getCategories() {
        return categories;
    }

    public Set<Label> getLabels() {
        return labels;
    }

    @Override
    public String toString() {
        return "Book{title='" + title + "', id=" + getId() + "}";
    }
}
