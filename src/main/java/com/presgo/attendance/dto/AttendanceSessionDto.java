package com.presgo.attendance.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Getter
@Builder
public class AttendanceSessionDto {

    private Long id;
    private Long offeringId;
    private String courseCode;
    private String courseName;
    private String classCode;
    private LocalDate sessionDate;
    private Integer weekNumber;
    private String topic;
    private String pin;
    private String qrToken;
    private LocalDateTime openedAt;
    private LocalDateTime closedAt;
    private boolean isOpen;
    private long totalPresent;
    private long totalAbsent;
}