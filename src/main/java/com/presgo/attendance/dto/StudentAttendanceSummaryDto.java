package com.presgo.attendance.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class StudentAttendanceSummaryDto {

    private Long offeringId;
    private String courseCode;
    private String courseName;
    private String classCode;
    private long totalSessions;
    private long totalPresent;
    private long totalAbsent;
    private long totalExcused;
    private long totalSick;
    private double attendancePercentage;
}