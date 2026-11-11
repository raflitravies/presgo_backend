package com.presgo.profile;

import com.presgo.profile.dto.*;

public interface ProfileService {

    StudentProfileDto createStudentProfile(CreateStudentProfileRequest request);
    StudentProfileDto getStudentProfile(Long userId);
    StudentProfileDto updateStudentProfile(Long userId, CreateStudentProfileRequest request);

    LecturerProfileDto createLecturerProfile(CreateLecturerProfileRequest request);
    LecturerProfileDto getLecturerProfile(Long userId);
    LecturerProfileDto updateLecturerProfile(Long userId, CreateLecturerProfileRequest request);

    StaffProfileDto createStaffProfile(CreateStaffProfileRequest request);
    StaffProfileDto getStaffProfile(Long userId);
    StaffProfileDto updateStaffProfile(Long userId, CreateStaffProfileRequest request);
}