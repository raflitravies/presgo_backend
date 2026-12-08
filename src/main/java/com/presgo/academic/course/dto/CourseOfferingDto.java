package com.presgo.academic.course.dto;

import com.presgo.academic.course.SemesterType;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class CourseOfferingDto {

    private Long id;
    private Long courseId;
    private String courseCode;
    private String courseName;
    private Integer credits;
    private Long lecturerId;
    private String lecturerName;
    private Long assistantId;
    private String assistantName;
    private String academicYear;
    private SemesterType semester;
    private String classCode;
    private String room;
    private Integer maxStudents;
    private Integer currentEnrolled;
    private Double avgAttendance;
    private boolean isOpen;
}