package com.presgo.academic.grade;

import com.presgo.academic.grade.dto.*;
import com.presgo.common.ApiResponse;
import com.presgo.common.SecurityUtils;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/grades")
@RequiredArgsConstructor
public class GradeController {

    private final GradeService gradeService;

    // ===== LECTURER =====

    @PostMapping("/offering/{offeringId}")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<GradeDto>> inputGrade(
            @PathVariable Long offeringId,
            @Valid @RequestBody InputGradeRequest request) {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        GradeDto grade = gradeService.inputGrade(offeringId, lecturerId, request);
        return ResponseEntity.ok(ApiResponse.ok("Grade saved", grade));
    }

    @GetMapping("/offering/{offeringId}")
    @PreAuthorize("hasAnyRole('LECTURER', 'STAFF', 'ADMIN')")
    public ResponseEntity<ApiResponse<List<GradeDto>>> getGradesByOffering(
            @PathVariable Long offeringId) {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(
                gradeService.getGradesByOffering(offeringId, lecturerId)));
    }

    // ===== STUDENT =====

    @GetMapping("/my/offering/{offeringId}")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<List<GradeDto>>> getMyGradesByOffering(
            @PathVariable Long offeringId) {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(
                gradeService.getMyGradesByOffering(studentId, offeringId)));
    }

    @GetMapping("/my/transcript")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<TranscriptDto>> getMyTranscript() {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(gradeService.getMyTranscript(studentId)));
    }

    // ===== STAFF/ADMIN =====

    @GetMapping("/transcript/{studentId}")
    @PreAuthorize("hasAnyRole('STAFF', 'ADMIN', 'LECTURER')")
    public ResponseEntity<ApiResponse<TranscriptDto>> getTranscriptByStudent(
            @PathVariable Long studentId) {
        return ResponseEntity.ok(ApiResponse.ok(
                gradeService.getTranscriptByStudent(studentId)));
    }
}