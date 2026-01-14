package com.bibliotheca.persistence.dao;

import com.bibliotheca.domain.entity.BookFormat;

import java.util.List;
import java.util.UUID;

/**
 * Filter criteria for advanced book searches.
 * Immutable value object using Builder pattern.
 */
public final class BookFilterCriteria {

    private final String titleQuery;
    private final List<UUID> authorIds;
    private final List<UUID> categoryIds;
    private final List<UUID> labelIds;
    private final BookFormat format;
    private final String language;
    private final Integer yearFrom;
    private final Integer yearTo;
    private final Boolean physical;
    private final Boolean hasDigitalCopy;
    private final Boolean favorite;
    private final Boolean inStock;
    private final String sortBy;
    private final boolean ascending;

    private BookFilterCriteria(Builder builder) {
        this.titleQuery = builder.titleQuery;
        this.authorIds = builder.authorIds;
        this.categoryIds = builder.categoryIds;
        this.labelIds = builder.labelIds;
        this.format = builder.format;
        this.language = builder.language;
        this.yearFrom = builder.yearFrom;
        this.yearTo = builder.yearTo;
        this.physical = builder.physical;
        this.hasDigitalCopy = builder.hasDigitalCopy;
        this.favorite = builder.favorite;
        this.inStock = builder.inStock;
        this.sortBy = builder.sortBy;
        this.ascending = builder.ascending;
    }

    public static Builder builder() {
        return new Builder();
    }

    public String getTitleQuery() {
        return titleQuery;
    }

    public List<UUID> getAuthorIds() {
        return authorIds;
    }

    public List<UUID> getCategoryIds() {
        return categoryIds;
    }

    public List<UUID> getLabelIds() {
        return labelIds;
    }

    public BookFormat getFormat() {
        return format;
    }

    public String getLanguage() {
        return language;
    }

    public Integer getYearFrom() {
        return yearFrom;
    }

    public Integer getYearTo() {
        return yearTo;
    }

    public Boolean getPhysical() {
        return physical;
    }

    public Boolean getHasDigitalCopy() {
        return hasDigitalCopy;
    }

    public Boolean getFavorite() {
        return favorite;
    }

    public Boolean getInStock() {
        return inStock;
    }

    public String getSortBy() {
        return sortBy;
    }

    public boolean isAscending() {
        return ascending;
    }

    public boolean hasFilters() {
        return titleQuery != null ||
               (authorIds != null && !authorIds.isEmpty()) ||
               (categoryIds != null && !categoryIds.isEmpty()) ||
               (labelIds != null && !labelIds.isEmpty()) ||
               format != null ||
               language != null ||
               yearFrom != null ||
               yearTo != null ||
               physical != null ||
               hasDigitalCopy != null ||
               favorite != null ||
               inStock != null;
    }

    public static final class Builder {
        private String titleQuery;
        private List<UUID> authorIds;
        private List<UUID> categoryIds;
        private List<UUID> labelIds;
        private BookFormat format;
        private String language;
        private Integer yearFrom;
        private Integer yearTo;
        private Boolean physical;
        private Boolean hasDigitalCopy;
        private Boolean favorite;
        private Boolean inStock;
        private String sortBy = "createdAt";
        private boolean ascending = false;

        private Builder() {
        }

        public Builder titleQuery(String titleQuery) {
            this.titleQuery = titleQuery;
            return this;
        }

        public Builder authorIds(List<UUID> authorIds) {
            this.authorIds = authorIds;
            return this;
        }

        public Builder categoryIds(List<UUID> categoryIds) {
            this.categoryIds = categoryIds;
            return this;
        }

        public Builder labelIds(List<UUID> labelIds) {
            this.labelIds = labelIds;
            return this;
        }

        public Builder format(BookFormat format) {
            this.format = format;
            return this;
        }

        public Builder language(String language) {
            this.language = language;
            return this;
        }

        public Builder yearFrom(Integer yearFrom) {
            this.yearFrom = yearFrom;
            return this;
        }

        public Builder yearTo(Integer yearTo) {
            this.yearTo = yearTo;
            return this;
        }

        public Builder physical(Boolean physical) {
            this.physical = physical;
            return this;
        }

        public Builder hasDigitalCopy(Boolean hasDigitalCopy) {
            this.hasDigitalCopy = hasDigitalCopy;
            return this;
        }

        public Builder favorite(Boolean favorite) {
            this.favorite = favorite;
            return this;
        }

        public Builder inStock(Boolean inStock) {
            this.inStock = inStock;
            return this;
        }

        public Builder sortBy(String sortBy) {
            this.sortBy = sortBy;
            return this;
        }

        public Builder ascending(boolean ascending) {
            this.ascending = ascending;
            return this;
        }

        public BookFilterCriteria build() {
            return new BookFilterCriteria(this);
        }
    }
}
