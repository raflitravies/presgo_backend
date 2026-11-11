package com.presgo.academic.enrollment.dto;

import com.presgo.academic.enrollment.EnrollmentStatus;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class EnrollmentDto {

    private Long id;
    private Long studentId;
    private String studentName;
    private String studentNimNip;
    private Long offeringId;
    private String courseCode;
    private String courseName;
    private String classCode;
    private String academicYear;
    private String semester;
    private EnrollmentStatus status;
    private String note;
    private Long approvedById;
    private String approvedByName;
}