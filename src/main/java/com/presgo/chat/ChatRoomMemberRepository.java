package com.presgo.chat;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ChatRoomMemberRepository extends JpaRepository<ChatRoomMember, Long> {

    List<ChatRoomMember> findByUserId(Long userId);

    List<ChatRoomMember> findByRoomId(Long roomId);

    Optional<ChatRoomMember> findByRoomIdAndUserId(Long roomId, Long userId);

    boolean existsByRoomIdAndUserId(Long roomId, Long userId);

    @Query("SELECT crm FROM ChatRoomMember crm " +
            "JOIN crm.room cr " +
            "WHERE crm.user.id = :userId " +
            "ORDER BY cr.lastMessageAt DESC NULLS LAST")
    List<ChatRoomMember> findByUserIdOrderByRoomLastMessageAtDesc(@Param("userId") Long userId);
}