package com.presgo.notification;

import com.presgo.notification.dto.NotificationDto;

import java.util.List;

public interface NotificationService {

    // Dipanggil dari modul lain untuk membuat notifikasi
    void send(Long userId, String title, String body, NotificationType type, Long refId);

    List<NotificationDto> getMyNotifications(Long userId);

    long getUnreadCount(Long userId);

    void markAsRead(Long notificationId, Long userId);

    void markAllAsRead(Long userId);
}