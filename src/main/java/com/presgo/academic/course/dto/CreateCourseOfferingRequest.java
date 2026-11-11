package com.presgo.academic.course.dto;

import com.presgo.academic.course.SemesterType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CreateCourseOfferingRequest {

    @NotNull(message = "Course ID is required")
    private Long courseId;

    @NotNull(message = "Lecturer ID is required")
    private Long lecturerId;

    private Long assistantId;

    @NotBlank(message = "Academic year is required")
    private String academicYear;

    @NotNull(message = "Semester is required")
    private SemesterType semester;

    @NotBlank(message = "Class code is required")
    private String classCode;

    private String room;

    private Integer maxStudents = 40;
}