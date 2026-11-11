package com.presgo.support.dto;

import com.presgo.support.TicketStatus;
import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class SupportTicketDto {

    private Long id;
    private Long createdById;
    private String createdByName;
    private String category;
    private String subject;
    private String description;
    private TicketStatus status;
    private Long assignedToId;
    private String assignedToName;
    private LocalDateTime resolvedAt;
}