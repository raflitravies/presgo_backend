package com.presgo.auth.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class LoginRequest {

    @NotBlank(message = "NIM/NIP is required")
    private String nimNip;

    @NotBlank(message = "Password is required")
    private String password;
}