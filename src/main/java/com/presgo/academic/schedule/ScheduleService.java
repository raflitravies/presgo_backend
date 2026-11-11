package com.presgo.academic.schedule;

import com.presgo.academic.schedule.dto.*;

import java.util.List;

public interface ScheduleService {

    // Staff — set jadwal kelas
    ScheduleDto createClassSchedule(CreateClassScheduleRequest request);

    // Lecturer — set jadwal ujian
    ScheduleDto createExamSchedule(Long lecturerId, CreateExamScheduleRequest request);

    // Lecturer — set jadwal pengganti (Reschedule)
    ScheduleDto createRescheduleSchedule(Long lecturerId, CreateRescheduleScheduleRequest request);

    void deleteSchedule(Long scheduleId);

    // Student
    List<ScheduleDto> getMyClassSchedule(Long studentId);
    List<ScheduleDto> getMyTodaySchedule(Long studentId);
    List<ScheduleDto> getMyExamSchedule(Long studentId);

    // Lecturer
    List<ScheduleDto> getMyTeachingSchedule(Long lecturerId);
    List<ScheduleDto> getMyTodayTeachingSchedule(Long lecturerId);
    List<ScheduleDto> getMyExamScheduleAsLecturer(Long lecturerId);
    List<ScheduleDto> getSchedulesByOffering(Long offeringId);
}