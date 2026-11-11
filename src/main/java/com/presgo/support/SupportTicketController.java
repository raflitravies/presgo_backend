package com.presgo.support;

import com.presgo.common.ApiResponse;
import com.presgo.common.SecurityUtils;
import com.presgo.support.dto.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/support/tickets")
@RequiredArgsConstructor
public class SupportTicketController {

    private final SupportTicketService ticketService;

    @PostMapping
    public ResponseEntity<ApiResponse<SupportTicketDto>> create(
            @Valid @RequestBody CreateTicketRequest request) {
        Long userId = SecurityUtils.getCurrentUserId();
        SupportTicketDto ticket = ticketService.createTicket(userId, request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Ticket created", ticket));
    }

    @GetMapping("/my")
    public ResponseEntity<ApiResponse<List<SupportTicketDto>>> getMyTickets() {
        Long userId = SecurityUtils.getCurrentUserId();
        return ResponseEntity.ok(ApiResponse.ok(ticketService.getMyTickets(userId)));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<SupportTicketDto>> getById(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok(ticketService.getTicketById(id)));
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('STAFF', 'ADMIN')")
    public ResponseEntity<ApiResponse<List<SupportTicketDto>>> getAll() {
        return ResponseEntity.ok(ApiResponse.ok(ticketService.getAllTickets()));
    }

    @PutMapping("/{id}/assign")
    @PreAuthorize("hasAnyRole('STAFF', 'ADMIN')")
    public ResponseEntity<ApiResponse<SupportTicketDto>> assign(
            @PathVariable Long id,
            @Valid @RequestBody AssignTicketRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Ticket assigned",
                ticketService.assignTicket(id, request)));
    }

    @PutMapping("/{id}/status")
    @PreAuthorize("hasAnyRole('STAFF', 'ADMIN')")
    public ResponseEntity<ApiResponse<SupportTicketDto>> updateStatus(
            @PathVariable Long id,
            @Valid @RequestBody UpdateTicketStatusRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Ticket status updated",
                ticketService.updateStatus(id, request)));
    }
}