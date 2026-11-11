package com.presgo.academic.course;

import com.presgo.academic.course.dto.*;

import java.util.List;

public interface CourseService {

    // Course
    CourseDto createCourse(CreateCourseRequest request);
    List<CourseDto> getAllCourses();
    List<CourseDto> getCoursesByFaculty(Long facultyId);
    CourseDto getCourseById(Long id);
    CourseDto updateCourse(Long id, CreateCourseRequest request);
    void deleteCourse(Long id);

    // Course Offering
    CourseOfferingDto createOffering(CreateCourseOfferingRequest request);
    List<CourseOfferingDto> getOfferingsByCourse(Long courseId);
    List<CourseOfferingDto> getOfferingsByLecturer(Long lecturerId);
    List<CourseOfferingDto> getAvailableOfferingsForStudent(Long facultyId);
    CourseOfferingDto getOfferingById(Long id);
    CourseOfferingDto updateOffering(Long id, CreateCourseOfferingRequest request);
    void deleteOffering(Long id);
}