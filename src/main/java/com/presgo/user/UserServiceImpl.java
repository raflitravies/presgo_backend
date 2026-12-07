package com.presgo.user;

import com.presgo.common.exception.BadRequestException;
import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.user.dto.CreateUserRequest;
import com.presgo.user.dto.UpdateProfileRequest;
import com.presgo.user.dto.UserProfileDto;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class UserServiceImpl implements UserService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Override
    public UserProfileDto getProfile(Long userId) {
        User user = findUserById(userId);
        return mapToDto(user);
    }

    @Override
    public UserProfileDto updateProfile(Long userId, UpdateProfileRequest request) {
        User user = findUserById(userId);

        if (request.getFullName() != null) user.setFullName(request.getFullName().trim());
        if (request.getPhone() != null) user.setPhone(request.getPhone());
        if (request.getPhotoUrl() != null) user.setPhotoUrl(request.getPhotoUrl());

        return mapToDto(userRepository.save(user));
    }

    @Override
    public UserProfileDto createUser(CreateUserRequest request) {
        if (userRepository.existsByNimNip(request.getNimNip())) {
            throw new BadRequestException("NIM/NIP already exists: " + request.getNimNip());
        }
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new BadRequestException("Email already exists: " + request.getEmail());
        }

        User user = User.builder()
                .nimNip(request.getNimNip())
                .email(request.getEmail())
                .fullName(request.getFullName())
                .role(request.getRole())
                .password(passwordEncoder.encode(request.getPassword()))
                .phone(request.getPhone())
                .isActive(true)
                .isFirstLogin(true)
                .build();

        return mapToDto(userRepository.save(user));
    }

    @Override
    public List<UserProfileDto> getAllUsers(Role role) {
        List<User> users = (role != null)
                ? userRepository.findAll().stream()
                .filter(u -> u.getRole() == role)
                .toList()
                : userRepository.findAll();

        return users.stream().map(this::mapToDto).toList();
    }

    @Override
    public UserProfileDto getUserById(Long id) {
        return mapToDto(findUserById(id));
    }

    @Override
    public void toggleUserStatus(Long id) {
        User user = findUserById(id);
        user.setActive(!user.isActive());
        userRepository.save(user);
    }

    @Override
    public void deleteUser(Long id) {
        User user = findUserById(id);
        userRepository.delete(user);
    }

    // ===== PRIVATE HELPERS =====

    private User findUserById(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
    }

    private UserProfileDto mapToDto(User user) {
        return UserProfileDto.builder()
                .id(user.getId())
                .nimNip(user.getNimNip())
                .email(user.getEmail())
                .fullName(user.getFullName())
                .role(user.getRole())
                .photoUrl(user.getPhotoUrl())
                .phone(user.getPhone())
                .isActive(user.isActive())
                .isFirstLogin(user.isFirstLogin())
                .build();
    }
}