package com.presgo.notification.dto;

import com.presgo.notification.NotificationType;
import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class NotificationDto {

    private Long id;
    private String title;
    private String body;
    private NotificationType type;
    private Long refId;
    private boolean isRead;
    private LocalDateTime createdAt;
}