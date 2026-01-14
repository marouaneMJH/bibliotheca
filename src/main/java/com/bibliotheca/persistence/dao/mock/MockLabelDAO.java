package com.bibliotheca.persistence.dao.mock;

import com.bibliotheca.domain.entity.Label;
import com.bibliotheca.persistence.dao.LabelDAO;

import java.time.LocalDateTime;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

/**
 * Mock implementation of LabelDAO using in-memory storage.
 * Used for development/testing without a database.
 */
public class MockLabelDAO implements LabelDAO {

    private static final Map<UUID, Label> labels = new ConcurrentHashMap<>();

    static {
        initMockData();
    }

    private static void initMockData() {
        Label label1 = createLabel("must-read", "#e74c3c", "Essential reading");
        Label label2 = createLabel("beginner-friendly", "#27ae60", "Good for beginners");
        Label label3 = createLabel("advanced", "#8e44ad", "Advanced topics");
        Label label4 = createLabel("classic", "#f39c12", "Classic books");
        Label label5 = createLabel("reference", "#3498db", "Reference material");
        Label label6 = createLabel("practical", "#1abc9c", "Hands-on practical");
        Label label7 = createLabel("theory", "#9b59b6", "Theoretical content");
        Label label8 = createLabel("interview-prep", "#e67e22", "Interview preparation");

        labels.put(label1.getId(), label1);
        labels.put(label2.getId(), label2);
        labels.put(label3.getId(), label3);
        labels.put(label4.getId(), label4);
        labels.put(label5.getId(), label5);
        labels.put(label6.getId(), label6);
        labels.put(label7.getId(), label7);
        labels.put(label8.getId(), label8);
    }

    private static Label createLabel(String name, String color, String description) {
        Label label = new Label(name, color);
        label.setDescription(description);
        try {
            var idField = label.getClass().getSuperclass().getDeclaredField("id");
            idField.setAccessible(true);
            idField.set(label, UUID.randomUUID());

            var createdAtField = label.getClass().getSuperclass().getDeclaredField("createdAt");
            createdAtField.setAccessible(true);
            createdAtField.set(label, LocalDateTime.now().minusDays((int) (Math.random() * 30)));
        } catch (Exception e) {
            e.printStackTrace();
        }
        return label;
    }

    @Override
    public Label save(Label entity) {
        try {
            var idField = entity.getClass().getSuperclass().getDeclaredField("id");
            idField.setAccessible(true);
            if (idField.get(entity) == null) {
                idField.set(entity, UUID.randomUUID());
            }
            var createdAtField = entity.getClass().getSuperclass().getDeclaredField("createdAt");
            createdAtField.setAccessible(true);
            if (createdAtField.get(entity) == null) {
                createdAtField.set(entity, LocalDateTime.now());
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        labels.put(entity.getId(), entity);
        return entity;
    }

    @Override
    public Label update(Label entity) {
        labels.put(entity.getId(), entity);
        return entity;
    }

    @Override
    public Optional<Label> findById(UUID id) {
        return Optional.ofNullable(labels.get(id));
    }

    @Override
    public List<Label> findAll() {
        return new ArrayList<>(labels.values());
    }

    @Override
    public List<Label> findAll(int page, int pageSize) {
        return labels.values().stream()
                .sorted(Comparator.comparing(Label::getName))
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public List<Label> findAll(int page, int pageSize, String sortBy, boolean ascending) {
        List<Label> sorted = new ArrayList<>(labels.values());
        sorted.sort((a, b) -> {
            int cmp = a.getName().compareToIgnoreCase(b.getName());
            return ascending ? cmp : -cmp;
        });
        return sorted.stream()
                .skip((long) page * pageSize)
                .limit(pageSize)
                .collect(Collectors.toList());
    }

    @Override
    public long count() {
        return labels.size();
    }

    @Override
    public void deleteById(UUID id) {
        labels.remove(id);
    }

    @Override
    public void delete(Label entity) {
        labels.remove(entity.getId());
    }

    @Override
    public boolean existsById(UUID id) {
        return labels.containsKey(id);
    }

    @Override
    public void flush() {
        // No-op for mock
    }

    @Override
    public Optional<Label> findByName(String name) {
        String lowerName = name.toLowerCase().trim();
        return labels.values().stream()
                .filter(l -> l.getName().equalsIgnoreCase(lowerName))
                .findFirst();
    }

    @Override
    public List<Label> findByNameContaining(String name) {
        String lowerName = name.toLowerCase();
        return labels.values().stream()
                .filter(l -> l.getName().toLowerCase().contains(lowerName))
                .sorted(Comparator.comparing(Label::getName))
                .collect(Collectors.toList());
    }

    @Override
    public List<Label> findMostUsed(int limit) {
        return labels.values().stream()
                .sorted((a, b) -> Integer.compare(b.getBookCount(), a.getBookCount()))
                .limit(limit)
                .collect(Collectors.toList());
    }

    @Override
    public List<Label> findWithBooks() {
        return labels.values().stream()
                .filter(l -> !l.getBooks().isEmpty())
                .sorted(Comparator.comparing(Label::getName))
                .collect(Collectors.toList());
    }

    @Override
    public Label getOrCreate(String name) {
        return findByName(name).orElseGet(() -> {
            Label label = new Label(name);
            return save(label);
        });
    }

    // For testing
    public static Map<UUID, Label> getLabelsMap() {
        return labels;
    }
}
