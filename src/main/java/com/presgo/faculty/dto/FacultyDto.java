package com.presgo.faculty.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class FacultyDto {

    private Long id;
    private String code;
    private String name;
    private String dean;
    private boolean isActive;
}