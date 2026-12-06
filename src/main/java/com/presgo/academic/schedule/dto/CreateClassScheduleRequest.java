package com.presgo.academic.schedule.dto;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.presgo.academic.schedule.ScheduleType;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

import java.time.LocalTime;

@Getter
@Setter
public class CreateClassScheduleRequest {

    @NotNull(message = "Offering ID is required")
    private Long offeringId;

    @NotNull(message = "Type is required")
    private ScheduleType type;

    @NotNull(message = "Day of week is required")
    @Min(1) @Max(7)
    private Integer dayOfWeek;

    @JsonIgnore
    @AssertTrue(message = "End time must be after start time")
    public boolean isEndAfterStart() {
        return startTime == null || endTime == null || endTime.isAfter(startTime);
    }

    @NotNull(message = "Start time is required")
    private LocalTime startTime;

    @NotNull(message = "End time is required")
    private LocalTime endTime;

    private String room;
}