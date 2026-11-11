package com.presgo.evaluation.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class EvaluationLecturerDto {

    private Long lecturerId;
    private String lecturerName;
    private String academicTitle;
}