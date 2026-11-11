package com.presgo.profile;

import com.presgo.common.ApiResponse;
import com.presgo.common.SecurityUtils;
import com.presgo.profile.dto.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/profiles")
@RequiredArgsConstructor
public class ProfileController {

    private final ProfileService profileService;

    // ===== STUDENT =====

    @GetMapping("/student/me")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<StudentProfileDto>> getMyStudentProfile() {
        Long userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(profileService.getStudentProfile(userId)));
    }

    @GetMapping("/student/{userId}")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF', 'LECTURER')")
    public ResponseEntity<ApiResponse<StudentProfileDto>> getStudentProfile(
            @PathVariable Long userId) {
        return ResponseEntity.ok(ApiResponse.ok(profileService.getStudentProfile(userId)));
    }

    @PostMapping("/student")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<StudentProfileDto>> createStudentProfile(
            @Valid @RequestBody CreateStudentProfileRequest request) {
        StudentProfileDto profile = profileService.createStudentProfile(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Student profile created", profile));
    }

    @PutMapping("/student/{userId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<StudentProfileDto>> updateStudentProfile(
            @PathVariable Long userId,
            @Valid @RequestBody CreateStudentProfileRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Student profile updated",
                profileService.updateStudentProfile(userId, request)));
    }

    // ===== LECTURER =====

    @GetMapping("/lecturer/me")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<LecturerProfileDto>> getMyLecturerProfile() {
        Long userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(profileService.getLecturerProfile(userId)));
    }

    @GetMapping("/lecturer/{userId}")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<LecturerProfileDto>> getLecturerProfile(
            @PathVariable Long userId) {
        return ResponseEntity.ok(ApiResponse.ok(profileService.getLecturerProfile(userId)));
    }

    @PostMapping("/lecturer")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<LecturerProfileDto>> createLecturerProfile(
            @Valid @RequestBody CreateLecturerProfileRequest request) {
        LecturerProfileDto profile = profileService.createLecturerProfile(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Lecturer profile created", profile));
    }

    @PutMapping("/lecturer/{userId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<LecturerProfileDto>> updateLecturerProfile(
            @PathVariable Long userId,
            @Valid @RequestBody CreateLecturerProfileRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Lecturer profile updated",
                profileService.updateLecturerProfile(userId, request)));
    }

    // ===== STAFF =====

    @GetMapping("/staff/me")
    @PreAuthorize("hasRole('STAFF')")
    public ResponseEntity<ApiResponse<StaffProfileDto>> getMyStaffProfile() {
        Long userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(profileService.getStaffProfile(userId)));
    }

    @GetMapping("/staff/{userId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<StaffProfileDto>> getStaffProfile(
            @PathVariable Long userId) {
        return ResponseEntity.ok(ApiResponse.ok(profileService.getStaffProfile(userId)));
    }

    @PostMapping("/staff")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<StaffProfileDto>> createStaffProfile(
            @Valid @RequestBody CreateStaffProfileRequest request) {
        StaffProfileDto profile = profileService.createStaffProfile(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Staff profile created", profile));
    }

    @PutMapping("/staff/{userId}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<StaffProfileDto>> updateStaffProfile(
            @PathVariable Long userId,
            @Valid @RequestBody CreateStaffProfileRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Staff profile updated",
                profileService.updateStaffProfile(userId, request)));
    }
}