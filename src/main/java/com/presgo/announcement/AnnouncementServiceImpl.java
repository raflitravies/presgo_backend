package com.presgo.announcement;

import com.presgo.announcement.dto.*;
import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.user.User;
import com.presgo.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class AnnouncementServiceImpl implements AnnouncementService {

    private final AnnouncementRepository announcementRepository;
    private final UserRepository userRepository;

    @Override
    public AnnouncementDto create(Long userId, CreateAnnouncementRequest request) {
        User user = findUserById(userId);

        Announcement announcement = Announcement.builder()
                .title(request.getTitle())
                .content(request.getContent())
                .category(request.getCategory())
                .targetRole(normalizeTargetRole(request.getTargetRole()))
                .publishedAt(LocalDateTime.now())
                .expiresAt(request.getExpiresAt())
                .createdBy(user)
                .build();

        return mapToDto(announcementRepository.save(announcement));
    }

    @Override
    public List<AnnouncementDto> getAll(String role) {
        if (role != null) {
            return announcementRepository
                    .findActiveByRole(role, LocalDateTime.now())
                    .stream()
                    .map(this::mapToDto)
                    .toList();
        }
        return announcementRepository.findAllByOrderByCreatedAtDesc()
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public AnnouncementDto getById(Long id) {
        return mapToDto(findById(id));
    }

    @Override
    public AnnouncementDto update(Long id, Long userId, CreateAnnouncementRequest request) {
        Announcement announcement = findById(id);

        announcement.setTitle(request.getTitle());
        announcement.setContent(request.getContent());
        announcement.setCategory(request.getCategory());
        announcement.setTargetRole(normalizeTargetRole(request.getTargetRole()));
        announcement.setExpiresAt(request.getExpiresAt());

        return mapToDto(announcementRepository.save(announcement));
    }

    private String normalizeTargetRole(String targetRole) {
        if (targetRole == null || targetRole.isBlank() || "ALL".equalsIgnoreCase(targetRole.trim())) {
            return null;
        }
        return targetRole.trim().toUpperCase();
    }

    @Override
    public void delete(Long id) {
        announcementRepository.delete(findById(id));
    }

    private Announcement findById(Long id) {
        return announcementRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Announcement not found with id: " + id));
    }

    private User findUserById(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "User not found with id: " + id));
    }

    private AnnouncementDto mapToDto(Announcement announcement) {
        return AnnouncementDto.builder()
                .id(announcement.getId())
                .title(announcement.getTitle())
                .content(announcement.getContent())
                .category(announcement.getCategory())
                .targetRole(announcement.getTargetRole())
                .publishedAt(announcement.getPublishedAt())
                .expiresAt(announcement.getExpiresAt())
                .createdByName(announcement.getCreatedBy() != null
                        ? announcement.getCreatedBy().getFullName() : null)
                .build();
    }
}