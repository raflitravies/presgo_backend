package com.presgo.attendance;

import com.presgo.academic.course.CourseOffering;
import com.presgo.common.BaseEntity;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "attendance_sessions")
public class AttendanceSession extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "offering_id", nullable = false)
    private CourseOffering offering;

    @Column(name = "session_date", nullable = false)
    private LocalDate sessionDate;

    @Column(name = "week_number", nullable = false)
    private Integer weekNumber;

    @Column(name = "topic")
    private String topic;

    @Column(name = "pin", nullable = false)
    private String pin;

    @Column(name = "qr_token", nullable = false)
    private String qrToken;

    @Column(name = "opened_at")
    private LocalDateTime openedAt;

    @Column(name = "closed_at")
    private LocalDateTime closedAt;

    @Column(name = "is_open", columnDefinition = "bit(1) default 1")
    private boolean isOpen = true;
}