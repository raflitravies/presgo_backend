package com.presgo.attendance;

import io.lettuce.core.dynamic.annotation.Param;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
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


    @Query("SELECT COUNT(r) FROM AttendanceRecord r WHERE r.session.offering.id = :offeringId AND r.status IN ('PRESENT', 'LATE')")
    long countPresentByOfferingId(@Param("offeringId") Long offeringId);
}