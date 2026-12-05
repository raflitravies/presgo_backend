package com.presgo.academic.grade;

import com.presgo.academic.course.CourseOffering;
import com.presgo.common.BaseEntity;
import com.presgo.user.User;
import jakarta.persistence.*;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "grades")
public class Grade extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "student_id", nullable = false)
    private User student;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "offering_id", nullable = false)
    private CourseOffering offering;

    @Enumerated(EnumType.STRING)
    @Column(name = "component", nullable = false)
    private GradeComponent component;

    @Column(name = "score")
    private Double score;

    @Column(name = "weight")
    private Double weight;

    @Column(name = "letter_grade")
    private String letterGrade;

    @Column(name = "grade_point")
    private Double gradePoint;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "updated_by")
    private User updatedBy;
}