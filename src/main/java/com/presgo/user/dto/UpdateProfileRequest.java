package com.presgo.user.dto;

import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class UpdateProfileRequest {

    @Size(min = 1, max = 100, message = "Full name must be 1-100 characters")
    @Pattern(regexp = ".*\\S.*", message = "Full name must not be blank")
    private String fullName;

    @Pattern(regexp = "^(\\+?[0-9]{8,15})?$", message = "Phone number is invalid")
    private String phone;

    @Size(max = 255)
    private String photoUrl;
}