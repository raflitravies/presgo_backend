package com.presgo.support.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class AssignTicketRequest {

    @NotNull(message = "Staff ID is required")
    private Long staffId;
}