package com.presgo.announcement;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface AnnouncementRepository extends JpaRepository<Announcement, Long> {

    @Query("SELECT a FROM Announcement a WHERE " +
            "(a.targetRole IS NULL OR a.targetRole = :role) " +
            "AND (a.expiresAt IS NULL OR a.expiresAt > :now) " +
            "ORDER BY a.publishedAt DESC")
    List<Announcement> findActiveByRole(
            @Param("role") String role,
            @Param("now") LocalDateTime now);

    List<Announcement> findAllByOrderByCreatedAtDesc();
}