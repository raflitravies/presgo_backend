package com.presgo.academic.grade.dto;

import com.presgo.academic.grade.GradeComponent;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class GradeDto {

    private Long id;
    private Long studentId;
    private String studentName;
    private String studentNimNip;
    private Long offeringId;
    private String courseCode;
    private String courseName;
    private String classCode;
    private GradeComponent component;
    private Double score;
    private Double weight;
    private String letterGrade;
    private Double gradePoint;
    private String updatedByName;
}