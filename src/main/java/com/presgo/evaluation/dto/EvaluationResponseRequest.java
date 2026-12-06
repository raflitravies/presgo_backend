package com.presgo.evaluation.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class EvaluationResponseRequest {

    @NotNull(message = "Lecturer ID is required")
    private Long lecturerId;

    @NotNull(message = "Question ID is required")
    private Long questionId;

    @Min(value = 1, message = "Rating must be 1-4")
    @Max(value = 4, message = "Rating must be 1-4")
    private Integer rating;
    private String comment;
}