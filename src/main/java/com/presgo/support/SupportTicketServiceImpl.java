package com.presgo.support;

import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.support.dto.*;
import com.presgo.user.User;
import com.presgo.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class SupportTicketServiceImpl implements SupportTicketService {

    private final SupportTicketRepository ticketRepository;
    private final UserRepository userRepository;

    @Override
    public SupportTicketDto createTicket(Long userId, CreateTicketRequest request) {
        User user = findUserById(userId);

        SupportTicket ticket = SupportTicket.builder()
                .createdBy(user)
                .category(request.getCategory())
                .subject(request.getSubject())
                .description(request.getDescription())
                .status(TicketStatus.OPEN)
                .build();

        return mapToDto(ticketRepository.save(ticket));
    }

    @Override
    public List<SupportTicketDto> getMyTickets(Long userId) {
        return ticketRepository.findByCreatedById(userId)
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public SupportTicketDto getTicketById(Long id) {
        return mapToDto(findById(id));
    }

    @Override
    public List<SupportTicketDto> getAllTickets() {
        return ticketRepository.findAllByOrderByCreatedAtDesc()
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public SupportTicketDto assignTicket(Long ticketId, AssignTicketRequest request) {
        SupportTicket ticket = findById(ticketId);
        User staff = findUserById(request.getStaffId());

        ticket.setAssignedTo(staff);
        ticket.setStatus(TicketStatus.IN_PROGRESS);

        return mapToDto(ticketRepository.save(ticket));
    }

    @Override
    public SupportTicketDto updateStatus(Long ticketId, UpdateTicketStatusRequest request) {
        SupportTicket ticket = findById(ticketId);
        ticket.setStatus(request.getStatus());

        if (request.getStatus() == TicketStatus.RESOLVED
                || request.getStatus() == TicketStatus.CLOSED) {
            ticket.setResolvedAt(LocalDateTime.now());
        }

        return mapToDto(ticketRepository.save(ticket));
    }

    private SupportTicket findById(Long id) {
        return ticketRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Ticket not found with id: " + id));
    }

    private User findUserById(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "User not found with id: " + id));
    }

    private SupportTicketDto mapToDto(SupportTicket ticket) {
        return SupportTicketDto.builder()
                .id(ticket.getId())
                .createdById(ticket.getCreatedBy().getId())
                .createdByName(ticket.getCreatedBy().getFullName())
                .category(ticket.getCategory())
                .subject(ticket.getSubject())
                .description(ticket.getDescription())
                .status(ticket.getStatus())
                .assignedToId(ticket.getAssignedTo() != null
                        ? ticket.getAssignedTo().getId() : null)
                .assignedToName(ticket.getAssignedTo() != null
                        ? ticket.getAssignedTo().getFullName() : null)
                .resolvedAt(ticket.getResolvedAt())
                .build();
    }
}