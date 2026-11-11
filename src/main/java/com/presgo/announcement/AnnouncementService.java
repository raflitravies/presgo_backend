package com.presgo.announcement;

import com.presgo.announcement.dto.*;

import java.util.List;

public interface AnnouncementService {

    AnnouncementDto create(Long userId, CreateAnnouncementRequest request);
    List<AnnouncementDto> getAll(String role);
    AnnouncementDto getById(Long id);
    AnnouncementDto update(Long id, Long userId, CreateAnnouncementRequest request);
    void delete(Long id);
}