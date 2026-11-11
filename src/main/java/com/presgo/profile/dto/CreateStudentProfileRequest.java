package com.presgo.profile.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CreateStudentProfileRequest {

    @NotNull(message = "User ID is required")
    private Long userId;

    @NotNull(message = "Faculty ID is required")
    private Long facultyId;

    @NotNull(message = "Department ID is required")
    private Long departmentId;

    @NotNull(message = "Batch year is required")
    private Integer batchYear;
}