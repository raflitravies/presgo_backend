package com.presgo.chat;

import com.presgo.chat.dto.*;
import com.presgo.common.ApiResponse;
import com.presgo.common.SecurityUtils;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

import java.util.List;

@RestController
@RequestMapping("/api/v1/chat")
@RequiredArgsConstructor
public class ChatController {

    private final ChatService chatService;

    @GetMapping("/rooms")
    public ResponseEntity<ApiResponse<List<ChatRoomDto>>> getMyRooms() {
        Long userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(chatService.getMyRooms(userId)));
    }

    @GetMapping("/rooms/{roomId}/messages")
    public ResponseEntity<ApiResponse<List<ChatMessageDto>>> getMessages(
            @PathVariable Long roomId) {
        Long userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(chatService.getMessages(roomId, userId)));
    }

    @PostMapping("/rooms/{roomId}/messages")
    public ResponseEntity<ApiResponse<ChatMessageDto>> sendMessage(
            @PathVariable Long roomId,
            @Valid @RequestBody SendMessageRequest request) {
        Long userId = SecurityUtils.getCurrentUserId();
        ChatMessageDto message = chatService.sendMessage(roomId, userId, request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Message sent", message));
    }

    @GetMapping("/rooms/{roomId}")
    public ResponseEntity<ApiResponse<ChatRoomDto>> getRoomDetail(@PathVariable Long roomId) {
        Long userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(chatService.getRoomDetail(roomId, userId)));
    }

    @PostMapping("/rooms/{roomId}/read")
    public ResponseEntity<ApiResponse<Void>> markAsRead(@PathVariable Long roomId) {
        Long userId = SecurityUtils.getCurrentUserId();
        chatService.markAsRead(roomId, userId);
        return ResponseEntity.ok(ApiResponse.ok("Messages marked as read", null));
    }

    @PutMapping("/messages/{messageId}")
    public ResponseEntity<ApiResponse<ChatMessageDto>> editMessage(
            @PathVariable Long messageId,
            @RequestBody Map<String, String> body) {
        Long userId = SecurityUtils.getCurrentUserId();
        ChatMessageDto updated = chatService.editMessage(messageId, userId, body.get("content"));
        return ResponseEntity.ok(ApiResponse.ok("Message edited", updated));
    }

    @DeleteMapping("/messages/{messageId}")
    public ResponseEntity<ApiResponse<ChatMessageDto>> unsendMessage(
            @PathVariable Long messageId) {
        Long userId = SecurityUtils.getCurrentUserId();
        ChatMessageDto deleted = chatService.unsendMessage(messageId, userId);
        return ResponseEntity.ok(ApiResponse.ok("Message unsent", deleted));
    }
}