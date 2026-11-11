package com.presgo.academic.schedule.dto;

import lombok.Data;
import java.time.LocalDate;
import java.time.LocalTime;

@Data
public class CreateRescheduleScheduleRequest {
    private Long offeringId;
    private LocalDate originalDate;
    private LocalDate newDate;
    private LocalTime startTime;
    private LocalTime endTime;
    private String room;
}