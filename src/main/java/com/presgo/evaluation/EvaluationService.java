package com.presgo.evaluation;

import com.presgo.evaluation.dto.*;

import java.util.List;

public interface EvaluationService {

    // Student
    List<EvaluationCourseDto> getMyPendingEvaluations(Long studentId);
    void submitEvaluation(Long studentId, SubmitEvaluationRequest request);

    // Lecturer
    List<EvaluationResultDto> getMyEvaluationResults(Long lecturerId);

    // System — init default questions
    void initDefaultQuestions();
}