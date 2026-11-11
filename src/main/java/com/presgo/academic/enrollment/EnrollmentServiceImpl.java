package com.presgo.academic.enrollment;

import com.presgo.academic.course.CourseOffering;
import com.presgo.academic.course.CourseOfferingRepository;
import com.presgo.academic.enrollment.dto.*;
import com.presgo.advisor.AdvisorAssignmentRepository;
import com.presgo.chat.ChatService;
import com.presgo.common.exception.BadRequestException;
import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.common.exception.UnauthorizedException;
import com.presgo.notification.NotificationService;
import com.presgo.notification.NotificationType;
import com.presgo.user.User;
import com.presgo.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class EnrollmentServiceImpl implements EnrollmentService {

    private final EnrollmentRepository enrollmentRepository;
    private final CourseOfferingRepository courseOfferingRepository;
    private final UserRepository userRepository;
    private final AdvisorAssignmentRepository advisorAssignmentRepository;
    private final NotificationService notificationService;
    private final ChatService chatService;

    @Override
    @Transactional
    public EnrollmentDto enroll(Long studentId, CreateEnrollmentRequest request) {
        // Cek offering ada
        CourseOffering offering = courseOfferingRepository.findById(request.getOfferingId())
                .orElseThrow(() -> new ResourceNotFoundException("Course offering not found"));

        // Cek sudah enroll di offering ini
        if (enrollmentRepository.existsByStudentIdAndOfferingId(studentId, offering.getId())) {
            throw new BadRequestException("You are already enrolled in this class");
        }

        // Cek sudah enroll di paralel lain dari course yang sama
        if (enrollmentRepository.existsByStudentIdAndOfferingCourseIdAndStatusNot(
                studentId, offering.getCourse().getId(), EnrollmentStatus.CANCELLED)) {
            throw new BadRequestException("You are already enrolled in another parallel class of this course");
        }

        // Cek kapasitas
        if (offering.getCurrentEnrolled() >= offering.getMaxStudents()) {
            throw new BadRequestException("This class is already full");
        }

        User student = findUserById(studentId);

        Enrollment enrollment = Enrollment.builder()
                .student(student)
                .offering(offering)
                .status(EnrollmentStatus.PENDING)
                .build();

        return mapToDto(enrollmentRepository.save(enrollment));
    }

    @Override
    @Transactional
    public EnrollmentDto cancelEnrollment(Long enrollmentId, Long studentId) {
        Enrollment enrollment = findEnrollmentById(enrollmentId);

        // Validasi ownership
        if (!enrollment.getStudent().getId().equals(studentId)) {
            throw new UnauthorizedException("You cannot cancel this enrollment");
        }

        // Hanya bisa cancel jika masih PENDING
        if (enrollment.getStatus() != EnrollmentStatus.PENDING) {
            throw new BadRequestException("You can only cancel a pending enrollment");
        }

        enrollment.setStatus(EnrollmentStatus.CANCELLED);
        return mapToDto(enrollmentRepository.save(enrollment));
    }

    @Override
    public List<EnrollmentDto> getMyEnrollments(Long studentId) {
        return enrollmentRepository.findByStudentId(studentId)
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    @Transactional
    public EnrollmentDto updateStatus(Long enrollmentId, Long advisorId,
                                      UpdateEnrollmentStatusRequest request) {
        Enrollment enrollment = findEnrollmentById(enrollmentId);

        boolean isAdvisee = advisorAssignmentRepository
                .existsByStudentIdAndAdvisorId(enrollment.getStudent().getId(), advisorId);

        if (!isAdvisee) {
            throw new UnauthorizedException("This student is not your advisee");
        }

        if (enrollment.getStatus() != EnrollmentStatus.PENDING) {
            throw new BadRequestException("This enrollment is no longer pending");
        }

        User advisor = findUserById(advisorId);
        enrollment.setStatus(request.getStatus());
        enrollment.setApprovedBy(advisor);
        enrollment.setNote(request.getNote());

        if (request.getStatus() == EnrollmentStatus.APPROVED) {
            CourseOffering offering = enrollment.getOffering();
            offering.setCurrentEnrolled(offering.getCurrentEnrolled() + 1);
            courseOfferingRepository.save(offering);

            // Auto-join group chat
            chatService.addMemberToGroupRoom(offering.getId(), enrollment.getStudent().getId());
        }

        Enrollment saved = enrollmentRepository.save(enrollment);

        String title = request.getStatus() == EnrollmentStatus.APPROVED
                ? "Enrollment Approved" : "Enrollment Rejected";
        String body = String.format("Your enrollment for %s (%s) has been %s",
                enrollment.getOffering().getCourse().getName(),
                enrollment.getOffering().getClassCode(),
                request.getStatus().name().toLowerCase());

        notificationService.send(
                enrollment.getStudent().getId(),
                title,
                body,
                NotificationType.ENROLLMENT,
                enrollment.getId()
        );

        return mapToDto(saved);
    }

    @Override
    public List<EnrollmentDto> getPendingEnrollmentsByAdvisee(Long advisorId) {
        // Ambil semua advisee dari advisor ini
        List<Long> adviseeIds = advisorAssignmentRepository
                .findByAdvisorId(advisorId)
                .stream()
                .map(a -> a.getStudent().getId())
                .toList();

        return adviseeIds.stream()
                .flatMap(studentId -> enrollmentRepository
                        .findByStudentIdAndStatus(studentId, EnrollmentStatus.PENDING)
                        .stream())
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public List<EnrollmentDto> getEnrollmentsByOffering(Long offeringId) {
        return enrollmentRepository.findByOfferingId(offeringId)
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public List<EnrollmentDto> getAllEnrollments() {
        return enrollmentRepository.findAll()
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    // ===== PRIVATE HELPERS =====

    private Enrollment findEnrollmentById(Long id) {
        return enrollmentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Enrollment not found with id: " + id));
    }

    private User findUserById(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
    }

    private EnrollmentDto mapToDto(Enrollment enrollment) {
        return EnrollmentDto.builder()
                .id(enrollment.getId())
                .studentId(enrollment.getStudent().getId())
                .studentName(enrollment.getStudent().getFullName())
                .studentNimNip(enrollment.getStudent().getNimNip())
                .offeringId(enrollment.getOffering().getId())
                .courseCode(enrollment.getOffering().getCourse().getCode())
                .courseName(enrollment.getOffering().getCourse().getName())
                .classCode(enrollment.getOffering().getClassCode())
                .academicYear(enrollment.getOffering().getAcademicYear())
                .semester(enrollment.getOffering().getSemester().name())
                .status(enrollment.getStatus())
                .note(enrollment.getNote())
                .approvedById(enrollment.getApprovedBy() != null
                        ? enrollment.getApprovedBy().getId() : null)
                .approvedByName(enrollment.getApprovedBy() != null
                        ? enrollment.getApprovedBy().getFullName() : null)
                .build();
    }
}