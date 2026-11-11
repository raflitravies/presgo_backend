package com.presgo.advisor.dto;

import com.presgo.advisor.AppointmentStatus;
import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class AppointmentDto {

    private Long id;
    private Long studentId;
    private String studentName;
    private Long advisorId;
    private String advisorName;
    private LocalDateTime scheduledAt;
    private String topic;
    private AppointmentStatus status;
    private String notes;
}