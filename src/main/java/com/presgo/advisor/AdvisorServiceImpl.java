package com.presgo.advisor;

import com.presgo.advisor.dto.*;
import com.presgo.chat.ChatService;
import com.presgo.common.exception.BadRequestException;
import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.common.exception.UnauthorizedException;
import com.presgo.user.User;
import com.presgo.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AdvisorServiceImpl implements AdvisorService {

    private final AdvisorAssignmentRepository assignmentRepository;
    private final AdvisorAppointmentRepository appointmentRepository;
    private final UserRepository userRepository;
    private final ChatService chatService;

    // ===== ASSIGNMENT =====

    @Override
    @Transactional
    public AdvisorAssignmentDto assignAdvisor(CreateAssignmentRequest request) {
        if (assignmentRepository.existsByStudentId(request.getStudentId())) {
            throw new BadRequestException("Student already has an advisor assigned");
        }

        User student = findUserById(request.getStudentId());
        User advisor = findUserById(request.getAdvisorId());

        AdvisorAssignment assignment = AdvisorAssignment.builder()
                .student(student)
                .advisor(advisor)
                .academicYear(request.getAcademicYear())
                .build();

        AdvisorAssignment saved = assignmentRepository.save(assignment);

        // Auto-create personal chat room
        chatService.createAdvisorRoom(student.getId(), advisor.getId());

        return mapToAssignmentDto(saved);
    }

    @Override
    public AdvisorAssignmentDto getMyAdvisor(Long studentId) {
        AdvisorAssignment assignment = assignmentRepository.findByStudentId(studentId)
                .orElseThrow(() -> new ResourceNotFoundException("No advisor assigned yet"));
        return mapToAssignmentDto(assignment);
    }

    @Override
    public List<AdvisorAssignmentDto> getMyAdvisees(Long advisorId) {
        return assignmentRepository.findByAdvisorId(advisorId)
                .stream()
                .map(this::mapToAssignmentDto)
                .toList();
    }

    // ===== APPOINTMENT =====

    @Override
    @Transactional
    public AppointmentDto createAppointment(Long studentId, CreateAppointmentRequest request) {
        AdvisorAssignment assignment = assignmentRepository.findByStudentId(studentId)
                .orElseThrow(() -> new ResourceNotFoundException("No advisor assigned yet"));

        User student = findUserById(studentId);

        AdvisorAppointment appointment = AdvisorAppointment.builder()
                .student(student)
                .advisor(assignment.getAdvisor())
                .scheduledAt(request.getScheduledAt())
                .topic(request.getTopic())
                .status(AppointmentStatus.PENDING)
                .build();

        return mapToAppointmentDto(appointmentRepository.save(appointment));
    }

    @Override
    public List<AppointmentDto> getMyAppointments(Long studentId) {
        return appointmentRepository.findByStudentId(studentId)
                .stream()
                .map(this::mapToAppointmentDto)
                .toList();
    }

    @Override
    public List<AppointmentDto> getIncomingAppointments(Long advisorId) {
        return appointmentRepository
                .findByAdvisorIdAndStatus(advisorId, AppointmentStatus.PENDING)
                .stream()
                .map(this::mapToAppointmentDto)
                .toList();
    }

    @Override
    @Transactional
    public AppointmentDto updateAppointmentStatus(Long appointmentId, Long advisorId,
                                                  UpdateAppointmentStatusRequest request) {
        AdvisorAppointment appointment = appointmentRepository.findById(appointmentId)
                .orElseThrow(() -> new ResourceNotFoundException("Appointment not found"));

        if (!appointment.getAdvisor().getId().equals(advisorId)) {
            throw new UnauthorizedException("This appointment is not yours");
        }

        appointment.setStatus(request.getStatus());
        appointment.setNotes(request.getNotes());

        return mapToAppointmentDto(appointmentRepository.save(appointment));
    }

    // ===== PRIVATE HELPERS =====

    private User findUserById(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
    }

    private AdvisorAssignmentDto mapToAssignmentDto(AdvisorAssignment assignment) {
        return AdvisorAssignmentDto.builder()
                .id(assignment.getId())
                .studentId(assignment.getStudent().getId())
                .studentName(assignment.getStudent().getFullName())
                .studentNimNip(assignment.getStudent().getNimNip())
                .advisorId(assignment.getAdvisor().getId())
                .advisorName(assignment.getAdvisor().getFullName())
                .academicYear(assignment.getAcademicYear())
                .build();
    }

    private AppointmentDto mapToAppointmentDto(AdvisorAppointment appointment) {
        return AppointmentDto.builder()
                .id(appointment.getId())
                .studentId(appointment.getStudent().getId())
                .studentName(appointment.getStudent().getFullName())
                .advisorId(appointment.getAdvisor().getId())
                .advisorName(appointment.getAdvisor().getFullName())
                .scheduledAt(appointment.getScheduledAt())
                .topic(appointment.getTopic())
                .status(appointment.getStatus())
                .notes(appointment.getNotes())
                .build();
    }
}