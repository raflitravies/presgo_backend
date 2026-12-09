package com.presgo.attendance;

import com.presgo.academic.course.CourseOffering;
import com.presgo.academic.course.CourseOfferingRepository;
import com.presgo.academic.course.OfferingAccessChecker;
import com.presgo.academic.enrollment.EnrollmentRepository;
import com.presgo.academic.enrollment.EnrollmentStatus;
import com.presgo.attendance.dto.*;
import com.presgo.common.exception.BadRequestException;
import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.common.exception.UnauthorizedException;
import com.presgo.user.User;
import com.presgo.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AttendanceServiceImpl implements AttendanceService {

    private final AttendanceSessionRepository sessionRepository;
    private final AttendanceRecordRepository recordRepository;
    private final CourseOfferingRepository offeringRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final UserRepository userRepository;
    private final OfferingAccessChecker accessChecker;

    // ===== LECTURER =====

    @Override
    @Transactional
    public AttendanceSessionDto createSession(Long lecturerId, CreateSessionRequest request) {
        CourseOffering offering = findOfferingById(request.getOfferingId());

        // Validasi dosen yang buat adalah dosen pengampu
        if (!offering.getLecturer().getId().equals(lecturerId)) {
            throw new UnauthorizedException("You are not the lecturer of this course");
        }

        // Cek week number sudah ada
        if (sessionRepository.existsByOfferingIdAndWeekNumber(
                request.getOfferingId(), request.getWeekNumber())) {
            throw new BadRequestException("Session for week " + request.getWeekNumber() + " already exists");
        }

        if (request.getWeekNumber() < 1 || request.getWeekNumber() > 16) {
            throw new BadRequestException("Week number must be between 1 and 16");
        }

        if (request.getSessionDate() == null) {
            throw new BadRequestException("Session date is required");
        }

        if (request.getSessionDate().isBefore(LocalDate.now())) {
            throw new BadRequestException("Session date must not be in the past");
        }

        // Generate PIN 6 digit dan QR token
        String pin = generatePin();
        String qrToken = UUID.randomUUID().toString();

        AttendanceSession session = AttendanceSession.builder()
                .offering(offering)
                .sessionDate(request.getSessionDate())
                .weekNumber(request.getWeekNumber())
                .topic(request.getTopic())
                .pin(pin)
                .qrToken(qrToken)
                .openedAt(LocalDateTime.now())
                .isOpen(true)
                .build();

        AttendanceSession saved = sessionRepository.save(session);

        // Auto-create ABSENT record untuk semua mahasiswa yang enrolled
        List<Long> enrolledStudentIds = enrollmentRepository
                .findByOfferingIdAndStatus(offering.getId(), EnrollmentStatus.APPROVED)
                .stream()
                .map(e -> e.getStudent().getId())
                .toList();

        for (Long studentId : enrolledStudentIds) {
            User student = findUserById(studentId);
            AttendanceRecord record = AttendanceRecord.builder()
                    .session(saved)
                    .student(student)
                    .status(AttendanceStatus.ABSENT)
                    .build();
            recordRepository.save(record);
        }

        return mapToSessionDto(saved);
    }

    @Override
    @Transactional
    public AttendanceSessionDto closeSession(Long sessionId, Long lecturerId) {
        AttendanceSession session = findSessionById(sessionId);

        if (!session.getOffering().getLecturer().getId().equals(lecturerId)) {
            throw new UnauthorizedException("You are not the lecturer of this course");
        }

        if (!session.isOpen()) {
            throw new BadRequestException("Session is already closed");
        }

        session.setOpen(false);
        session.setClosedAt(LocalDateTime.now());

        return mapToSessionDto(sessionRepository.save(session));
    }

    @Override
    public List<AttendanceSessionDto> getSessionsByOffering(Long offeringId) {
        accessChecker.assertCanManage(offeringId);
        return sessionRepository.findByOfferingIdOrderByWeekNumberDesc(offeringId)
                .stream().map(this::mapToSessionDto).toList();
    }

    @Override
    public AttendanceSessionDto getSessionById(Long sessionId) {
        AttendanceSession session = findSessionById(sessionId);
        accessChecker.assertCanManage(session.getOffering().getId());
        return mapToSessionDto(session);
    }

    @Override
    public List<AttendanceRecordDto> getRecordsBySession(Long sessionId) {
        AttendanceSession session = findSessionById(sessionId);
        accessChecker.assertCanManage(session.getOffering().getId());
        return recordRepository.findBySessionId(sessionId)
                .stream().map(this::mapToRecordDto).toList();
    }

    @Override
    @Transactional
    public AttendanceRecordDto updateAttendanceManual(Long sessionId, Long lecturerId,
                                                      UpdateAttendanceRequest request) {
        AttendanceSession session = findSessionById(sessionId);

        if (!session.getOffering().getLecturer().getId().equals(lecturerId)) {
            throw new UnauthorizedException("You are not the lecturer of this course");
        }

        // Cari record yang ada atau buat baru
        AttendanceRecord record = recordRepository
                .findBySessionIdAndStudentId(sessionId, request.getStudentId())
                .stream()
                .findFirst()
                .orElseGet(() -> {
                    User student = findUserById(request.getStudentId());
                    return AttendanceRecord.builder()
                            .session(session)
                            .student(student)
                            .build();
                });

        record.setStatus(request.getStatus());
        record.setNote(request.getNote());
        if (request.getStatus() == AttendanceStatus.PRESENT) {
            record.setCheckedAt(LocalDateTime.now());
        }

        return mapToRecordDto(recordRepository.save(record));
    }

    // ===== STUDENT =====

    @Override
    @Transactional
    public AttendanceRecordDto checkInWithPin(Long studentId, CheckInRequest request) {
        AttendanceSession session = findSessionById(request.getSessionId());

        validateCheckIn(session, studentId);

        if (!session.getPin().equals(request.getPin())) {
            throw new BadRequestException("Invalid PIN");
        }

        return processCheckIn(session, studentId);
    }

    @Override
    @Transactional
    public AttendanceRecordDto checkInWithQr(Long studentId, QrCheckInRequest request) {
        AttendanceSession session = sessionRepository.findByQrToken(request.getQrToken())
                .orElseThrow(() -> new BadRequestException("Invalid QR code"));

        validateCheckIn(session, studentId);

        return processCheckIn(session, studentId);
    }

    @Override
    public List<StudentAttendanceSummaryDto> getMyAttendanceSummary(Long studentId) {
        // Ambil semua offering yang di-enroll mahasiswa
        List<CourseOffering> offerings = enrollmentRepository
                .findByStudentIdAndStatus(studentId, EnrollmentStatus.APPROVED)
                .stream()
                .map(e -> e.getOffering())
                .toList();

        return offerings.stream().map(offering -> {
            List<AttendanceRecord> records = recordRepository
                    .findByStudentIdAndSessionOfferingId(studentId, offering.getId());

            long totalSessions = sessionRepository.countByOfferingId(offering.getId());
            long totalPresent = records.stream()
                    .filter(r -> r.getStatus() == AttendanceStatus.PRESENT).count();
            long totalAbsent = records.stream()
                    .filter(r -> r.getStatus() == AttendanceStatus.ABSENT).count();
            long totalExcused = records.stream()
                    .filter(r -> r.getStatus() == AttendanceStatus.EXCUSED).count();
            long totalSick = records.stream()
                    .filter(r -> r.getStatus() == AttendanceStatus.SICK).count();

            double percentage = totalSessions == 0 ? 0
                    : (double) totalPresent / totalSessions * 100;

            return StudentAttendanceSummaryDto.builder()
                    .offeringId(offering.getId())
                    .courseCode(offering.getCourse().getCode())
                    .courseName(offering.getCourse().getName())
                    .classCode(offering.getClassCode())
                    .totalSessions(totalSessions)
                    .totalPresent(totalPresent)
                    .totalAbsent(totalAbsent)
                    .totalExcused(totalExcused)
                    .totalSick(totalSick)
                    .attendancePercentage(Math.round(percentage * 100.0) / 100.0)
                    .build();
        }).toList();
    }

    @Override
    public List<AttendanceRecordDto> getMyAttendanceByOffering(Long studentId, Long offeringId) {
        return recordRepository.findByStudentIdAndSessionOfferingId(studentId, offeringId)
                .stream()
                .map(this::mapToRecordDto)
                .toList();
    }

    // ===== PRIVATE HELPERS =====

    private void validateCheckIn(AttendanceSession session, Long studentId) {
        if (!session.isOpen()) {
            throw new BadRequestException("This session is already closed");
        }

        // Cek mahasiswa sudah enrolled dan approved
        boolean isEnrolled = enrollmentRepository
                .findByStudentIdAndOfferingId(studentId, session.getOffering().getId())
                .map(e -> e.getStatus() == EnrollmentStatus.APPROVED)
                .orElse(false);

        if (!isEnrolled) {
            throw new UnauthorizedException("You are not enrolled in this course");
        }

        // Cek sudah checkin
        boolean alreadyPresent = recordRepository
                .findBySessionIdAndStudentIdAndStatus(
                        session.getId(), studentId, AttendanceStatus.PRESENT)
                .isPresent();

        if (alreadyPresent) {
            throw new BadRequestException("You have already checked in for this session");
        }
    }

    private AttendanceRecordDto processCheckIn(AttendanceSession session, Long studentId) {
        // Update record yang sudah ada (ABSENT 鈫?PRESENT)
        AttendanceRecord record = recordRepository
                .findBySessionIdAndStudentId(session.getId(), studentId)
                .stream()
                .findFirst()
                .orElseGet(() -> {
                    User student = findUserById(studentId);
                    return AttendanceRecord.builder()
                            .session(session)
                            .student(student)
                            .build();
                });

        record.setStatus(AttendanceStatus.PRESENT);
        record.setCheckedAt(LocalDateTime.now());

        return mapToRecordDto(recordRepository.save(record));
    }

    private String generatePin() {
        int pin = (int) (Math.random() * 900000) + 100000;
        return String.valueOf(pin);
    }

    private AttendanceSession findSessionById(Long id) {
        return sessionRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Session not found with id: " + id));
    }

    private CourseOffering findOfferingById(Long id) {
        return offeringRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Course offering not found with id: " + id));
    }

    private User findUserById(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
    }

    private AttendanceSessionDto mapToSessionDto(AttendanceSession session) {
        long totalPresent = recordRepository.countBySessionIdAndStatus(
                session.getId(), AttendanceStatus.PRESENT);
        long totalAbsent = recordRepository.countBySessionIdAndStatus(
                session.getId(), AttendanceStatus.ABSENT);

        return AttendanceSessionDto.builder()
                .id(session.getId())
                .offeringId(session.getOffering().getId())
                .courseCode(session.getOffering().getCourse().getCode())
                .courseName(session.getOffering().getCourse().getName())
                .classCode(session.getOffering().getClassCode())
                .sessionDate(session.getSessionDate())
                .weekNumber(session.getWeekNumber())
                .topic(session.getTopic())
                .pin(session.isOpen() ? session.getPin() : null)
                .qrToken(session.isOpen() ? session.getQrToken() : null)
                .openedAt(session.getOpenedAt())
                .closedAt(session.getClosedAt())
                .isOpen(session.isOpen())
                .totalPresent(totalPresent)
                .totalAbsent(totalAbsent)
                .build();
    }

    private AttendanceRecordDto mapToRecordDto(AttendanceRecord record) {
        return AttendanceRecordDto.builder()
                .id(record.getId())
                .sessionId(record.getSession().getId())
                .weekNumber(record.getSession().getWeekNumber())
                .studentId(record.getStudent().getId())
                .studentName(record.getStudent().getFullName())
                .studentNimNip(record.getStudent().getNimNip())
                .status(record.getStatus())
                .checkedAt(record.getCheckedAt())
                .note(record.getNote())
                .build();
    }

    @Override
    public List<AttendanceSessionDto> getActiveSessionsByOffering(Long offeringId) {
        return sessionRepository.findByOfferingIdAndIsOpenTrue(offeringId)
                .stream()
                .map(this::mapToSessionDto)
                .toList();
    }
}
