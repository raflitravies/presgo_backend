package com.presgo.academic.course;

import com.presgo.common.BaseEntity;
import com.presgo.faculty.Faculty;
import jakarta.persistence.*;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "courses")
public class Course extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "faculty_id", nullable = false)
    private Faculty faculty;

    @Column(name = "code", unique = true, nullable = false)
    private String code;

    @Column(name = "name", nullable = false)
    private String name;

    @Column(name = "credits", nullable = false)
    private Integer credits;

    @Column(name = "semester_offered")
    private Integer semesterOffered;

    @Column(name = "description")
    private String description;

    @Column(name = "is_active", columnDefinition = "bit(1) default 1")
    private boolean isActive = true;
}