package com.presgo.academic.schedule.dto;

import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.NotNull;
import lombok.Data;
import java.time.LocalDate;
import java.time.LocalTime;

@Data
public class CreateRescheduleScheduleRequest {
    @NotNull(message = "Offering ID is required")    private Long offeringId;
    @NotNull(message = "Original date is required")  private LocalDate originalDate;
    @NotNull(message = "New date is required")       private LocalDate newDate;
    @NotNull(message = "Start time is required")     private LocalTime startTime;
    @NotNull(message = "End time is required")       private LocalTime endTime;
    private String room;

    @JsonIgnore
    @AssertTrue(message = "End time must be after start time")
    public boolean isEndAfterStart() {
        return startTime == null || endTime == null || endTime.isAfter(startTime);
    }
}