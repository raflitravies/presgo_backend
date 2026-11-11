package com.presgo.event;

import com.presgo.event.dto.*;

import java.util.List;

public interface EventService {

    EventDto create(Long userId, CreateEventRequest request);
    List<EventDto> getAll(String role);
    EventDto getById(Long id);
    EventDto update(Long id, Long userId, CreateEventRequest request);
    void delete(Long id);
}