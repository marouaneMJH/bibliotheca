package com.bibliotheca.domain.entity;

/**
 * Enumeration of supported book formats.
 */
public enum BookFormat {
    PDF("application/pdf", ".pdf", "PDF Document"),
    EPUB("application/epub+zip", ".epub", "EPUB eBook");

    private final String mimeType;
    private final String extension;
    private final String displayName;

    BookFormat(String mimeType, String extension, String displayName) {
        this.mimeType = mimeType;
        this.extension = extension;
        this.displayName = displayName;
    }

    public String getMimeType() {
        return mimeType;
    }

    public String getExtension() {
        return extension;
    }

    public String getDisplayName() {
        return displayName;
    }

    public static BookFormat fromMimeType(String mimeType) {
        for (BookFormat format : values()) {
            if (format.mimeType.equals(mimeType)) {
                return format;
            }
        }
        throw new IllegalArgumentException("Unsupported MIME type: " + mimeType);
    }

    public static BookFormat fromExtension(String extension) {
        String ext = extension.toLowerCase();
        if (!ext.startsWith(".")) {
            ext = "." + ext;
        }
        for (BookFormat format : values()) {
            if (format.extension.equals(ext)) {
                return format;
            }
        }
        throw new IllegalArgumentException("Unsupported file extension: " + extension);
    }

    public static boolean isSupported(String mimeType) {
        for (BookFormat format : values()) {
            if (format.mimeType.equals(mimeType)) {
                return true;
            }
        }
        return false;
    }
}
