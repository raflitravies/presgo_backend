package com.presgo.chat;

import com.presgo.academic.course.CourseOffering;
import com.presgo.common.BaseEntity;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@Entity
@Table(name = "chat_rooms")
public class ChatRoom extends BaseEntity {

    @Enumerated(EnumType.STRING)
    @Column(name = "type", nullable = false)
    private ChatRoomType type;

    @Column(name = "name", nullable = false)
    private String name;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "offering_id")
    private CourseOffering offering;

    @Builder.Default
    @Column(name = "is_active", columnDefinition = "bit(1) default 1")
    private boolean isActive = true;

    @Column(name = "last_message_at")
    private LocalDateTime lastMessageAt;
}