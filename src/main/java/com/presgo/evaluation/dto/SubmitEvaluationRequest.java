package com.presgo.evaluation.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

import java.util.List;

@Getter
@Setter
public class SubmitEvaluationRequest {

    @NotNull(message = "Offering ID is required")
    private Long offeringId;

    @NotEmpty(message = "Responses are required")
    @Valid
    private List<EvaluationResponseRequest> responses;
}