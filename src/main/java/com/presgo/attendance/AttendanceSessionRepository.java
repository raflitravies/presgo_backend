package com.presgo.attendance;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AttendanceSessionRepository extends JpaRepository<AttendanceSession, Long> {

    List<AttendanceSession> findByOfferingId(Long offeringId);

    List<AttendanceSession> findByOfferingIdOrderByWeekNumberDesc(Long offeringId);

    List<AttendanceSession> findByOfferingIdOrderByWeekNumberAsc(Long offeringId);

    Optional<AttendanceSession> findByPin(String pin);

    Optional<AttendanceSession> findByQrToken(String qrToken);

    boolean existsByOfferingIdAndWeekNumber(Long offeringId, Integer weekNumber);

    long countByOfferingId(Long offeringId);

    List<AttendanceSession> findByOfferingIdAndIsOpenTrue(Long offeringId);
}
