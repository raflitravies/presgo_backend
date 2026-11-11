package com.presgo.academic.schedule.dto;

import com.presgo.academic.schedule.ScheduleType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalTime;

@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ScheduleDto {

    private Long id;
    private Long offeringId;
    private String courseCode;
    private String courseName;
    private String classCode;
    private String lecturerName;
    private ScheduleType type;
    private Integer dayOfWeek;
    private String dayName;
    private LocalDate examDate;

    private LocalDate specificDate;
    private LocalDate originalDate;

    private LocalTime startTime;
    private LocalTime endTime;
    private String room;
}