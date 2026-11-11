package com.presgo.attendance.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CheckInRequest {

    @NotNull(message = "Session ID is required")
    private Long sessionId;

    @NotBlank(message = "PIN is required")
    private String pin;
}