package com.presgo.attendance.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class QrCheckInRequest {

    @NotBlank(message = "QR token is required")
    private String qrToken;
}