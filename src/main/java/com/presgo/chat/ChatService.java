package com.presgo.chat;

import com.presgo.chat.dto.*;

import java.util.List;

public interface ChatService {

    // Dipanggil otomatis dari modul lain
    void createCourseGroupRoom(Long offeringId, String courseName, String classCode);
    void addMemberToGroupRoom(Long offeringId, Long userId);
    void createAdvisorRoom(Long studentId, Long advisorId);

    // User
    List<ChatRoomDto> getMyRooms(Long userId);
    ChatRoomDto getRoomDetail(Long roomId, Long userId);
    List<ChatMessageDto> getMessages(Long roomId, Long userId);
    ChatMessageDto sendMessage(Long roomId, Long userId, SendMessageRequest request);
    ChatMessageDto editMessage(Long messageId, Long userId, String newContent);
    ChatMessageDto unsendMessage(Long messageId, Long userId);
    void markAsRead(Long roomId, Long userId);
}