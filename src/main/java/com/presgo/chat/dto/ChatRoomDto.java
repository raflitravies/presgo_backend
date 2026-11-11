package com.presgo.chat.dto;

import com.presgo.chat.ChatRoomType;
import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class ChatRoomDto {

    private Long id;
    private ChatRoomType type;
    private String name;
    private Long offeringId;
    private String lastMessage;
    private LocalDateTime lastMessageAt;
    private int unreadCount;
    private int memberCount;
}