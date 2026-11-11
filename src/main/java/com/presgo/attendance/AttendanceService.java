package com.presgo.attendance;

import com.presgo.attendance.dto.*;

import java.util.List;

public interface AttendanceService {

    // Lecturer
    AttendanceSessionDto createSession(Long lecturerId, CreateSessionRequest request);
    AttendanceSessionDto closeSession(Long sessionId, Long lecturerId);
    List<AttendanceSessionDto> getSessionsByOffering(Long offeringId);
    AttendanceSessionDto getSessionById(Long sessionId);
    List<AttendanceRecordDto> getRecordsBySession(Long sessionId);
    AttendanceRecordDto updateAttendanceManual(Long sessionId, Long lecturerId,
                                               UpdateAttendanceRequest request);

    // Student
    AttendanceRecordDto checkInWithPin(Long studentId, CheckInRequest request);
    AttendanceRecordDto checkInWithQr(Long studentId, QrCheckInRequest request);
    List<StudentAttendanceSummaryDto> getMyAttendanceSummary(Long studentId);
    List<AttendanceRecordDto> getMyAttendanceByOffering(Long studentId, Long offeringId);
    List<AttendanceSessionDto> getActiveSessionsByOffering(Long offeringId);
}