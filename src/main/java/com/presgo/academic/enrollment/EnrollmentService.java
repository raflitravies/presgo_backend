package com.presgo.academic.enrollment;

import com.presgo.academic.enrollment.dto.*;

import java.util.List;

public interface EnrollmentService {

    // Student
    EnrollmentDto enroll(Long studentId, CreateEnrollmentRequest request);
    EnrollmentDto cancelEnrollment(Long enrollmentId, Long studentId);
    List<EnrollmentDto> getMyEnrollments(Long studentId);

    // Advisor
    EnrollmentDto updateStatus(Long enrollmentId, Long advisorId, UpdateEnrollmentStatusRequest request);
    List<EnrollmentDto> getPendingEnrollmentsByAdvisee(Long advisorId);

    // Staff/Admin
    List<EnrollmentDto> getEnrollmentsByOffering(Long offeringId);
    List<EnrollmentDto> getAllEnrollments();
}