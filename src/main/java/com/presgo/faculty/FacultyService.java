package com.presgo.faculty;

import com.presgo.faculty.dto.*;

import java.util.List;

public interface FacultyService {

    // Faculty
    FacultyDto createFaculty(CreateFacultyRequest request);
    List<FacultyDto> getAllFaculties();
    FacultyDto getFacultyById(Long id);
    FacultyDto updateFaculty(Long id, CreateFacultyRequest request);
    void deleteFaculty(Long id);

    // Department
    DepartmentDto createDepartment(CreateDepartmentRequest request);
    List<DepartmentDto> getDepartmentsByFaculty(Long facultyId);
    DepartmentDto getDepartmentById(Long id);
    DepartmentDto updateDepartment(Long id, CreateDepartmentRequest request);
    void deleteDepartment(Long id);
}