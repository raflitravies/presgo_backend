package com.presgo.user.dto;

import com.presgo.user.Role;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class UserProfileDto {

    private Long id;
    private String nimNip;
    private String email;
    private String fullName;
    private Role role;
    private String photoUrl;
    private String phone;
    private boolean isActive;
    private boolean isFirstLogin;
    private String favouriteMenus;
}