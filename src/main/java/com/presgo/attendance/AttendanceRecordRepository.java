package com.presgo.attendance;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AttendanceRecordRepository extends JpaRepository<AttendanceRecord, Long> {

    List<AttendanceRecord> findBySessionId(Long sessionId);

    List<AttendanceRecord> findByStudentId(Long studentId);

    List<AttendanceRecord> findBySessionIdAndStudentId(Long sessionId, Long studentId);

    Optional<AttendanceRecord> findBySessionIdAndStudentIdAndStatus(
            Long sessionId, Long studentId, AttendanceStatus status);

    boolean existsBySessionIdAndStudentId(Long sessionId, Long studentId);

    long countBySessionIdAndStatus(Long sessionId, AttendanceStatus status);

    List<AttendanceRecord> findByStudentIdAndSessionOfferingId(Long studentId, Long offeringId);
}