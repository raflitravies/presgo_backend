package com.presgo.profile;

import com.presgo.common.exception.BadRequestException;
import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.faculty.Department;
import com.presgo.faculty.DepartmentRepository;
import com.presgo.faculty.Faculty;
import com.presgo.faculty.FacultyRepository;
import com.presgo.profile.dto.*;
import com.presgo.user.User;
import com.presgo.user.UserRepository;
import org.springframework.transaction.annotation.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@Transactional
public class ProfileServiceImpl implements ProfileService {

    private final StudentProfileRepository studentProfileRepository;
    private final LecturerProfileRepository lecturerProfileRepository;
    private final StaffProfileRepository staffProfileRepository;
    private final UserRepository userRepository;
    private final FacultyRepository facultyRepository;
    private final DepartmentRepository departmentRepository;

    // ===== STUDENT =====

    @Override
    public StudentProfileDto createStudentProfile(CreateStudentProfileRequest request) {
        if (studentProfileRepository.existsByUserId(request.getUserId())) {
            throw new BadRequestException("Student profile already exists for user: " + request.getUserId());
        }

        User user = findUserById(request.getUserId());
        Faculty faculty = findFacultyById(request.getFacultyId());
        Department department = findDepartmentById(request.getDepartmentId());

        StudentProfile profile = StudentProfile.builder()
                .user(user)
                .faculty(faculty)
                .department(department)
                .batchYear(request.getBatchYear())
                .currentSemester(1)
                .academicStatus(AcademicStatus.ACTIVE)
                .build();

        return mapToStudentDto(studentProfileRepository.save(profile));
    }

    @Override
    public StudentProfileDto getStudentProfile(Long userId) {
        StudentProfile profile = studentProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Student profile not found for user: " + userId));
        return mapToStudentDto(profile);
    }

    @Override
    public StudentProfileDto updateStudentProfile(Long userId, CreateStudentProfileRequest request) {
        StudentProfile profile = studentProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Student profile not found"));

        Faculty faculty = findFacultyById(request.getFacultyId());
        Department department = findDepartmentById(request.getDepartmentId());

        profile.setFaculty(faculty);
        profile.setDepartment(department);
        profile.setBatchYear(request.getBatchYear());

        return mapToStudentDto(studentProfileRepository.save(profile));
    }

    // ===== LECTURER =====

    @Override
    public LecturerProfileDto createLecturerProfile(CreateLecturerProfileRequest request) {
        if (lecturerProfileRepository.existsByUserId(request.getUserId())) {
            throw new BadRequestException("Lecturer profile already exists for user: " + request.getUserId());
        }

        User user = findUserById(request.getUserId());
        Faculty faculty = findFacultyById(request.getFacultyId());
        Department department = findDepartmentById(request.getDepartmentId());

        LecturerProfile profile = LecturerProfile.builder()
                .user(user)
                .faculty(faculty)
                .department(department)
                .specialization(request.getSpecialization())
                .academicTitle(request.getAcademicTitle())
                .build();

        return mapToLecturerDto(lecturerProfileRepository.save(profile));
    }

    @Override
    public LecturerProfileDto getLecturerProfile(Long userId) {
        LecturerProfile profile = lecturerProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Lecturer profile not found for user: " + userId));
        return mapToLecturerDto(profile);
    }

    @Override
    public LecturerProfileDto updateLecturerProfile(Long userId, CreateLecturerProfileRequest request) {
        LecturerProfile profile = lecturerProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Lecturer profile not found"));

        Faculty faculty = findFacultyById(request.getFacultyId());
        Department department = findDepartmentById(request.getDepartmentId());

        profile.setFaculty(faculty);
        profile.setDepartment(department);
        profile.setSpecialization(request.getSpecialization());
        profile.setAcademicTitle(request.getAcademicTitle());

        return mapToLecturerDto(lecturerProfileRepository.save(profile));
    }

    // ===== STAFF =====

    @Override
    public StaffProfileDto createStaffProfile(CreateStaffProfileRequest request) {
        if (staffProfileRepository.existsByUserId(request.getUserId())) {
            throw new BadRequestException("Staff profile already exists for user: " + request.getUserId());
        }

        User user = findUserById(request.getUserId());
        Faculty faculty = findFacultyById(request.getFacultyId());

        StaffProfile profile = StaffProfile.builder()
                .user(user)
                .faculty(faculty)
                .unit(request.getUnit())
                .position(request.getPosition())
                .build();

        return mapToStaffDto(staffProfileRepository.save(profile));
    }

    @Override
    public StaffProfileDto getStaffProfile(Long userId) {
        StaffProfile profile = staffProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Staff profile not found for user: " + userId));
        return mapToStaffDto(profile);
    }

    @Override
    public StaffProfileDto updateStaffProfile(Long userId, CreateStaffProfileRequest request) {
        StaffProfile profile = staffProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Staff profile not found"));

        Faculty faculty = findFacultyById(request.getFacultyId());

        profile.setFaculty(faculty);
        profile.setUnit(request.getUnit());
        profile.setPosition(request.getPosition());

        return mapToStaffDto(staffProfileRepository.save(profile));
    }

    // ===== PRIVATE HELPERS =====

    private User findUserById(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
    }

    private Faculty findFacultyById(Long id) {
        return facultyRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Faculty not found with id: " + id));
    }

    private Department findDepartmentById(Long id) {
        return departmentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Department not found with id: " + id));
    }

    private StudentProfileDto mapToStudentDto(StudentProfile profile) {
        return StudentProfileDto.builder()
                .userId(profile.getUser().getId())
                .nimNip(profile.getUser().getNimNip())
                .fullName(profile.getUser().getFullName())
                .email(profile.getUser().getEmail())
                .phone(profile.getUser().getPhone())
                .photoUrl(profile.getUser().getPhotoUrl())
                .facultyId(profile.getFaculty().getId())
                .facultyName(profile.getFaculty().getName())
                .departmentId(profile.getDepartment().getId())
                .departmentName(profile.getDepartment().getName())
                .batchYear(profile.getBatchYear())
                .currentSemester(profile.getCurrentSemester())
                .academicStatus(profile.getAcademicStatus())
                .build();
    }

    private LecturerProfileDto mapToLecturerDto(LecturerProfile profile) {
        return LecturerProfileDto.builder()
                .userId(profile.getUser().getId())
                .nimNip(profile.getUser().getNimNip())
                .fullName(profile.getUser().getFullName())
                .email(profile.getUser().getEmail())
                .phone(profile.getUser().getPhone())
                .photoUrl(profile.getUser().getPhotoUrl())
                .facultyId(profile.getFaculty().getId())
                .facultyName(profile.getFaculty().getName())
                .departmentId(profile.getDepartment().getId())
                .departmentName(profile.getDepartment().getName())
                .specialization(profile.getSpecialization())
                .academicTitle(profile.getAcademicTitle())
                .build();
    }

    private StaffProfileDto mapToStaffDto(StaffProfile profile) {
        return StaffProfileDto.builder()
                .userId(profile.getUser().getId())
                .nimNip(profile.getUser().getNimNip())
                .fullName(profile.getUser().getFullName())
                .email(profile.getUser().getEmail())
                .phone(profile.getUser().getPhone())
                .photoUrl(profile.getUser().getPhotoUrl())
                .facultyId(profile.getFaculty().getId())
                .facultyName(profile.getFaculty().getName())
                .unit(profile.getUnit())
                .position(profile.getPosition())
                .build();
    }
}