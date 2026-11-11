package com.presgo.faculty.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class DepartmentDto {

    private Long id;
    private String code;
    private String name;
    private Long facultyId;
    private String facultyName;
    private boolean isActive;
}