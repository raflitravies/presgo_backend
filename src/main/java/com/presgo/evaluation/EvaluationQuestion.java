package com.presgo.evaluation;

import com.presgo.common.BaseEntity;
import jakarta.persistence.*;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "evaluation_questions")
public class EvaluationQuestion extends BaseEntity {

    @Column(name = "number", nullable = false)
    private Integer number;

    @Column(name = "text", nullable = false, columnDefinition = "TEXT")
    private String text;

    @Column(name = "is_comment", columnDefinition = "bit(1) default 0")
    private boolean isComment = false;
}