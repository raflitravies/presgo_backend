package com.presgo.evaluation.dto;

import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
public class EvaluationCourseDto {

    private Long offeringId;
    private String courseCode;
    private String courseName;
    private String classCode;
    private List<EvaluationLecturerDto> lecturers;
    private List<EvaluationQuestionDto> questions;
    private int totalAnswered;
    private int totalRequired;
}