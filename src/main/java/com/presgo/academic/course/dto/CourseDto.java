package com.presgo.academic.course.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class CourseDto {

    private Long id;
    private String code;
    private String name;
    private Integer credits;
    private Integer semesterOffered;
    private String description;
    private Long facultyId;
    private String facultyName;
    private boolean isActive;
}