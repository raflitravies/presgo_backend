package com.presgo.profile.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class LecturerProfileDto {

    private Long userId;
    private String nimNip;
    private String fullName;
    private String email;
    private String phone;
    private String photoUrl;
    private Long facultyId;
    private String facultyName;
    private Long departmentId;
    private String departmentName;
    private String specialization;
    private String academicTitle;
}