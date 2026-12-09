package com.presgo.academic.schedule;

import com.presgo.academic.course.CourseOffering;
import com.presgo.academic.course.CourseOfferingRepository;
import com.presgo.academic.course.OfferingAccessChecker;
import com.presgo.academic.schedule.dto.*;
import com.presgo.common.exception.BadRequestException;
import com.presgo.common.exception.ForbiddenException;
import com.presgo.common.exception.ResourceNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.presgo.common.SecurityUtils;
import com.presgo.user.Role;

import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ScheduleServiceImpl implements ScheduleService {

    private final ScheduleRepository scheduleRepository;
    private final CourseOfferingRepository offeringRepository;
    private final OfferingAccessChecker accessChecker;

    @Override
    @Transactional
    public ScheduleDto createClassSchedule(CreateClassScheduleRequest request) {
        CourseOffering offering = findOfferingById(request.getOfferingId());

        Schedule schedule = Schedule.builder()
                .offering(offering)
                .type(request.getType())
                .dayOfWeek(request.getDayOfWeek())
                .startTime(request.getStartTime())
                .endTime(request.getEndTime())
                .room(request.getRoom())
                .build();

        return mapToDto(scheduleRepository.save(schedule));
    }

    @Override
    @Transactional
    public ScheduleDto createExamSchedule(Long lecturerId, CreateExamScheduleRequest request) {
        CourseOffering offering = findOfferingById(request.getOfferingId());

        if (!offering.getLecturer().getId().equals(lecturerId)) {
            throw new ForbiddenException("You are not the lecturer of this course");
        }

        if (request.getExamDate() == null) {
            throw new BadRequestException("Exam date is required");
        }
        if (request.getExamDate().isBefore(LocalDate.now())) {
            throw new BadRequestException("Exam date must not be in the past");
        }
        if (request.getStartTime() == null || request.getEndTime() == null) {
            throw new BadRequestException("Start time and end time are required");
        }
        if (!request.getEndTime().isAfter(request.getStartTime())) {
            throw new BadRequestException("End time must be after start time");
        }

        Schedule schedule = Schedule.builder()
                .offering(offering)
                .type(ScheduleType.EXAM)
                .examDate(request.getExamDate())
                .startTime(request.getStartTime())
                .endTime(request.getEndTime())
                .room(request.getRoom())
                .build();

        return mapToDto(scheduleRepository.save(schedule));
    }

    @Override
    @Transactional
    public ScheduleDto updateExamSchedule(Long scheduleId, Long lecturerId, CreateExamScheduleRequest request) {
        Schedule schedule = scheduleRepository.findById(scheduleId)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Schedule not found with id: " + scheduleId));

        if (!schedule.getOffering().getLecturer().getId().equals(lecturerId)) {
            throw new ForbiddenException("You are not the lecturer of this course");
        }

        if (schedule.getType() != ScheduleType.EXAM) {
            throw new BadRequestException("Schedule is not an exam schedule");
        }

        schedule.setExamDate(request.getExamDate());
        schedule.setStartTime(request.getStartTime());
        schedule.setEndTime(request.getEndTime());
        schedule.setRoom(request.getRoom());

        return mapToDto(scheduleRepository.save(schedule));
    }

    @Override
    @Transactional
    public ScheduleDto createRescheduleSchedule(Long lecturerId, CreateRescheduleScheduleRequest request) {
        CourseOffering offering = findOfferingById(request.getOfferingId());

        if (!offering.getLecturer().getId().equals(lecturerId)) {
            throw new ForbiddenException("You are not the lecturer of this course");
        }

        if (request.getOriginalDate() == null || request.getNewDate() == null) {
            throw new BadRequestException("Original date and new date are required");
        }
        if (request.getNewDate().isEqual(request.getOriginalDate())) {
            throw new BadRequestException("New date must differ from the original date");
        }
        if (request.getNewDate().isBefore(request.getOriginalDate())) {
            throw new BadRequestException("New date must not be earlier than the original date");
        }
        if (request.getStartTime() == null || request.getEndTime() == null) {
            throw new BadRequestException("Start time and end time are required");
        }
        if (!request.getEndTime().isAfter(request.getStartTime())) {
            throw new BadRequestException("End time must be after start time");
        }

        Schedule schedule = Schedule.builder()
                .offering(offering)
                .type(ScheduleType.RESCHEDULE)
                .originalDate(request.getOriginalDate())
                .specificDate(request.getNewDate())
                .startTime(request.getStartTime())
                .endTime(request.getEndTime())
                .room(request.getRoom())
                .build();

        return mapToDto(scheduleRepository.save(schedule));
    }

    @Override
    @Transactional
    public ScheduleDto updateRescheduleSchedule(Long scheduleId, Long lecturerId, CreateRescheduleScheduleRequest request) {
        Schedule schedule = scheduleRepository.findById(scheduleId)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Schedule not found with id: " + scheduleId));

        if (!schedule.getOffering().getLecturer().getId().equals(lecturerId)) {
            throw new ForbiddenException("You are not the lecturer of this course");
        }

        if (schedule.getType() != ScheduleType.RESCHEDULE) {
            throw new BadRequestException("Schedule is not a reschedule schedule");
        }

        schedule.setOriginalDate(request.getOriginalDate());
        schedule.setSpecificDate(request.getNewDate());
        schedule.setStartTime(request.getStartTime());
        schedule.setEndTime(request.getEndTime());
        schedule.setRoom(request.getRoom());

        return mapToDto(scheduleRepository.save(schedule));
    }

    @Override
    @Transactional
    public void deleteSchedule(Long scheduleId) {
        Schedule schedule = scheduleRepository.findById(scheduleId)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Schedule not found with id: " + scheduleId));


        accessChecker.assertCanManage(schedule.getOffering().getId());

        boolean lecturer = SecurityUtils.getCurrentUser().getRole() == Role.LECTURER;
        boolean deletableByLecturer = schedule.getType() == ScheduleType.EXAM
                || schedule.getType() == ScheduleType.RESCHEDULE;
        if (lecturer && !deletableByLecturer) {
            throw new ForbiddenException("Lecturers can only delete exam and reschedule schedules");
        }

        scheduleRepository.delete(schedule);
    }

    @Override
    public List<ScheduleDto> getMyClassSchedule(Long studentId) {
        return scheduleRepository.findClassScheduleForStudent(studentId)
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public List<ScheduleDto> getMyTodaySchedule(Long studentId) {
        int dayOfWeek = LocalDate.now().getDayOfWeek().getValue();
        return scheduleRepository.findTodayClassScheduleForStudent(studentId, dayOfWeek)
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public List<ScheduleDto> getMyExamSchedule(Long studentId) {
        return scheduleRepository.findExamScheduleForStudent(studentId)
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public List<ScheduleDto> getMyTeachingSchedule(Long lecturerId) {
        return scheduleRepository.findTeachingSchedule(lecturerId)
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public List<ScheduleDto> getMyTodayTeachingSchedule(Long lecturerId) {
        int dayOfWeek = LocalDate.now().getDayOfWeek().getValue();
        return scheduleRepository.findTodayTeachingSchedule(lecturerId, dayOfWeek)
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public List<ScheduleDto> getMyExamScheduleAsLecturer(Long lecturerId) {
        return scheduleRepository.findExamScheduleForLecturer(lecturerId)
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public List<ScheduleDto> getSchedulesByOffering(Long offeringId) {
        accessChecker.assertCanManage(offeringId);
        return scheduleRepository.findByOfferingId(offeringId)
                .stream().map(this::mapToDto).toList();
    }

    // ===== PRIVATE HELPERS =====

    private CourseOffering findOfferingById(Long id) {
        return offeringRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Course offering not found with id: " + id));
    }

    private String getDayName(Integer dayOfWeek) {
        if (dayOfWeek == null) return null;
        return switch (dayOfWeek) {
            case 1 -> "Monday";
            case 2 -> "Tuesday";
            case 3 -> "Wednesday";
            case 4 -> "Thursday";
            case 5 -> "Friday";
            case 6 -> "Saturday";
            case 7 -> "Sunday";
            default -> "-";
        };
    }

    private ScheduleDto mapToDto(Schedule schedule) {
        return ScheduleDto.builder()
                .id(schedule.getId())
                .offeringId(schedule.getOffering().getId())
                .courseCode(schedule.getOffering().getCourse().getCode())
                .courseName(schedule.getOffering().getCourse().getName())
                .classCode(schedule.getOffering().getClassCode())
                .lecturerName(schedule.getOffering().getLecturer().getFullName())
                .type(schedule.getType())
                .dayOfWeek(schedule.getDayOfWeek())
                .dayName(getDayName(schedule.getDayOfWeek()))
                .examDate(schedule.getExamDate())
                .specificDate(schedule.getSpecificDate())
                .originalDate(schedule.getOriginalDate())
                .startTime(schedule.getStartTime())
                .endTime(schedule.getEndTime())
                .room(schedule.getRoom())
                .build();
    }
}

