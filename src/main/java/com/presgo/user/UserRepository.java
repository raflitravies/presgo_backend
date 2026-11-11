package com.presgo.user;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {

    Optional<User> findByNimNip(String nimNip);

    Optional<User> findByEmail(String email);

    boolean existsByNimNip(String nimNip);

    boolean existsByEmail(String email);
}