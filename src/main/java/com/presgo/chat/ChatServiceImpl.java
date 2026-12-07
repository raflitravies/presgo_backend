package com.presgo.chat;

import com.presgo.academic.course.CourseOffering;
import com.presgo.academic.course.CourseOfferingRepository;
import com.presgo.academic.enrollment.Enrollment;
import com.presgo.academic.enrollment.EnrollmentRepository;
import com.presgo.advisor.AdvisorAssignment;
import com.presgo.advisor.AdvisorAssignmentRepository;
import com.presgo.chat.dto.*;
import com.presgo.common.exception.BadRequestException;
import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.user.User;
import com.presgo.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.Comparator;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ChatServiceImpl implements ChatService {

    private final ChatRoomRepository roomRepository;
    private final ChatRoomMemberRepository memberRepository;
    private final ChatMessageRepository messageRepository;
    private final CourseOfferingRepository offeringRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final UserRepository userRepository;
    private final AdvisorAssignmentRepository assignmentRepository;
    private final StringRedisTemplate redisTemplate;

    @Override
    @Transactional
    public void createCourseGroupRoom(Long offeringId, String courseName, String classCode) {
        if (roomRepository.existsByOfferingId(offeringId)) {
            return;
        }

        CourseOffering offering = offeringRepository.findById(offeringId)
                .orElseThrow(() -> new ResourceNotFoundException("Offering not found"));

        ChatRoom room = ChatRoom.builder()
                .type(ChatRoomType.GROUP_COURSE)
                .name(courseName + " - " + classCode)
                .offering(offering)
                .isActive(true)
                .build();

        ChatRoom saved = roomRepository.save(room);

        ChatRoomMember lecturerMember = ChatRoomMember.builder()
                .room(saved)
                .user(offering.getLecturer())
                .build();
        memberRepository.save(lecturerMember);

        if (offering.getAssistant() != null) {
            ChatRoomMember assistantMember = ChatRoomMember.builder()
                    .room(saved)
                    .user(offering.getAssistant())
                    .build();
            memberRepository.save(assistantMember);
        }
    }

    @Override
    @Transactional
    public void addMemberToGroupRoom(Long offeringId, Long userId) {
        ChatRoom room = roomRepository.findByOfferingId(offeringId)
                .orElseThrow(() -> new ResourceNotFoundException("Chat room not found for this offering"));

        if (memberRepository.existsByRoomIdAndUserId(room.getId(), userId)) {
            return;
        }

        User user = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        ChatRoomMember member = ChatRoomMember.builder()
                .room(room)
                .user(user)
                .build();

        memberRepository.save(member);
    }

    @Override
    @Transactional
    public void createAdvisorRoom(Long studentId, Long advisorId) {
        User student = userRepository.findById(studentId)
                .orElseThrow(() -> new ResourceNotFoundException("Student not found"));
        User advisor = userRepository.findById(advisorId)
                .orElseThrow(() -> new ResourceNotFoundException("Advisor not found"));

        boolean roomExists = roomRepository.existsByAdvisorAndStudent(studentId, advisorId);
        if (roomExists) {
            return;
        }

        ChatRoom room = ChatRoom.builder()
                .type(ChatRoomType.PERSONAL_ADVISOR)
                .name("Advisor Chat - " + student.getFullName())
                .isActive(true)
                .build();

        ChatRoom saved = roomRepository.save(room);

        memberRepository.save(ChatRoomMember.builder().room(saved).user(student).build());
        memberRepository.save(ChatRoomMember.builder().room(saved).user(advisor).build());
    }

    @Override
    @Transactional
    public List<ChatRoomDto> getMyRooms(Long userId) {
        checkAndCreateMissingAdvisorRoom(userId);
        checkAndCreateMissingCourseRooms(userId);

        List<ChatRoomMember> myMemberships = memberRepository.findByUserIdOrderByRoomLastMessageAtDesc(userId);

        return myMemberships.stream()
                .map(ChatRoomMember::getRoom)
                .filter(ChatRoom::isActive)
                .map(room -> mapToRoomDtoForUser(room, userId))
                .sorted(Comparator.comparing(ChatRoomDto::getLastMessageAt, Comparator.nullsLast(Comparator.reverseOrder())))
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public ChatRoomDto getRoomDetail(Long roomId, Long userId) {
        validateMembership(roomId, userId);

        ChatRoom room = roomRepository.findById(roomId)
                .orElseThrow(() -> new ResourceNotFoundException("Room not found"));

        if (!room.isActive()) {
            throw new BadRequestException("This chat room is no longer active");
        }

        return mapToRoomDtoForUser(room, userId);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ChatMessageDto> getMessages(Long roomId, Long userId) {
        validateMembership(roomId, userId);

        return messageRepository.findByRoomIdOrderByCreatedAtAsc(roomId)
                .stream()
                .map(this::mapToMessageDto)
                .toList();
    }

    @Override
    @Transactional
    public ChatMessageDto sendMessage(Long roomId, Long userId, SendMessageRequest request) {
        validateMembership(roomId, userId);

        String rateLimitKey = "chat:ratelimit:" + roomId + ":" + userId;
        Boolean isAllowed = redisTemplate.opsForValue().setIfAbsent(rateLimitKey, "1", Duration.ofSeconds(1));
        if (Boolean.FALSE.equals(isAllowed)) {
            throw new BadRequestException("You are sending messages too fast. Please wait a moment.");
        }

        ChatRoom room = roomRepository.findById(roomId)
                .orElseThrow(() -> new ResourceNotFoundException("Room not found"));

        if (!room.isActive()) {
            throw new BadRequestException("This chat room is no longer active");
        }

        User sender = userRepository.findById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        ChatMessage message = ChatMessage.builder()
                .room(room)
                .sender(sender)
                .content(request.getContent())
                .build();

        ChatMessage savedMessage = messageRepository.save(message);

        room.setLastMessageAt(savedMessage.getCreatedAt());
        roomRepository.save(room);

        memberRepository.findByRoomIdAndUserId(roomId, userId).ifPresent(member -> {
            member.setLastReadAt(savedMessage.getCreatedAt());
            memberRepository.save(member);
        });

        return mapToMessageDto(savedMessage);
    }

    @Override
    @Transactional
    public void markAsRead(Long roomId, Long userId) {
        validateMembership(roomId, userId);

        ChatRoomMember member = memberRepository.findByRoomIdAndUserId(roomId, userId)
                .orElseThrow(() -> new ResourceNotFoundException("Member not found"));

        member.setLastReadAt(LocalDateTime.now());
        memberRepository.save(member);
    }

    private void checkAndCreateMissingAdvisorRoom(Long userId) {
        assignmentRepository.findByStudentId(userId).ifPresent(assignment -> {
            createAdvisorRoom(assignment.getStudent().getId(), assignment.getAdvisor().getId());
        });

        List<AdvisorAssignment> adviseeAssignments = assignmentRepository.findByAdvisorId(userId);
        for (AdvisorAssignment assignment : adviseeAssignments) {
            createAdvisorRoom(assignment.getStudent().getId(), assignment.getAdvisor().getId());
        }
    }

    private void checkAndCreateMissingCourseRooms(Long userId) {
        List<CourseOffering> lecturerOfferings = offeringRepository.findByLecturerId(userId);
        for (CourseOffering offering : lecturerOfferings) {
            ensureRoomAndMemberExists(offering, userId);
        }

        List<Enrollment> studentEnrollments = enrollmentRepository.findByStudentId(userId);
        for (Enrollment enrollment : studentEnrollments) {
            CourseOffering offering = enrollment.getOffering();
            if (offering != null) {
                ensureRoomAndMemberExists(offering, userId);
            }
        }
    }

    private void ensureRoomAndMemberExists(CourseOffering offering, Long userId) {
        ChatRoom room = roomRepository.findByOfferingId(offering.getId()).orElseGet(() -> {
            ChatRoom newRoom = ChatRoom.builder()
                    .type(ChatRoomType.GROUP_COURSE)
                    .name(offering.getCourse().getName() + " - " + offering.getClassCode())
                    .offering(offering)
                    .isActive(true)
                    .build();
            return roomRepository.save(newRoom);
        });

        if (!memberRepository.existsByRoomIdAndUserId(room.getId(), userId)) {
            User user = userRepository.findById(userId).orElse(null);
            if (user != null) {
                memberRepository.save(ChatRoomMember.builder()
                        .room(room)
                        .user(user)
                        .build());
            }
        }
    }

    private void validateMembership(Long roomId, Long userId) {
        if (!memberRepository.existsByRoomIdAndUserId(roomId, userId)) {
            throw new AccessDeniedException("You are not a member of this chat room");
        }
    }

    private ChatRoomDto mapToRoomDtoForUser(ChatRoom room, Long currentUserId) {
        ChatMessage lastMessage = messageRepository.findFirstByRoomIdOrderByCreatedAtDesc(room.getId());

        String displayName = room.getName();

        if (room.getType() == ChatRoomType.PERSONAL_ADVISOR) {
            List<ChatRoomMember> members = memberRepository.findByRoomId(room.getId());
            for (ChatRoomMember m : members) {
                if (!m.getUser().getId().equals(currentUserId)) {
                    displayName = m.getUser().getFullName();
                    break;
                }
            }
        }

        List<ChatRoomMember> allMembers = memberRepository.findByRoomId(room.getId());
        int memberCount = allMembers.size();

        int unreadCount = 0;
        ChatRoomMember member = memberRepository.findByRoomIdAndUserId(room.getId(), currentUserId).orElse(null);
        if (member != null) {
            LocalDateTime lastReadAt = member.getLastReadAt();
            List<ChatMessage> roomMessages = messageRepository.findByRoomIdOrderByCreatedAtAsc(room.getId());

            unreadCount = (int) roomMessages.stream()
                    .filter(m -> !m.getSender().getId().equals(currentUserId))
                    .filter(m -> {
                        if (lastReadAt == null) {
                            return true;
                        }
                        return m.getCreatedAt().isAfter(lastReadAt);
                    })
                    .count();
        }

        return ChatRoomDto.builder()
                .id(room.getId())
                .type(room.getType())
                .name(displayName)
                .offeringId(room.getOffering() != null ? room.getOffering().getId() : null)
                .lastMessage(lastMessage != null ? lastMessage.getContent() : null)
                .lastMessageAt(room.getLastMessageAt() != null ? room.getLastMessageAt() : (lastMessage != null ? lastMessage.getCreatedAt() : null))
                .unreadCount(unreadCount)
                .memberCount(memberCount)
                .build();
    }

    private ChatMessageDto mapToMessageDto(ChatMessage message) {
        return ChatMessageDto.builder()
                .id(message.getId())
                .roomId(message.getRoom().getId())
                .senderId(message.getSender().getId())
                .senderName(message.getSender().getFullName())
                .content(message.getContent())
                .isEdited(message.isEdited())
                .isDeleted(message.isDeleted())
                .createdAt(message.getCreatedAt())
                .build();
    }

    @Override
    @Transactional
    public ChatMessageDto editMessage(Long messageId, Long userId, String newContent) {
        if (newContent == null || newContent.trim().isEmpty()) {
            throw new BadRequestException("Message content cannot be empty");
        }
        ChatMessage msg = messageRepository.findById(messageId)
                .orElseThrow(() -> new ResourceNotFoundException("Message not found"));

        if (!msg.getSender().getId().equals(userId)) {
            throw new AccessDeniedException("You can only edit your own messages");
        }
        if (msg.isDeleted()) {
            throw new BadRequestException("Cannot edit a deleted message");
        }

        msg.setContent(newContent.trim());
        msg.setEdited(true);
        ChatMessage saved = messageRepository.save(msg);

        return mapToMessageDto(saved);
    }

    @Override
    @Transactional
    public ChatMessageDto unsendMessage(Long messageId, Long userId) {
        ChatMessage msg = messageRepository.findById(messageId)
                .orElseThrow(() -> new ResourceNotFoundException("Message not found"));

        if (!msg.getSender().getId().equals(userId)) {
            throw new AccessDeniedException("You can only unsend your own messages");
        }

        msg.setContent("This message was deleted");
        msg.setDeleted(true);
        msg.setEdited(false);
        ChatMessage saved = messageRepository.save(msg);

        return mapToMessageDto(saved);
    }
}