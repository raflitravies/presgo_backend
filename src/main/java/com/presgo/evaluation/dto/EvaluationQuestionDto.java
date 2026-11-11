package com.presgo.evaluation.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class EvaluationQuestionDto {

    private Long id;
    private Integer number;
    private String text;
    private boolean isComment;
}