package com.presgo.user;

import com.presgo.user.dto.CreateUserRequest;
import com.presgo.user.dto.UpdateProfileRequest;
import com.presgo.user.dto.UserProfileDto;

import java.util.List;

public interface UserService {

    UserProfileDto getProfile(Long userId);

    UserProfileDto updateProfile(Long userId, UpdateProfileRequest request);

    // Admin only
    UserProfileDto createUser(CreateUserRequest request);

    List<UserProfileDto> getAllUsers(Role role);

    UserProfileDto getUserById(Long id);

    void toggleUserStatus(Long id);

    void deleteUser(Long id);
}