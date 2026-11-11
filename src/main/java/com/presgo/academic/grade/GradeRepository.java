package com.presgo.academic.grade;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface GradeRepository extends JpaRepository<Grade, Long> {

    List<Grade> findByStudentId(Long studentId);

    List<Grade> findByStudentIdAndOfferingId(Long studentId, Long offeringId);

    List<Grade> findByOfferingId(Long offeringId);

    Optional<Grade> findByStudentIdAndOfferingIdAndComponent(
            Long studentId, Long offeringId, GradeComponent component);

    @Query("SELECT g FROM Grade g WHERE g.student.id = :studentId " +
            "AND g.offering.academicYear = :academicYear " +
            "AND g.offering.semester = :semester")
    List<Grade> findByStudentIdAndSemester(
            @Param("studentId") Long studentId,
            @Param("academicYear") String academicYear,
            @Param("semester") String semester);
}