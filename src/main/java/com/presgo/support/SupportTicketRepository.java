package com.presgo.support;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SupportTicketRepository extends JpaRepository<SupportTicket, Long> {

    List<SupportTicket> findByCreatedById(Long userId);

    List<SupportTicket> findByStatus(TicketStatus status);

    List<SupportTicket> findByAssignedToId(Long staffId);

    List<SupportTicket> findAllByOrderByCreatedAtDesc();
}