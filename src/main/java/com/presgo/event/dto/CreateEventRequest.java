package com.presgo.event.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalDateTime;

@Getter
@Setter
public class CreateEventRequest {

    @NotBlank(message = "Title is required")
    private String title;

    private String description;
    private String location;

    @NotNull(message = "Start time is required")
    private LocalDateTime startAt;

    private LocalDateTime endAt;
    private String posterUrl;
    private String organizer;
    private String targetRole;
}