package com.presgo.faculty;

import com.presgo.common.exception.BadRequestException;
import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.faculty.dto.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class FacultyServiceImpl implements FacultyService {

    private final FacultyRepository facultyRepository;
    private final DepartmentRepository departmentRepository;

    // ===== FACULTY =====

    @Override
    public FacultyDto createFaculty(CreateFacultyRequest request) {
        if (facultyRepository.existsByCode(request.getCode())) {
            throw new BadRequestException("Faculty code already exists: " + request.getCode());
        }

        Faculty faculty = Faculty.builder()
                .code(request.getCode().toUpperCase())
                .name(request.getName())
                .dean(request.getDean())
                .isActive(true)
                .build();

        return mapToFacultyDto(facultyRepository.save(faculty));
    }

    @Override
    public List<FacultyDto> getAllFaculties() {
        return facultyRepository.findAll()
                .stream()
                .map(this::mapToFacultyDto)
                .toList();
    }

    @Override
    public FacultyDto getFacultyById(Long id) {
        return mapToFacultyDto(findFacultyById(id));
    }

    @Override
    public FacultyDto updateFaculty(Long id, CreateFacultyRequest request) {
        Faculty faculty = findFacultyById(id);
        faculty.setName(request.getName());
        faculty.setDean(request.getDean());
        return mapToFacultyDto(facultyRepository.save(faculty));
    }

    @Override
    public void deleteFaculty(Long id) {
        Faculty faculty = findFacultyById(id);
        facultyRepository.delete(faculty);
    }

    // ===== DEPARTMENT =====

    @Override
    public DepartmentDto createDepartment(CreateDepartmentRequest request) {
        if (departmentRepository.existsByCode(request.getCode())) {
            throw new BadRequestException("Department code already exists: " + request.getCode());
        }

        Faculty faculty = findFacultyById(request.getFacultyId());

        Department department = Department.builder()
                .faculty(faculty)
                .code(request.getCode().toUpperCase())
                .name(request.getName())
                .isActive(true)
                .build();

        return mapToDepartmentDto(departmentRepository.save(department));
    }

    @Override
    public List<DepartmentDto> getDepartmentsByFaculty(Long facultyId) {
        findFacultyById(facultyId);
        return departmentRepository.findByFacultyId(facultyId)
                .stream()
                .map(this::mapToDepartmentDto)
                .toList();
    }

    @Override
    public DepartmentDto getDepartmentById(Long id) {
        return mapToDepartmentDto(findDepartmentById(id));
    }

    @Override
    public DepartmentDto updateDepartment(Long id, CreateDepartmentRequest request) {
        Department department = findDepartmentById(id);
        Faculty faculty = findFacultyById(request.getFacultyId());
        department.setName(request.getName());
        department.setFaculty(faculty);
        return mapToDepartmentDto(departmentRepository.save(department));
    }

    @Override
    public void deleteDepartment(Long id) {
        Department department = findDepartmentById(id);
        departmentRepository.delete(department);
    }

    // ===== PRIVATE HELPERS =====

    private Faculty findFacultyById(Long id) {
        return facultyRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Faculty not found with id: " + id));
    }

    private Department findDepartmentById(Long id) {
        return departmentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Department not found with id: " + id));
    }

    private FacultyDto mapToFacultyDto(Faculty faculty) {
        return FacultyDto.builder()
                .id(faculty.getId())
                .code(faculty.getCode())
                .name(faculty.getName())
                .dean(faculty.getDean())
                .isActive(faculty.isActive())
                .build();
    }

    private DepartmentDto mapToDepartmentDto(Department department) {
        return DepartmentDto.builder()
                .id(department.getId())
                .code(department.getCode())
                .name(department.getName())
                .facultyId(department.getFaculty().getId())
                .facultyName(department.getFaculty().getName())
                .isActive(department.isActive())
                .build();
    }
}