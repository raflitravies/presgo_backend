package com.presgo.profile.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class StaffProfileDto {

    private Long userId;
    private String nimNip;
    private String fullName;
    private String email;
    private String phone;
    private String photoUrl;
    private Long facultyId;
    private String facultyName;
    private String unit;
    private String position;
}