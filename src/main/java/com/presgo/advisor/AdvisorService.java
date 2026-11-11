package com.presgo.advisor;

import com.presgo.advisor.dto.*;

import java.util.List;

public interface AdvisorService {

    // Assignment (Staff/Admin)
    AdvisorAssignmentDto assignAdvisor(CreateAssignmentRequest request);
    AdvisorAssignmentDto getMyAdvisor(Long studentId);
    List<AdvisorAssignmentDto> getMyAdvisees(Long advisorId);

    // Appointment (Student)
    AppointmentDto createAppointment(Long studentId, CreateAppointmentRequest request);
    List<AppointmentDto> getMyAppointments(Long studentId);

    // Appointment (Lecturer/Advisor)
    List<AppointmentDto> getIncomingAppointments(Long advisorId);
    AppointmentDto updateAppointmentStatus(Long appointmentId, Long advisorId,
                                           UpdateAppointmentStatusRequest request);
}