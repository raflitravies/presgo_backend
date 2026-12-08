package com.presgo.academic.enrollment;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface EnrollmentRepository extends JpaRepository<Enrollment, Long> {

    List<Enrollment> findByStudentId(Long studentId);

    List<Enrollment> findByStudentIdAndStatus(Long studentId, EnrollmentStatus status);

    List<Enrollment> findByOfferingId(Long offeringId);

    List<Enrollment> findByOfferingIdAndStatus(Long offeringId, EnrollmentStatus status);

    Optional<Enrollment> findByStudentIdAndOfferingId(Long studentId, Long offeringId);

    // Cek apakah mahasiswa sudah enroll di course yang sama (paralel manapun)
    boolean existsByStudentIdAndOfferingCourseIdAndStatusNot(
            Long studentId, Long courseId, EnrollmentStatus status);

    boolean existsByStudentIdAndOfferingId(Long studentId, Long offeringId);

    long countByOfferingId(Long offeringId);
}