package com.presgo.evaluation;

import com.presgo.common.ApiResponse;
import com.presgo.common.SecurityUtils;
import com.presgo.evaluation.dto.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/evaluations")
@RequiredArgsConstructor
public class EvaluationController {

    private final EvaluationService evaluationService;

    // ===== STUDENT =====

    @GetMapping("/my/pending")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<List<EvaluationCourseDto>>> getMyPendingEvaluations() {
        Long studentId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(
                evaluationService.getMyPendingEvaluations(studentId)));
    }

    @PostMapping("/submit")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<Void>> submitEvaluation(
            @Valid @RequestBody SubmitEvaluationRequest request) {
        Long studentId = SecurityUtils.getCurrentUserId();
        evaluationService.submitEvaluation(studentId, request);
        return ResponseEntity.ok(ApiResponse.ok("Evaluation submitted successfully", null));
    }

    // ===== LECTURER =====

    @GetMapping("/my/results")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<List<EvaluationResultDto>>> getMyResults() {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(
                evaluationService.getMyEvaluationResults(lecturerId)));
    }

    // ===== ADMIN — Init default questions =====

    @PostMapping("/init-questions")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Void>> initQuestions() {
        evaluationService.initDefaultQuestions();
        return ResponseEntity.ok(ApiResponse.ok("Default questions initialized", null));
    }
}