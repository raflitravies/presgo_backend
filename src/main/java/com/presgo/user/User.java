package com.presgo.user;

import com.presgo.common.BaseEntity;
import jakarta.persistence.*;
import lombok.*;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "users")
public class User extends BaseEntity {

    @Column(name = "nim_nip", unique = true, nullable = false)
    private String nimNip;

    @Column(name = "email", unique = true, nullable = false)
    private String email;

    @Column(name = "password", nullable = false)
    private String password;

    @Column(name = "full_name", nullable = false)
    private String fullName;

    @Enumerated(EnumType.STRING)
    @Column(name = "role", nullable = false)
    private Role role;

    @Column(name = "photo_url")
    private String photoUrl;

    @Column(name = "phone")
    private String phone;

    @Column(name = "is_active", columnDefinition = "bit(1) default 1")
    private boolean isActive = true;

    @Column(name = "is_first_login", columnDefinition = "bit(1) default 1")
    private boolean isFirstLogin = true;

    @Column(name = "favourite_menus", length = 500)
    private String favouriteMenus;
}