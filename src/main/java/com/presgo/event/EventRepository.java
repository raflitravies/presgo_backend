package com.presgo.event;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface EventRepository extends JpaRepository<Event, Long> {

    @Query("SELECT e FROM Event e WHERE " +
            "(e.targetRole IS NULL OR e.targetRole = :role) " +
            "ORDER BY e.startAt ASC")
    List<Event> findByRole(@Param("role") String role);

    List<Event> findAllByOrderByStartAtAsc();
}