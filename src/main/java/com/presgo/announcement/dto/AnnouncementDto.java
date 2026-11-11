package com.presgo.announcement.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class AnnouncementDto {

    private Long id;
    private String title;
    private String content;
    private String category;
    private String targetRole;
    private LocalDateTime publishedAt;
    private LocalDateTime expiresAt;
    private String createdByName;
}