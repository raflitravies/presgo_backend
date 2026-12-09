package com.presgo.evaluation.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class EvaluationResponseRequest {

    /**
     * Optional: the lecturer is derived from the offering. Kept so existing
     * clients that do send it still work.
     */
    private Long lecturerId;

    @NotNull(message = "Question ID is required")
    private Long questionId;

    /** 1-5. The Flutter client sends this field name. */
    @Min(value = 1, message = "Rating must be 1-5")
    @Max(value = 5, message = "Rating must be 1-5")
    private Integer score;

    /** Legacy alias for {@link #score}; accepted when score is absent. */
    private Integer rating;

    private String comment;

    /** The effective rating, whichever field the caller used. */
    public Integer getEffectiveRating() {
        return score != null ? score : rating;
    }
}
