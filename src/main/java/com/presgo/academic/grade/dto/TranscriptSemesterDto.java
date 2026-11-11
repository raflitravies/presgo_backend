package com.presgo.academic.grade.dto;

import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
public class TranscriptSemesterDto {

    private String academicYear;
    private String semester;
    private List<TranscriptCourseDto> courses;
    private Double semesterGpa;
    private Integer semesterCredits;
}