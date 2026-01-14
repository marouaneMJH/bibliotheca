package com.bibliotheca.service.impl;

import com.bibliotheca.domain.entity.BookFormat;
import com.bibliotheca.service.FileStorageService;
import com.bibliotheca.service.exception.ServiceException;
import com.bibliotheca.service.exception.ServiceException.ErrorCode;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.*;
import java.util.Optional;

/**
 * File system implementation of FileStorageService.
 * Stores files in a configurable directory structure.
 */
public class FileStorageServiceImpl implements FileStorageService {

    private static final Logger logger = LoggerFactory.getLogger(FileStorageServiceImpl.class);

    private static final String DEFAULT_STORAGE_DIR = System.getProperty("java.io.tmpdir") + "/bibliotheca/storage";
    private static final String BOOKS_SUBDIR = "books";
    private static final String COVERS_SUBDIR = "covers";

    private final Path storageDirectory;
    private final Path booksDirectory;
    private final Path coversDirectory;

    public FileStorageServiceImpl() {
        this(System.getProperty("bibliotheca.storage.dir", DEFAULT_STORAGE_DIR));
    }

    public FileStorageServiceImpl(String storageDir) {
        this.storageDirectory = Paths.get(storageDir);
        this.booksDirectory = storageDirectory.resolve(BOOKS_SUBDIR);
        this.coversDirectory = storageDirectory.resolve(COVERS_SUBDIR);
        
        initializeDirectories();
    }

    private void initializeDirectories() {
        try {
            Files.createDirectories(booksDirectory);
            Files.createDirectories(coversDirectory);
            logger.info("Storage directories initialized at: {}", storageDirectory);
        } catch (IOException e) {
            logger.error("Failed to create storage directories", e);
            throw new ServiceException("Failed to initialize file storage", ErrorCode.FILE_OPERATION_FAILED, e);
        }
    }

    @Override
    public String storeBookFile(InputStream inputStream, String bookId, BookFormat format) throws ServiceException {
        String fileName = bookId + format.getExtension();
        Path targetPath = booksDirectory.resolve(fileName);

        try {
            Files.copy(inputStream, targetPath, StandardCopyOption.REPLACE_EXISTING);
            logger.info("Stored book file: {}", targetPath);
            return BOOKS_SUBDIR + "/" + fileName;
        } catch (IOException e) {
            logger.error("Failed to store book file: {}", fileName, e);
            throw new ServiceException("Failed to store book file", ErrorCode.FILE_OPERATION_FAILED, e);
        }
    }

    @Override
    public String storeCoverImage(InputStream inputStream, String bookId, String extension) throws ServiceException {
        String fileName = bookId + extension;
        Path targetPath = coversDirectory.resolve(fileName);

        try {
            Files.copy(inputStream, targetPath, StandardCopyOption.REPLACE_EXISTING);
            logger.info("Stored cover image: {}", targetPath);
            return COVERS_SUBDIR + "/" + fileName;
        } catch (IOException e) {
            logger.error("Failed to store cover image: {}", fileName, e);
            throw new ServiceException("Failed to store cover image", ErrorCode.FILE_OPERATION_FAILED, e);
        }
    }

    @Override
    public Optional<InputStream> getFile(String filePath) {
        Path absolutePath = getAbsolutePath(filePath);
        
        if (!Files.exists(absolutePath)) {
            logger.warn("File not found: {}", absolutePath);
            return Optional.empty();
        }

        try {
            return Optional.of(Files.newInputStream(absolutePath));
        } catch (IOException e) {
            logger.error("Failed to read file: {}", absolutePath, e);
            return Optional.empty();
        }
    }

    @Override
    public boolean deleteFile(String filePath) {
        if (filePath == null || filePath.isBlank()) {
            return false;
        }

        Path absolutePath = getAbsolutePath(filePath);

        try {
            boolean deleted = Files.deleteIfExists(absolutePath);
            if (deleted) {
                logger.info("Deleted file: {}", absolutePath);
            }
            return deleted;
        } catch (IOException e) {
            logger.error("Failed to delete file: {}", absolutePath, e);
            return false;
        }
    }

    @Override
    public Path getAbsolutePath(String relativePath) {
        // Security: Ensure path doesn't escape storage directory
        Path resolved = storageDirectory.resolve(relativePath).normalize();
        if (!resolved.startsWith(storageDirectory)) {
            throw new SecurityException("Path traversal attempt detected: " + relativePath);
        }
        return resolved;
    }

    @Override
    public boolean fileExists(String filePath) {
        if (filePath == null || filePath.isBlank()) {
            return false;
        }
        return Files.exists(getAbsolutePath(filePath));
    }

    @Override
    public Path getStorageDirectory() {
        return storageDirectory;
    }
}
