package com.presgo.academic.course;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CourseRepository extends JpaRepository<Course, Long> {

    Optional<Course> findByCode(String code);

    boolean existsByCode(String code);

    List<Course> findByFacultyId(Long facultyId);

    List<Course> findByFacultyIdAndIsActive(Long facultyId, boolean isActive);
}