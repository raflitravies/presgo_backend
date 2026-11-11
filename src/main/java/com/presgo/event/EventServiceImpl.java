package com.presgo.event;

import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.event.dto.*;
import com.presgo.user.User;
import com.presgo.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class EventServiceImpl implements EventService {

    private final EventRepository eventRepository;
    private final UserRepository userRepository;

    @Override
    public EventDto create(Long userId, CreateEventRequest request) {
        User user = findUserById(userId);

        Event event = Event.builder()
                .title(request.getTitle())
                .description(request.getDescription())
                .location(request.getLocation())
                .startAt(request.getStartAt())
                .endAt(request.getEndAt())
                .posterUrl(request.getPosterUrl())
                .organizer(request.getOrganizer())
                .targetRole(request.getTargetRole())
                .createdBy(user)
                .build();

        return mapToDto(eventRepository.save(event));
    }

    @Override
    public List<EventDto> getAll(String role) {
        if (role != null) {
            return eventRepository.findByRole(role)
                    .stream()
                    .map(this::mapToDto)
                    .toList();
        }
        return eventRepository.findAllByOrderByStartAtAsc()
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public EventDto getById(Long id) {
        return mapToDto(findById(id));
    }

    @Override
    public EventDto update(Long id, Long userId, CreateEventRequest request) {
        Event event = findById(id);

        event.setTitle(request.getTitle());
        event.setDescription(request.getDescription());
        event.setLocation(request.getLocation());
        event.setStartAt(request.getStartAt());
        event.setEndAt(request.getEndAt());
        event.setPosterUrl(request.getPosterUrl());
        event.setOrganizer(request.getOrganizer());
        event.setTargetRole(request.getTargetRole());

        return mapToDto(eventRepository.save(event));
    }

    @Override
    public void delete(Long id) {
        eventRepository.delete(findById(id));
    }

    private Event findById(Long id) {
        return eventRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Event not found with id: " + id));
    }

    private User findUserById(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "User not found with id: " + id));
    }

    private EventDto mapToDto(Event event) {
        return EventDto.builder()
                .id(event.getId())
                .title(event.getTitle())
                .description(event.getDescription())
                .location(event.getLocation())
                .startAt(event.getStartAt())
                .endAt(event.getEndAt())
                .posterUrl(event.getPosterUrl())
                .organizer(event.getOrganizer())
                .targetRole(event.getTargetRole())
                .createdByName(event.getCreatedBy() != null
                        ? event.getCreatedBy().getFullName() : null)
                .build();
    }
}