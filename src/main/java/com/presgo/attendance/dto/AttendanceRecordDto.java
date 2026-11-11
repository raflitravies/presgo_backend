package com.presgo.attendance.dto;

import com.presgo.attendance.AttendanceStatus;
import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class AttendanceRecordDto {

    private Long id;
    private Long sessionId;
    private Integer weekNumber;
    private Long studentId;
    private String studentName;
    private String studentNimNip;
    private AttendanceStatus status;
    private LocalDateTime checkedAt;
    private String note;
}