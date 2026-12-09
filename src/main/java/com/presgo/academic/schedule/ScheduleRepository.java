package com.presgo.academic.schedule;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public interface ScheduleRepository extends JpaRepository<Schedule, Long> {

    List<Schedule> findByOfferingId(Long offeringId);

    // ===== STUDENT =====

    // Jadwal kelas hari ini untuk mahasiswa (Termasuk Reschedule)
    @Query("SELECT s FROM Schedule s " +
            "JOIN s.offering o " +
            "JOIN Enrollment e ON e.offering.id = o.id " +
            "WHERE e.student.id = :studentId " +
            "AND e.status = 'APPROVED' " +
            "AND (s.type IN ('CLASS', 'PRACTICUM', 'RESCHEDULE')) " +
            "ORDER BY COALESCE(s.dayOfWeek, 99) ASC, s.startTime ASC")
    List<Schedule> findTodayClassScheduleForStudent(
            @Param("studentId") Long studentId,
            @Param("dayOfWeek") Integer dayOfWeek);

    // Semua jadwal kelas & reschedule untuk mahasiswa
    @Query("SELECT s FROM Schedule s " +
            "JOIN s.offering o " +
            "JOIN Enrollment e ON e.offering.id = o.id " +
            "WHERE e.student.id = :studentId " +
            "AND e.status = 'APPROVED' " +
            "AND s.type IN ('CLASS', 'PRACTICUM', 'RESCHEDULE', 'EXAM') " +
            "ORDER BY COALESCE(s.dayOfWeek, 99) ASC, s.startTime ASC")
    List<Schedule> findClassScheduleForStudent(@Param("studentId") Long studentId);

    // Jadwal ujian untuk mahasiswa
    @Query("SELECT s FROM Schedule s " +
            "JOIN s.offering o " +
            "JOIN Enrollment e ON e.offering.id = o.id " +
            "WHERE e.student.id = :studentId " +
            "AND e.status = 'APPROVED' " +
            "AND s.type = 'EXAM' " +
            "ORDER BY s.examDate ASC, s.startTime ASC")
    List<Schedule> findExamScheduleForStudent(@Param("studentId") Long studentId);

    // ===== LECTURER =====

    // Jadwal mengajar hari ini untuk dosen (Termasuk Reschedule)
    @Query("SELECT s FROM Schedule s " +
            "WHERE s.offering.lecturer.id = :lecturerId " +
            "AND (s.type IN ('CLASS', 'PRACTICUM', 'RESCHEDULE')) " +
            "ORDER BY COALESCE(s.dayOfWeek, 99) ASC, s.startTime ASC")
    List<Schedule> findTodayTeachingSchedule(
            @Param("lecturerId") Long lecturerId,
            @Param("dayOfWeek") Integer dayOfWeek);

    // Semua jadwal mengajar dosen (AMBIL SEMUA TIPE KELAS/RESCHEDULE/EXAM)
    @Query("SELECT s FROM Schedule s " +
            "WHERE s.offering.lecturer.id = :lecturerId " +
            "AND s.type IN ('CLASS', 'PRACTICUM', 'RESCHEDULE', 'EXAM') " +
            "ORDER BY COALESCE(s.dayOfWeek, 99) ASC, s.startTime ASC")
    List<Schedule> findTeachingSchedule(@Param("lecturerId") Long lecturerId);

    // Jadwal ujian dosen
    @Query("SELECT s FROM Schedule s " +
            "WHERE s.offering.lecturer.id = :lecturerId " +
            "AND s.type = 'EXAM' " +
            "ORDER BY s.examDate ASC, s.startTime ASC")
    List<Schedule> findExamScheduleForLecturer(@Param("lecturerId") Long lecturerId);
}
