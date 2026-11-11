package com.presgo.advisor.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Getter
@Setter
public class CreateAppointmentRequest {

    @NotNull(message = "Scheduled time is required")
    private LocalDateTime scheduledAt;

    @NotBlank(message = "Topic is required")
    private String topic;
}