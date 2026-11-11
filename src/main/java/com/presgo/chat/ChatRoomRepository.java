package com.presgo.chat;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface ChatRoomRepository extends JpaRepository<ChatRoom, Long> {

    Optional<ChatRoom> findByOfferingId(Long offeringId);

    boolean existsByOfferingId(Long offeringId);

    @Query("SELECT COUNT(cr) > 0 FROM ChatRoom cr " +
            "JOIN ChatRoomMember crm1 ON crm1.room.id = cr.id " +
            "JOIN ChatRoomMember crm2 ON crm2.room.id = cr.id " +
            "WHERE cr.type = com.presgo.chat.ChatRoomType.PERSONAL_ADVISOR " +
            "AND crm1.user.id = :studentId " +
            "AND crm2.user.id = :advisorId")
    boolean existsByAdvisorAndStudent(@Param("studentId") Long studentId,
                                      @Param("advisorId") Long advisorId);
}