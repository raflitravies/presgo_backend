package com.presgo.evaluation;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface EvaluationSubmissionRepository extends JpaRepository<EvaluationSubmission, Long> {

    Optional<EvaluationSubmission> findByStudentIdAndOfferingId(Long studentId, Long offeringId);

    boolean existsByStudentIdAndOfferingIdAndIsSubmitted(
            Long studentId, Long offeringId, boolean isSubmitted);

    List<EvaluationSubmission> findByStudentIdAndIsSubmitted(Long studentId, boolean isSubmitted);
}