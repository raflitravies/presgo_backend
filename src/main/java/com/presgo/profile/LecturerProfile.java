package com.presgo.profile;

import com.presgo.common.BaseEntity;
import com.presgo.faculty.Department;
import com.presgo.faculty.Faculty;
import com.presgo.user.User;
import jakarta.persistence.*;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "lecturer_profiles")
public class LecturerProfile extends BaseEntity {

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false, unique = true)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "faculty_id", nullable = false)
    private Faculty faculty;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "department_id", nullable = false)
    private Department department;

    @Column(name = "specialization")
    private String specialization;

    @Column(name = "academic_title")
    private String academicTitle;
}