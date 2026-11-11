package com.presgo.evaluation.dto;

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

    private Integer rating;
    private String comment;
}