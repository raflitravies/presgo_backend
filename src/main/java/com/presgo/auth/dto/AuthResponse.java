package com.presgo.auth.dto;

import com.presgo.user.Role;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class AuthResponse {

    private String token;
    private String refreshToken;
    private Long userId;
    private String nimNip;
    private String fullName;
    private String email;
    private Role role;
    private boolean isFirstLogin;
}