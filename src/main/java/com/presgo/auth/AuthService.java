package com.presgo.auth;

import com.presgo.auth.dto.AuthResponse;
import com.presgo.auth.dto.ChangePasswordRequest;
import com.presgo.auth.dto.LoginRequest;

public interface AuthService {
    AuthResponse login(LoginRequest request);
    AuthResponse refreshToken(String refreshToken);
    AuthResponse changePassword(Long userId, ChangePasswordRequest request);
    void logout(String token);
}