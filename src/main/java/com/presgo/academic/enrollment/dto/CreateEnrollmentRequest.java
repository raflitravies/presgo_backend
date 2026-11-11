package com.presgo.academic.enrollment.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CreateEnrollmentRequest {

    @NotNull(message = "Offering ID is required")
    private Long offeringId;
}