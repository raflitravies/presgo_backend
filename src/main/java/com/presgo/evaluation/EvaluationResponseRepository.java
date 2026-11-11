package com.presgo.evaluation;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface EvaluationResponseRepository extends JpaRepository<EvaluationResponse, Long> {

    List<EvaluationResponse> findByStudentIdAndOfferingId(Long studentId, Long offeringId);

    List<EvaluationResponse> findByStudentIdAndOfferingIdAndLecturerId(
            Long studentId, Long offeringId, Long lecturerId);

    Optional<EvaluationResponse> findByStudentIdAndOfferingIdAndLecturerIdAndQuestionId(
            Long studentId, Long offeringId, Long lecturerId, Long questionId);

    List<EvaluationResponse> findByOfferingIdAndLecturerId(Long offeringId, Long lecturerId);
}