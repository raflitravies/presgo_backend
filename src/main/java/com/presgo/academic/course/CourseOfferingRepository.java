package com.presgo.academic.course;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CourseOfferingRepository extends JpaRepository<CourseOffering, Long> {

    List<CourseOffering> findByLecturerId(Long lecturerId);

    List<CourseOffering> findByCourseId(Long courseId);

    List<CourseOffering> findByAcademicYearAndSemester(String academicYear, SemesterType semester);

    @Query("SELECT co FROM CourseOffering co WHERE " +
            "(co.course.faculty.id = :facultyId OR co.isOpen = true) " +
            "AND co.currentEnrolled < co.maxStudents " +
            "AND co.course.isActive = true")
    List<CourseOffering> findAvailableForStudent(@Param("facultyId") Long facultyId);

    boolean existsByCourseIdAndClassCodeAndAcademicYearAndSemester(
            Long courseId, String classCode, String academicYear, SemesterType semester);
}