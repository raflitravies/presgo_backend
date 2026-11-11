package com.presgo.announcement;

import com.presgo.announcement.dto.*;
import com.presgo.common.ApiResponse;
import com.presgo.common.SecurityUtils;
import com.presgo.user.User;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/announcements")
@RequiredArgsConstructor
public class AnnouncementController {

    private final AnnouncementService announcementService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<AnnouncementDto>>> getAll() {
        User currentUser = SecurityUtils.getCurrentUser();
        String role = currentUser.getRole().name();
        return ResponseEntity.ok(ApiResponse.ok(announcementService.getAll(role)));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<AnnouncementDto>> getById(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok(announcementService.getById(id)));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<AnnouncementDto>> create(
            @Valid @RequestBody CreateAnnouncementRequest request) {
        Long userId = SecurityUtils.getCurrentUserId();
        AnnouncementDto dto = announcementService.create(userId, request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Announcement created", dto));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<AnnouncementDto>> update(
            @PathVariable Long id,
            @Valid @RequestBody CreateAnnouncementRequest request) {
        Long userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok("Announcement updated",
                announcementService.update(id, userId, request)));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<Void>> delete(@PathVariable Long id) {
        announcementService.delete(id);
        return ResponseEntity.ok(ApiResponse.ok("Announcement deleted", null));
    }
}