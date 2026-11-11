package com.presgo.profile.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CreateStaffProfileRequest {

    @NotNull(message = "User ID is required")
    private Long userId;

    @NotNull(message = "Faculty ID is required")
    private Long facultyId;

    private String unit;
    private String position;
}