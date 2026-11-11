package com.presgo.academic.grade.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class TranscriptCourseDto {

    private String courseCode;
    private String courseName;
    private Integer credits;
    private String classCode;
    private Double finalScore;
    private String letterGrade;
    private Double gradePoint;
}