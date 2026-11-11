package com.presgo.advisor;

import com.presgo.advisor.dto.*;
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
@RequestMapping("/api/v1/advisor")
@RequiredArgsConstructor
public class AdvisorController {

    private final AdvisorService advisorService;

    // ===== ASSIGNMENT =====

    @PostMapping("/assign")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<AdvisorAssignmentDto>> assignAdvisor(
            @Valid @RequestBody CreateAssignmentRequest request) {
        AdvisorAssignmentDto assignment = advisorService.assignAdvisor(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Advisor assigned successfully", assignment));
    }

    @GetMapping("/my")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<AdvisorAssignmentDto>> getMyAdvisor() {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(advisorService.getMyAdvisor(studentId)));
    }

    @GetMapping("/advisees")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<List<AdvisorAssignmentDto>>> getMyAdvisees() {
        Long advisorId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(advisorService.getMyAdvisees(advisorId)));
    }

    // ===== APPOINTMENT =====

    @PostMapping("/appointments")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<AppointmentDto>> createAppointment(
            @Valid @RequestBody CreateAppointmentRequest request) {
        Long studentId = SecurityUtils.getCurrentUserId();
        AppointmentDto appointment = advisorService.createAppointment(studentId, request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Appointment created", appointment));
    }

    @GetMapping("/appointments/my")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<List<AppointmentDto>>> getMyAppointments() {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(advisorService.getMyAppointments(studentId)));
    }

    @GetMapping("/appointments/incoming")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<List<AppointmentDto>>> getIncomingAppointments() {
        Long advisorId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(advisorService.getIncomingAppointments(advisorId)));
    }

    @PutMapping("/appointments/{id}/status")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<AppointmentDto>> updateAppointmentStatus(
            @PathVariable Long id,
            @Valid @RequestBody UpdateAppointmentStatusRequest request) {
        Long advisorId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok("Appointment status updated",
                advisorService.updateAppointmentStatus(id, advisorId, request)));
    }
}