package com.presgo.academic.course;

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
@Table(name = "course_offerings")
public class CourseOffering extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "course_id", nullable = false)
    private Course course;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "lecturer_id", nullable = false)
    private User lecturer;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "assistant_id")
    private User assistant;

    @Column(name = "academic_year", nullable = false)
    private String academicYear;

    @Column(name = "semester", nullable = false)
    @Enumerated(EnumType.STRING)
    private SemesterType semester;

    @Column(name = "class_code", nullable = false)
    private String classCode;

    @Column(name = "room")
    private String room;

    @Column(name = "max_students")
    private Integer maxStudents = 40;

    @Column(name = "current_enrolled")
    private Integer currentEnrolled = 0;

    @Column(name = "is_open", columnDefinition = "bit(1) default 1")
    private boolean isOpen = true;
}