package com.bibliotheca.service;

import com.bibliotheca.domain.entity.BookFormat;
import com.bibliotheca.service.exception.ServiceException;

import java.io.InputStream;
import java.nio.file.Path;
import java.util.Optional;

/**
 * Service for file storage operations.
 * Handles book files and cover images.
 */
public interface FileStorageService {

    /**
     * Stores a book file.
     *
     * @param inputStream File input stream
     * @param bookId      Book identifier for naming
     * @param format      Book format
     * @return Stored file path
     * @throws ServiceException if storage fails
     */
    String storeBookFile(InputStream inputStream, String bookId, BookFormat format) throws ServiceException;

    /**
     * Stores a cover image.
     *
     * @param inputStream Image input stream
     * @param bookId      Book identifier for naming
     * @param extension   File extension
     * @return Stored file path
     * @throws ServiceException if storage fails
     */
    String storeCoverImage(InputStream inputStream, String bookId, String extension) throws ServiceException;

    /**
     * Retrieves a file as input stream.
     *
     * @param filePath File path
     * @return Input stream or empty if not found
     */
    Optional<InputStream> getFile(String filePath);

    /**
     * Deletes a file.
     *
     * @param filePath File path
     * @return true if deleted, false if not found
     */
    boolean deleteFile(String filePath);

    /**
     * Gets the absolute path for a stored file.
     *
     * @param relativePath Relative path
     * @return Absolute path
     */
    Path getAbsolutePath(String relativePath);

    /**
     * Checks if a file exists.
     *
     * @param filePath File path
     * @return true if exists
     */
    boolean fileExists(String filePath);

    /**
     * Gets the base storage directory.
     *
     * @return Base storage path
     */
    Path getStorageDirectory();
}
