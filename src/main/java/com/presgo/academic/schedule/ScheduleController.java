package com.presgo.academic.schedule;

import com.presgo.academic.schedule.dto.*;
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
@RequestMapping("/api/v1/schedules")
@RequiredArgsConstructor
public class ScheduleController {

    private final ScheduleService scheduleService;

    // ===== STAFF — Class Schedule =====

    @PostMapping("/class")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<ScheduleDto>> createClassSchedule(
            @Valid @RequestBody CreateClassScheduleRequest request) {
        ScheduleDto schedule = scheduleService.createClassSchedule(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Class schedule created", schedule));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF', 'LECTURER')")
    public ResponseEntity<ApiResponse<Void>> deleteSchedule(@PathVariable Long id) {
        scheduleService.deleteSchedule(id);
        return ResponseEntity.ok(ApiResponse.ok("Schedule deleted", null));
    }

    // ===== LECTURER — Exam & Reschedule Schedule =====

    @PostMapping("/exam")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<ScheduleDto>> createExamSchedule(
            @Valid @RequestBody CreateExamScheduleRequest request) {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        ScheduleDto schedule = scheduleService.createExamSchedule(lecturerId, request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Exam schedule created", schedule));
    }

    @PutMapping("/exam/{id}")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<ScheduleDto>> updateExamSchedule(
            @PathVariable Long id,
            @Valid @RequestBody CreateExamScheduleRequest request) {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        ScheduleDto schedule = scheduleService.updateExamSchedule(id, lecturerId, request);
        return ResponseEntity.ok(ApiResponse.ok("Exam schedule updated", schedule));
    }

    @PostMapping("/reschedule")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<ScheduleDto>> createRescheduleSchedule(
            @Valid @RequestBody CreateRescheduleScheduleRequest request) {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        ScheduleDto schedule = scheduleService.createRescheduleSchedule(lecturerId, request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Reschedule schedule created", schedule));
    }

    @PutMapping("/reschedule/{id}")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<ScheduleDto>> updateRescheduleSchedule(
            @PathVariable Long id,
            @Valid @RequestBody CreateRescheduleScheduleRequest request) {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        ScheduleDto schedule = scheduleService.updateRescheduleSchedule(id, lecturerId, request);
        return ResponseEntity.ok(ApiResponse.ok("Reschedule schedule updated", schedule));
    }

    @GetMapping("/my/teaching")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<List<ScheduleDto>>> getMyTeachingSchedule() {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(
                scheduleService.getMyTeachingSchedule(lecturerId)));
    }

    @GetMapping("/my/teaching/today")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<List<ScheduleDto>>> getMyTodayTeachingSchedule() {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(
                scheduleService.getMyTodayTeachingSchedule(lecturerId)));
    }

    @GetMapping("/my/exam/teaching")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<List<ScheduleDto>>> getMyExamAsLecturer() {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(
                scheduleService.getMyExamScheduleAsLecturer(lecturerId)));
    }

    // ===== STUDENT =====

    @GetMapping("/my/class")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<List<ScheduleDto>>> getMyClassSchedule() {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(
                scheduleService.getMyClassSchedule(studentId)));
    }

    @GetMapping("/my/today")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<List<ScheduleDto>>> getMyTodaySchedule() {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(
                scheduleService.getMyTodaySchedule(studentId)));
    }

    @GetMapping("/my/exam")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<List<ScheduleDto>>> getMyExamSchedule() {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(
                scheduleService.getMyExamSchedule(studentId)));
    }

    @GetMapping("/offering/{offeringId}")
    @PreAuthorize("hasAnyRole('LECTURER', 'STAFF', 'ADMIN')")
    public ResponseEntity<ApiResponse<List<ScheduleDto>>> getByOffering(
            @PathVariable Long offeringId) {
        List<ScheduleDto> schedules = scheduleService.getSchedulesByOffering(offeringId);
        return ResponseEntity.ok(ApiResponse.ok(schedules));
    }
}