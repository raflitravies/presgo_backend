package com.presgo.academic.schedule;

import com.presgo.academic.course.CourseOffering;
import com.presgo.common.BaseEntity;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDate;
import java.time.LocalTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "schedules")
public class Schedule extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "offering_id", nullable = false)
    private CourseOffering offering;

    @Enumerated(EnumType.STRING)
    @Column(name = "type", nullable = false)
    private ScheduleType type;

    // Untuk CLASS & PRACTICUM (recurring)
    @Column(name = "day_of_week")
    private Integer dayOfWeek; // 1=Senin, 2=Selasa, ..., 7=Minggu

    // Untuk EXAM (one-time)
    @Column(name = "exam_date")
    private LocalDate examDate;

    // Untuk RESCHEDULE (one-time replacement)
    @Column(name = "specific_date")
    private LocalDate specificDate;

    @Column(name = "original_date")
    private LocalDate originalDate;

    @Column(name = "start_time")
    private LocalTime startTime;

    @Column(name = "end_time")
    private LocalTime endTime;

    @Column(name = "room")
    private String room;
}