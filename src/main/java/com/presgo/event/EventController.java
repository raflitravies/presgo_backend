package com.presgo.event;

import com.presgo.common.ApiResponse;
import com.presgo.common.SecurityUtils;
import com.presgo.event.dto.*;
import com.presgo.user.User;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/events")
@RequiredArgsConstructor
public class EventController {

    private final EventService eventService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<EventDto>>> getAll() {
        User currentUser = SecurityUtils.getCurrentUser();
        String role = currentUser.getRole().name();
        return ResponseEntity.ok(ApiResponse.ok(eventService.getAll(role)));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<EventDto>> getById(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok(eventService.getById(id)));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<EventDto>> create(
            @Valid @RequestBody CreateEventRequest request) {
        Long userId = SecurityUtils.getCurrentUserId();
        EventDto dto = eventService.create(userId, request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Event created", dto));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<EventDto>> update(
            @PathVariable Long id,
            @Valid @RequestBody CreateEventRequest request) {
        Long userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok("Event updated",
                eventService.update(id, userId, request)));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<Void>> delete(@PathVariable Long id) {
        eventService.delete(id);
        return ResponseEntity.ok(ApiResponse.ok("Event deleted", null));
    }
}