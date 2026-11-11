package com.presgo.advisor;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AdvisorAssignmentRepository extends JpaRepository<AdvisorAssignment, Long> {

    Optional<AdvisorAssignment> findByStudentId(Long studentId);

    List<AdvisorAssignment> findByAdvisorId(Long advisorId);

    boolean existsByStudentIdAndAdvisorId(Long studentId, Long advisorId);

    boolean existsByStudentId(Long studentId);
}