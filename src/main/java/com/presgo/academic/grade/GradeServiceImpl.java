package com.presgo.academic.grade;

import com.presgo.academic.course.CourseOffering;
import com.presgo.academic.course.CourseOfferingRepository;
import com.presgo.academic.enrollment.EnrollmentRepository;
import com.presgo.academic.enrollment.EnrollmentStatus;
import com.presgo.academic.grade.dto.*;
import com.presgo.common.exception.BadRequestException;
import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.common.exception.UnauthorizedException;
import com.presgo.user.User;
import com.presgo.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class GradeServiceImpl implements GradeService {

    private final GradeRepository gradeRepository;
    private final CourseOfferingRepository offeringRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final UserRepository userRepository;

    @Override
    @Transactional
    public GradeDto inputGrade(Long offeringId, Long lecturerId, InputGradeRequest request) {
        CourseOffering offering = findOfferingById(offeringId);

        // Validasi dosen pengampu
        if (!offering.getLecturer().getId().equals(lecturerId)) {
            throw new UnauthorizedException("You are not the lecturer of this course");
        }

        // Validasi mahasiswa terdaftar
        boolean isEnrolled = enrollmentRepository
                .findByStudentIdAndOfferingId(request.getStudentId(), offeringId)
                .map(e -> e.getStatus() == EnrollmentStatus.APPROVED)
                .orElse(false);

        if (!isEnrolled) {
            throw new BadRequestException("Student is not enrolled in this course");
        }

        User student = findUserById(request.getStudentId());
        User lecturer = findUserById(lecturerId);

        // Upsert grade
        Grade grade = gradeRepository.findByStudentIdAndOfferingIdAndComponent(
                        request.getStudentId(), offeringId, request.getComponent())
                .orElse(Grade.builder()
                        .student(student)
                        .offering(offering)
                        .component(request.getComponent())
                        .build());

        grade.setScore(request.getScore());
        grade.setLetterGrade(calculateLetterGrade(request.getScore()));
        grade.setGradePoint(calculateGradePoint(request.getScore()));
        grade.setUpdatedBy(lecturer);

        return mapToDto(gradeRepository.save(grade));
    }

    @Override
    public List<GradeDto> getGradesByOffering(Long offeringId, Long lecturerId) {
        CourseOffering offering = findOfferingById(offeringId);

        if (!offering.getLecturer().getId().equals(lecturerId)) {
            throw new UnauthorizedException("You are not the lecturer of this course");
        }

        return gradeRepository.findByOfferingId(offeringId)
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public List<GradeDto> getMyGradesByOffering(Long studentId, Long offeringId) {
        return gradeRepository.findByStudentIdAndOfferingId(studentId, offeringId)
                .stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    public TranscriptDto getMyTranscript(Long studentId) {
        return buildTranscript(studentId);
    }

    @Override
    public TranscriptDto getTranscriptByStudent(Long studentId) {
        return buildTranscript(studentId);
    }

    // ===== PRIVATE HELPERS =====

    private TranscriptDto buildTranscript(Long studentId) {
        User student = findUserById(studentId);

        // Ambil semua enrollment yang approved
        List<CourseOffering> offerings = enrollmentRepository
                .findByStudentIdAndStatus(studentId, EnrollmentStatus.APPROVED)
                .stream()
                .map(e -> e.getOffering())
                .toList();

        // Group by semester
        Map<String, List<CourseOffering>> bySemester = offerings.stream()
                .collect(Collectors.groupingBy(
                        o -> o.getAcademicYear() + "|" + o.getSemester().name()
                ));

        List<TranscriptSemesterDto> semesters = bySemester.entrySet().stream()
                .map(entry -> {
                    String[] parts = entry.getKey().split("\\|");
                    String academicYear = parts[0];
                    String semester = parts[1];

                    List<TranscriptCourseDto> courses = entry.getValue().stream()
                            .map(offering -> {
                                // Ambil nilai UAS sebagai nilai final
                                Double finalScore = gradeRepository
                                        .findByStudentIdAndOfferingIdAndComponent(
                                                studentId, offering.getId(), GradeComponent.UAS)
                                        .map(Grade::getScore)
                                        .orElse(null);

                                String letterGrade = finalScore != null
                                        ? calculateLetterGrade(finalScore) : "-";
                                Double gradePoint = finalScore != null
                                        ? calculateGradePoint(finalScore) : 0.0;

                                return TranscriptCourseDto.builder()
                                        .courseCode(offering.getCourse().getCode())
                                        .courseName(offering.getCourse().getName())
                                        .credits(offering.getCourse().getCredits())
                                        .classCode(offering.getClassCode())
                                        .finalScore(finalScore)
                                        .letterGrade(letterGrade)
                                        .gradePoint(gradePoint)
                                        .build();
                            }).toList();

                    // Hitung GPA semester
                    int semesterCredits = entry.getValue().stream()
                            .mapToInt(o -> o.getCourse().getCredits())
                            .sum();

                    double semesterGpa = courses.stream()
                            .mapToDouble(c -> c.getGradePoint() *
                                    offerings.stream()
                                            .filter(o -> o.getCourse().getCode()
                                                    .equals(c.getCourseCode()))
                                            .findFirst()
                                            .map(o -> o.getCourse().getCredits())
                                            .orElse(0))
                            .sum();

                    double gpa = semesterCredits == 0 ? 0
                            : Math.round((semesterGpa / semesterCredits) * 100.0) / 100.0;

                    return TranscriptSemesterDto.builder()
                            .academicYear(academicYear)
                            .semester(semester)
                            .courses(courses)
                            .semesterGpa(gpa)
                            .semesterCredits(semesterCredits)
                            .build();
                })
                .sorted((a, b) -> a.getAcademicYear().compareTo(b.getAcademicYear()))
                .toList();

        // Hitung cumulative GPA
        int totalCredits = semesters.stream()
                .mapToInt(TranscriptSemesterDto::getSemesterCredits)
                .sum();

        double cumulativeGpa = semesters.stream()
                .mapToDouble(s -> s.getSemesterGpa() * s.getSemesterCredits())
                .sum();

        double gpa = totalCredits == 0 ? 0
                : Math.round((cumulativeGpa / totalCredits) * 100.0) / 100.0;

        return TranscriptDto.builder()
                .studentId(studentId)
                .studentName(student.getFullName())
                .studentNimNip(student.getNimNip())
                .semesters(semesters)
                .cumulativeGpa(gpa)
                .totalCredits(totalCredits)
                .build();
    }

    private String calculateLetterGrade(Double score) {
        if (score >= 85) return "A";
        if (score >= 80) return "A-";
        if (score >= 75) return "B+";
        if (score >= 70) return "B";
        if (score >= 65) return "B-";
        if (score >= 60) return "C+";
        if (score >= 55) return "C";
        if (score >= 50) return "C-";
        if (score >= 40) return "D";
        return "E";
    }

    private Double calculateGradePoint(Double score) {
        if (score >= 85) return 4.0;
        if (score >= 80) return 3.7;
        if (score >= 75) return 3.3;
        if (score >= 70) return 3.0;
        if (score >= 65) return 2.7;
        if (score >= 60) return 2.3;
        if (score >= 55) return 2.0;
        if (score >= 50) return 1.7;
        if (score >= 40) return 1.0;
        return 0.0;
    }

    private CourseOffering findOfferingById(Long id) {
        return offeringRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Course offering not found with id: " + id));
    }

    private User findUserById(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "User not found with id: " + id));
    }

    private GradeDto mapToDto(Grade grade) {
        return GradeDto.builder()
                .id(grade.getId())
                .studentId(grade.getStudent().getId())
                .studentName(grade.getStudent().getFullName())
                .studentNimNip(grade.getStudent().getNimNip())
                .offeringId(grade.getOffering().getId())
                .courseCode(grade.getOffering().getCourse().getCode())
                .courseName(grade.getOffering().getCourse().getName())
                .classCode(grade.getOffering().getClassCode())
                .component(grade.getComponent())
                .score(grade.getScore())
                .letterGrade(grade.getLetterGrade())
                .gradePoint(grade.getGradePoint())
                .updatedByName(grade.getUpdatedBy() != null
                        ? grade.getUpdatedBy().getFullName() : null)
                .build();
    }
}