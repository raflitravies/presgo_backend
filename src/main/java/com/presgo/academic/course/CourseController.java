package com.presgo.academic.course;

import com.presgo.academic.course.dto.*;
import com.presgo.common.ApiResponse;
import com.presgo.common.SecurityUtils;
import com.presgo.profile.StudentProfileRepository;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/courses")
@RequiredArgsConstructor
public class CourseController {

    private final CourseService courseService;
    private final StudentProfileRepository studentProfileRepository;

    // ===== COURSE =====

    @GetMapping
    public ResponseEntity<ApiResponse<List<CourseDto>>> getAllCourses() {
        return ResponseEntity.ok(ApiResponse.ok(courseService.getAllCourses()));
    }

    @GetMapping("/faculty/{facultyId}")
    public ResponseEntity<ApiResponse<List<CourseDto>>> getCoursesByFaculty(
            @PathVariable Long facultyId) {
        return ResponseEntity.ok(ApiResponse.ok(courseService.getCoursesByFaculty(facultyId)));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<CourseDto>> getCourseById(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok(courseService.getCourseById(id)));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<CourseDto>> createCourse(
            @Valid @RequestBody CreateCourseRequest request) {
        CourseDto course = courseService.createCourse(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Course created successfully", course));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<CourseDto>> updateCourse(
            @PathVariable Long id,
            @Valid @RequestBody CreateCourseRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Course updated",
                courseService.updateCourse(id, request)));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<Void>> deleteCourse(@PathVariable Long id) {
        courseService.deleteCourse(id);
        return ResponseEntity.ok(ApiResponse.ok("Course deleted", null));
    }

    // ===== COURSE OFFERING =====

    @GetMapping("/offerings/available")
    @PreAuthorize("hasRole('STUDENT')")
    public ResponseEntity<ApiResponse<List<CourseOfferingDto>>> getAvailableOfferings() {
        Long userId = SecurityUtils.getCurrentUserId();
        var studentProfile = studentProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new com.presgo.common.exception.ResourceNotFoundException(
                        "Student profile not found"));
        List<CourseOfferingDto> offerings = courseService
                .getAvailableOfferingsForStudent(studentProfile.getFaculty().getId());
        return ResponseEntity.ok(ApiResponse.ok(offerings));
    }

    @GetMapping("/offerings/{id}")
    public ResponseEntity<ApiResponse<CourseOfferingDto>> getOfferingById(
            @PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok(courseService.getOfferingById(id)));
    }

    @GetMapping("/{courseId}/offerings")
    public ResponseEntity<ApiResponse<List<CourseOfferingDto>>> getOfferingsByCourse(
            @PathVariable Long courseId) {
        return ResponseEntity.ok(ApiResponse.ok(courseService.getOfferingsByCourse(courseId)));
    }

    @GetMapping("/offerings/my-teaching")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<List<CourseOfferingDto>>> getMyTeachingOfferings() {
        Long userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(courseService.getOfferingsByLecturer(userId)));
    }

    @PostMapping("/offerings")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<CourseOfferingDto>> createOffering(
            @Valid @RequestBody CreateCourseOfferingRequest request) {
        CourseOfferingDto offering = courseService.createOffering(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Course offering created successfully", offering));
    }

    @PutMapping("/offerings/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<CourseOfferingDto>> updateOffering(
            @PathVariable Long id,
            @Valid @RequestBody CreateCourseOfferingRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Offering updated",
                courseService.updateOffering(id, request)));
    }

    @DeleteMapping("/offerings/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'STAFF')")
    public ResponseEntity<ApiResponse<Void>> deleteOffering(@PathVariable Long id) {
        courseService.deleteOffering(id);
        return ResponseEntity.ok(ApiResponse.ok("Offering deleted", null));
    }

    @GetMapping("/my/offerings")
    @PreAuthorize("hasRole('LECTURER')")
    public ResponseEntity<ApiResponse<List<CourseOfferingDto>>> getMyOfferings() {
        Long lecturerId = SecurityUtils.getCurrentUserId();
        List<CourseOfferingDto> offerings = courseService.getOfferingsByLecturer(lecturerId);
        return ResponseEntity.ok(ApiResponse.ok(offerings));
    }
}