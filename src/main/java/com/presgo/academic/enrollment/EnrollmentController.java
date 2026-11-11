package com.presgo.academic.enrollment;

import com.presgo.academic.enrollment.dto.*;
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
@RequestMapping("/api/v1/enrollments")
@RequiredArgsConstructor
public class EnrollmentController {

    private final EnrollmentService enrollmentService;

    // ===== STUDENT =====

    @PostMapping
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<EnrollmentDto>> enroll(
            @Valid @RequestBody CreateEnrollmentRequest request) {
        Long studentId = SecurityUtils.getCurrentUserId();
        EnrollmentDto enrollment = enrollmentService.enroll(studentId, request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Enrollment request submitted", enrollment));
    }

    @GetMapping("/my")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<List<EnrollmentDto>>> getMyEnrollments() {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(enrollmentService.getMyEnrollments(studentId)));
    }

    @PutMapping("/{id}/cancel")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<EnrollmentDto>> cancelEnrollment(@PathVariable Long id) {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok("Enrollment cancelled",
                enrollmentService.cancelEnrollment(id, studentId)));
    }

    // ===== LECTURER (ADVISOR) =====

    @GetMapping("/pending/my-advisees")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<List<EnrollmentDto>>> getPendingByAdvisees() {
        Long advisorId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(
                enrollmentService.getPendingEnrollmentsByAdvisee(advisorId)));
    }

    @PutMapping("/{id}/status")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<EnrollmentDto>> updateStatus(
            @PathVariable Long id,
            @Valid @RequestBody UpdateEnrollmentStatusRequest request) {
        Long advisorId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok("Enrollment status updated",
                enrollmentService.updateStatus(id, advisorId, request)));
    }

    // ===== STAFF/ADMIN =====

    @GetMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<List<EnrollmentDto>>> getAllEnrollments() {
        return ResponseEntity.ok(ApiResponse.ok(enrollmentService.getAllEnrollments()));
    }

    @GetMapping("/offering/{offeringId}")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF', 'LECTURER')")
    public ResponseEntity<ApiResponse<List<EnrollmentDto>>> getByOffering(
            @PathVariable Long offeringId) {
        return ResponseEntity.ok(ApiResponse.ok(
                enrollmentService.getEnrollmentsByOffering(offeringId)));
    }
}