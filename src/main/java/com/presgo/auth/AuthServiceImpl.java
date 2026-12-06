package com.presgo.auth;

import com.presgo.auth.dto.AuthResponse;
import com.presgo.auth.dto.ChangePasswordRequest;
import com.presgo.auth.dto.LoginRequest;
import com.presgo.common.exception.BadRequestException;
import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.common.exception.UnauthorizedException;
import com.presgo.user.User;
import com.presgo.user.UserRepository;
import io.jsonwebtoken.JwtException;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class AuthServiceImpl implements AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final TokenBlacklistService tokenBlacklistService;

    @Override
    public AuthResponse login(LoginRequest request) {
        User user = userRepository.findByNimNip(request.getNimNip())
                .orElseThrow(() -> new UnauthorizedException("Invalid NIM/NIP or password"));

        if (!user.isActive()) {
            throw new UnauthorizedException("Account is inactive. Please contact admin.");
        }

        if (!passwordEncoder.matches(request.getPassword(), user.getPassword())) {
            throw new UnauthorizedException("Invalid NIM/NIP or password");
        }

        String token = jwtService.generateToken(user);
        String refreshToken = jwtService.generateRefreshToken(user);

        return AuthResponse.builder()
                .token(token)
                .refreshToken(refreshToken)
                .userId(user.getId())
                .nimNip(user.getNimNip())
                .fullName(user.getFullName())
                .email(user.getEmail())
                .role(user.getRole())
                .isFirstLogin(user.isFirstLogin())
                .build();
    }

    @Override
    public AuthResponse refreshToken(String refreshToken) {
        String email;
        try {
            if (!"refresh".equals(jwtService.extractType(refreshToken))) {
                throw new UnauthorizedException("Invalid refresh token");
            }
            email = jwtService.extractEmail(refreshToken);
        } catch (JwtException | IllegalArgumentException e) {
            throw new UnauthorizedException("Refresh token expired or invalid. Please login again.");
        }

        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new UnauthorizedException("Invalid refresh token"));

        if (!jwtService.isTokenValid(refreshToken, email)) {
            throw new UnauthorizedException("Refresh token expired. Please login again.");
        }

        String newToken = jwtService.generateToken(user);
        String newRefreshToken = jwtService.generateRefreshToken(user);

        return AuthResponse.builder()
                .token(newToken)
                .refreshToken(newRefreshToken)
                .userId(user.getId())
                .nimNip(user.getNimNip())
                .fullName(user.getFullName())
                .email(user.getEmail())
                .role(user.getRole())
                .isFirstLogin(user.isFirstLogin())
                .build();
    }

    @Override
    @Transactional
    public AuthResponse changePassword(Long userId, ChangePasswordRequest request) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        if (!passwordEncoder.matches(request.getOldPassword(), user.getPassword())) {
            throw new BadRequestException("Old password is incorrect");
        }

        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        user.setFirstLogin(false);
        User updatedUser = userRepository.saveAndFlush(user);

        String token = jwtService.generateToken(updatedUser);
        String refreshToken = jwtService.generateRefreshToken(updatedUser);

        return AuthResponse.builder()
                .token(token)
                .refreshToken(refreshToken)
                .userId(updatedUser.getId())
                .nimNip(updatedUser.getNimNip())
                .fullName(updatedUser.getFullName())
                .email(updatedUser.getEmail())
                .role(updatedUser.getRole())
                .isFirstLogin(updatedUser.isFirstLogin())
                .build();
    }

    @Override
    public void logout(String token) {
        long remainingExpiration = jwtService.getRemainingExpirationMillis(token);
        tokenBlacklistService.blacklistToken(token, remainingExpiration);
    }
}