package com.presgo.attendance;

import com.presgo.attendance.dto.*;
import com.presgo.common.ApiResponse;
import com.presgo.common.SecurityUtils;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/attendance")
@RequiredArgsConstructor
public class AttendanceController {

    private final AttendanceService attendanceService;

    // ===== LECTURER =====

    @PostMapping("/sessions")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<AttendanceSessionDto>> createSession(
            @Valid @RequestBody CreateSessionRequest request) {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        AttendanceSessionDto session = attendanceService.createSession(lecturerId, request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Session created", session));
    }

    @PutMapping("/sessions/{id}/close")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<AttendanceSessionDto>> closeSession(
            @PathVariable Long id) {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok("Session closed",
                attendanceService.closeSession(id, lecturerId)));
    }

    @GetMapping("/sessions/{id}")
    @PreAuthorize("hasAnyRole('LECTURER', 'STAFF', 'ADMIN')")
    public ResponseEntity<ApiResponse<AttendanceSessionDto>> getSessionById(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok(attendanceService.getSessionById(id)));
    }

    @GetMapping("/sessions/{id}/records")
    @PreAuthorize("hasAnyRole('LECTURER', 'STAFF', 'ADMIN')")
    public ResponseEntity<ApiResponse<List<AttendanceRecordDto>>> getRecordsBySession(
            @PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok(
                attendanceService.getRecordsBySession(id)));
    }

    @PutMapping("/sessions/{id}/manual")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<AttendanceRecordDto>> updateManual(
            @PathVariable Long id,
            @Valid @RequestBody UpdateAttendanceRequest request) {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok("Attendance updated",
                attendanceService.updateAttendanceManual(id, lecturerId, request)));
    }

    // ===== STUDENT =====

    @GetMapping("/offering/{offeringId}/active")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<List<AttendanceSessionDto>>> getActiveSessionsByOffering(
            @PathVariable Long offeringId) {
        return ResponseEntity.ok(ApiResponse.ok(
                attendanceService.getActiveSessionsByOffering(offeringId)));
    }

    @PostMapping("/check-in/pin")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<AttendanceRecordDto>> checkInWithPin(
            @Valid @RequestBody CheckInRequest request) {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok("Check-in successful",
                attendanceService.checkInWithPin(studentId, request)));
    }

    @PostMapping("/check-in/qr")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<AttendanceRecordDto>> checkInWithQr(
            @Valid @RequestBody QrCheckInRequest request) {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok("Check-in successful",
                attendanceService.checkInWithQr(studentId, request)));
    }

    @GetMapping("/my/summary")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<List<StudentAttendanceSummaryDto>>> getMySummary() {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(
                attendanceService.getMyAttendanceSummary(studentId)));
    }

    @GetMapping("/my/offering/{offeringId}")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<List<AttendanceRecordDto>>> getMyAttendanceByOffering(
            @PathVariable Long offeringId) {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(
                attendanceService.getMyAttendanceByOffering(studentId, offeringId)));
    }

    @GetMapping("/sessions/offering/{offeringId}")
    @PreAuthorize("hasAnyRole('LECTURER', 'STAFF', 'ADMIN')")
    public ResponseEntity<ApiResponse<List<AttendanceSessionDto>>> getSessionsByOffering(
            @PathVariable Long offeringId) {
        return ResponseEntity.ok(ApiResponse.ok(
                attendanceService.getSessionsByOffering(offeringId)));
    }
}