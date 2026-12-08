package com.presgo.academic.course;

import com.presgo.academic.course.dto.*;
import com.presgo.academic.enrollment.EnrollmentRepository;
import com.presgo.attendance.AttendanceRecordRepository;
import com.presgo.attendance.AttendanceSessionRepository;
import com.presgo.chat.ChatService;
import com.presgo.common.exception.BadRequestException;
import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.faculty.Faculty;
import com.presgo.faculty.FacultyRepository;
import com.presgo.user.User;
import com.presgo.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class CourseServiceImpl implements CourseService {

    private final CourseRepository courseRepository;
    private final CourseOfferingRepository courseOfferingRepository;
    private final FacultyRepository facultyRepository;
    private final UserRepository userRepository;
    private final ChatService chatService;
    private final EnrollmentRepository enrollmentRepository;
    private final AttendanceSessionRepository attendanceSessionRepository;
    private final AttendanceRecordRepository attendanceRecordRepository;

    // ===== COURSE =====

    @Override
    public CourseDto createCourse(CreateCourseRequest request) {
        if (courseRepository.existsByCode(request.getCode())) {
            throw new BadRequestException("Course code already exists: " + request.getCode());
        }

        Faculty faculty = findFacultyById(request.getFacultyId());

        Course course = Course.builder()
                .faculty(faculty)
                .code(request.getCode().toUpperCase())
                .name(request.getName())
                .credits(request.getCredits())
                .semesterOffered(request.getSemesterOffered())
                .description(request.getDescription())
                .isActive(true)
                .build();

        return mapToCourseDto(courseRepository.save(course));
    }

    @Override
    public List<CourseDto> getAllCourses() {
        return courseRepository.findAll()
                .stream()
                .map(this::mapToCourseDto)
                .toList();
    }

    @Override
    public List<CourseDto> getCoursesByFaculty(Long facultyId) {
        findFacultyById(facultyId);
        return courseRepository.findByFacultyId(facultyId)
                .stream()
                .map(this::mapToCourseDto)
                .toList();
    }

    @Override
    public CourseDto getCourseById(Long id) {
        return mapToCourseDto(findCourseById(id));
    }

    @Override
    public CourseDto updateCourse(Long id, CreateCourseRequest request) {
        Course course = findCourseById(id);
        Faculty faculty = findFacultyById(request.getFacultyId());

        course.setFaculty(faculty);
        course.setName(request.getName());
        course.setCredits(request.getCredits());
        course.setSemesterOffered(request.getSemesterOffered());
        course.setDescription(request.getDescription());

        return mapToCourseDto(courseRepository.save(course));
    }

    @Override
    public void deleteCourse(Long id) {
        Course course = findCourseById(id);
        courseRepository.delete(course);
    }

    // ===== COURSE OFFERING =====

    @Override
    public CourseOfferingDto createOffering(CreateCourseOfferingRequest request) {
        if (courseOfferingRepository.existsByCourseIdAndClassCodeAndAcademicYearAndSemester(
                request.getCourseId(), request.getClassCode(),
                request.getAcademicYear(), request.getSemester())) {
            throw new BadRequestException("Offering already exists for this course, class code, and semester");
        }

        Course course = findCourseById(request.getCourseId());
        User lecturer = findUserById(request.getLecturerId());
        User assistant = request.getAssistantId() != null
                ? findUserById(request.getAssistantId()) : null;

        CourseOffering offering = CourseOffering.builder()
                .course(course)
                .lecturer(lecturer)
                .assistant(assistant)
                .academicYear(request.getAcademicYear())
                .semester(request.getSemester())
                .classCode(request.getClassCode().toUpperCase())
                .room(request.getRoom())
                .maxStudents(request.getMaxStudents())
                .currentEnrolled(0)
                .isOpen(true)
                .build();

        CourseOffering saved = courseOfferingRepository.save(offering);

        // Auto-create group chat room
        chatService.createCourseGroupRoom(saved.getId(), course.getName(), saved.getClassCode());

        return mapToOfferingDto(saved);
    }

    @Override
    public List<CourseOfferingDto> getOfferingsByCourse(Long courseId) {
        findCourseById(courseId);
        return courseOfferingRepository.findByCourseId(courseId)
                .stream()
                .map(this::mapToOfferingDto)
                .toList();
    }

    @Override
    public List<CourseOfferingDto> getOfferingsByLecturer(Long lecturerId) {
        return courseOfferingRepository.findByLecturerId(lecturerId)
                .stream()
                .map(this::mapToOfferingDto)
                .toList();
    }

    @Override
    public List<CourseOfferingDto> getAvailableOfferingsForStudent(Long facultyId) {
        return courseOfferingRepository.findAvailableForStudent(facultyId)
                .stream()
                .map(this::mapToOfferingDto)
                .toList();
    }

    @Override
    public CourseOfferingDto getOfferingById(Long id) {
        return mapToOfferingDto(findOfferingById(id));
    }

    @Override
    public CourseOfferingDto updateOffering(Long id, CreateCourseOfferingRequest request) {
        CourseOffering offering = findOfferingById(id);
        User lecturer = findUserById(request.getLecturerId());
        User assistant = request.getAssistantId() != null
                ? findUserById(request.getAssistantId()) : null;

        offering.setLecturer(lecturer);
        offering.setAssistant(assistant);
        offering.setRoom(request.getRoom());
        offering.setMaxStudents(request.getMaxStudents());

        return mapToOfferingDto(courseOfferingRepository.save(offering));
    }

    @Override
    public void deleteOffering(Long id) {
        CourseOffering offering = findOfferingById(id);
        courseOfferingRepository.delete(offering);
    }

    // ===== PRIVATE HELPERS =====

    private Course findCourseById(Long id) {
        return courseRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Course not found with id: " + id));
    }

    private CourseOffering findOfferingById(Long id) {
        return courseOfferingRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Course offering not found with id: " + id));
    }

    private Faculty findFacultyById(Long id) {
        return facultyRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Faculty not found with id: " + id));
    }

    private User findUserById(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
    }

    private CourseDto mapToCourseDto(Course course) {
        return CourseDto.builder()
                .id(course.getId())
                .code(course.getCode())
                .name(course.getName())
                .credits(course.getCredits())
                .semesterOffered(course.getSemesterOffered())
                .description(course.getDescription())
                .facultyId(course.getFaculty().getId())
                .facultyName(course.getFaculty().getName())
                .isActive(course.isActive())
                .build();
    }

    private CourseOfferingDto mapToOfferingDto(CourseOffering offering) {
        int enrolledCount = (int) enrollmentRepository.countByOfferingId(offering.getId());
        if (enrolledCount == 0 && offering.getCurrentEnrolled() != null) {
            enrolledCount = offering.getCurrentEnrolled();
        }

        long totalSessions = attendanceSessionRepository.countByOfferingId(offering.getId());
        double avgAttendance = 0.0;

        if (enrolledCount > 0 && totalSessions > 0) {
            long totalPresent = attendanceRecordRepository.countPresentByOfferingId(offering.getId());
            avgAttendance = ((double) totalPresent / (enrolledCount * totalSessions)) * 100.0;
            avgAttendance = Math.min(100.0, Math.round(avgAttendance * 10.0) / 10.0);
        }

        return CourseOfferingDto.builder()
                .id(offering.getId())
                .courseId(offering.getCourse().getId())
                .courseCode(offering.getCourse().getCode())
                .courseName(offering.getCourse().getName())
                .credits(offering.getCourse().getCredits())
                .lecturerId(offering.getLecturer().getId())
                .lecturerName(offering.getLecturer().getFullName())
                .assistantId(offering.getAssistant() != null ? offering.getAssistant().getId() : null)
                .assistantName(offering.getAssistant() != null ? offering.getAssistant().getFullName() : null)
                .academicYear(offering.getAcademicYear())
                .semester(offering.getSemester())
                .classCode(offering.getClassCode())
                .room(offering.getRoom())
                .maxStudents(offering.getMaxStudents())
                .currentEnrolled(enrolledCount)
                .avgAttendance(avgAttendance)
                .isOpen(offering.isOpen())
                .build();
    }
}