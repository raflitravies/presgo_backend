package com.presgo.advisor;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface AdvisorAppointmentRepository extends JpaRepository<AdvisorAppointment, Long> {

    List<AdvisorAppointment> findByStudentId(Long studentId);

    List<AdvisorAppointment> findByAdvisorId(Long advisorId);

    List<AdvisorAppointment> findByAdvisorIdAndStatus(Long advisorId, AppointmentStatus status);
}