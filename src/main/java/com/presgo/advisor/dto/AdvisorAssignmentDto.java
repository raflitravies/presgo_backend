package com.presgo.advisor.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class AdvisorAssignmentDto {

    private Long id;
    private Long studentId;
    private String studentName;
    private String studentNimNip;
    private Long advisorId;
    private String advisorName;
    private String academicYear;
}