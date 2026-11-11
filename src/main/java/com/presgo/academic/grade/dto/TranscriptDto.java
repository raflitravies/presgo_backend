package com.presgo.academic.grade.dto;

import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
public class TranscriptDto {

    private Long studentId;
    private String studentName;
    private String studentNimNip;
    private List<TranscriptSemesterDto> semesters;
    private Double cumulativeGpa;
    private Integer totalCredits;
}