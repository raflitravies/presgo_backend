package com.presgo.evaluation.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class EvaluationResultDto {

    private Long lecturerId;
    private String lecturerName;
    private String courseCode;
    private String courseName;
    private String classCode;
    private Integer questionNumber;
    private String questionText;
    private Double averageRating;
    private Long totalResponses;
}