package com.presgo.support;

import com.presgo.support.dto.*;

import java.util.List;

public interface SupportTicketService {

    // User (all roles)
    SupportTicketDto createTicket(Long userId, CreateTicketRequest request);
    List<SupportTicketDto> getMyTickets(Long userId);
    SupportTicketDto getTicketById(Long id);

    // Staff/Admin
    List<SupportTicketDto> getAllTickets();
    SupportTicketDto assignTicket(Long ticketId, AssignTicketRequest request);
    SupportTicketDto updateStatus(Long ticketId, UpdateTicketStatusRequest request);
}