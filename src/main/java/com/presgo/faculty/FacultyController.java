package com.presgo.faculty;

import com.presgo.common.ApiResponse;
import com.presgo.faculty.dto.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/faculties")
@RequiredArgsConstructor
public class FacultyController {

    private final FacultyService facultyService;

    // ===== FACULTY =====

    @GetMapping
    public ResponseEntity<ApiResponse<List<FacultyDto>>> getAllFaculties() {
        return ResponseEntity.ok(ApiResponse.ok(facultyService.getAllFaculties()));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<FacultyDto>> getFacultyById(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.ok(facultyService.getFacultyById(id)));
    }

    @PostMapping
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<FacultyDto>> createFaculty(
            @Valid @RequestBody CreateFacultyRequest request) {
        FacultyDto faculty = facultyService.createFaculty(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Faculty created successfully", faculty));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<FacultyDto>> updateFaculty(
            @PathVariable Long id,
            @Valid @RequestBody CreateFacultyRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Faculty updated", facultyService.updateFaculty(id, request)));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Void>> deleteFaculty(@PathVariable Long id) {
        facultyService.deleteFaculty(id);
        return ResponseEntity.ok(ApiResponse.ok("Faculty deleted", null));
    }

    // ===== DEPARTMENT =====

    @GetMapping("/{facultyId}/departments")
    public ResponseEntity<ApiResponse<List<DepartmentDto>>> getDepartments(
            @PathVariable Long facultyId) {
        return ResponseEntity.ok(ApiResponse.ok(facultyService.getDepartmentsByFaculty(facultyId)));
    }

    @PostMapping("/{facultyId}/departments")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<DepartmentDto>> createDepartment(
            @PathVariable Long facultyId,
            @Valid @RequestBody CreateDepartmentRequest request) {
        request.setFacultyId(facultyId);
        DepartmentDto department = facultyService.createDepartment(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Department created successfully", department));
    }

    @PutMapping("/departments/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<DepartmentDto>> updateDepartment(
            @PathVariable Long id,
            @Valid @RequestBody CreateDepartmentRequest request) {
        return ResponseEntity.ok(ApiResponse.ok("Department updated", facultyService.updateDepartment(id, request)));
    }

    @DeleteMapping("/departments/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ResponseEntity<ApiResponse<Void>> deleteDepartment(@PathVariable Long id) {
        facultyService.deleteDepartment(id);
        return ResponseEntity.ok(ApiResponse.ok("Department deleted", null));
    }
}