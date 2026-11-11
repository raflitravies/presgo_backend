package com.presgo.faculty;

import com.presgo.common.BaseEntity;
import jakarta.persistence.*;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "faculties")
public class Faculty extends BaseEntity {

    @Column(name = "code", unique = true, nullable = false)
    private String code;

    @Column(name = "name", nullable = false)
    private String name;

    @Column(name = "dean")
    private String dean;

    @Column(name = "is_active", columnDefinition = "bit(1) default 1")
    private boolean isActive = true;
}