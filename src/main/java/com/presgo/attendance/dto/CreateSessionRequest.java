package com.presgo.attendance.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDate;

@Getter
@Setter
public class CreateSessionRequest {

    @NotNull(message = "Offering ID is required")
    private Long offeringId;

    @NotNull(message = "Session date is required")
    private LocalDate sessionDate;

    @NotNull(message = "Week number is required")
    @Min(value = 1, message = "Week number must be between 1 and 16")
    @Max(value = 16, message = "Week number must be between 1 and 16")
    private Integer weekNumber;

    private String topic;
}