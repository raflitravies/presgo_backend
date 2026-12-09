package com.presgo.evaluation;

import com.presgo.academic.course.CourseOffering;
import com.presgo.academic.enrollment.Enrollment;
import com.presgo.academic.enrollment.EnrollmentRepository;
import com.presgo.academic.enrollment.EnrollmentStatus;
import com.presgo.attendance.AttendanceSessionRepository;
import com.presgo.common.exception.BadRequestException;
import com.presgo.common.exception.ForbiddenException;
import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.evaluation.dto.*;
import com.presgo.profile.LecturerProfileRepository;
import com.presgo.user.User;
import com.presgo.user.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class EvaluationServiceImpl implements EvaluationService {

    private final EvaluationQuestionRepository questionRepository;
    private final EvaluationResponseRepository responseRepository;
    private final EvaluationSubmissionRepository submissionRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final AttendanceSessionRepository attendanceSessionRepository;
    private final LecturerProfileRepository lecturerProfileRepository;
    private final UserRepository userRepository;

    private static final int REQUIRED_SESSIONS = 16;

    @Override
    public List<EvaluationCourseDto> getMyPendingEvaluations(Long studentId) {
        List<EvaluationQuestion> questions = questionRepository.findAllByOrderByNumberAsc();

        // Ambil semua offering yang sudah approved
        return enrollmentRepository
                .findByStudentIdAndStatus(studentId, EnrollmentStatus.APPROVED)
                .stream()
                .map(e -> e.getOffering())
                .filter(offering -> {
                    // Hanya tampilkan jika sudah 16 pertemuan
                    long sessionCount = attendanceSessionRepository
                            .countByOfferingId(offering.getId());
                    if (sessionCount < REQUIRED_SESSIONS) return false;

                    // Hanya tampilkan jika belum submit
                    return !submissionRepository.existsByStudentIdAndOfferingIdAndIsSubmitted(
                            studentId, offering.getId(), true);
                })
                .map(offering -> {
                    List<EvaluationLecturerDto> lecturers = buildLecturerList(offering);
                    List<EvaluationQuestionDto> questionDtos = questions.stream()
                            .map(this::mapToQuestionDto)
                            .toList();

                    // Hitung progress jawaban
                    int totalRequired = lecturers.size() * questions.size();
                    int totalAnswered = (int) responseRepository
                            .findByStudentIdAndOfferingId(studentId, offering.getId())
                            .stream()
                            .count();

                    return EvaluationCourseDto.builder()
                            .offeringId(offering.getId())
                            .courseCode(offering.getCourse().getCode())
                            .courseName(offering.getCourse().getName())
                            .classCode(offering.getClassCode())
                            .lecturers(lecturers)
                            .questions(questionDtos)
                            .totalAnswered(totalAnswered)
                            .totalRequired(totalRequired)
                            .build();
                })
                .toList();
    }

    @Override
    @Transactional
    public void submitEvaluation(Long studentId, SubmitEvaluationRequest request) {
        Enrollment enrollment = enrollmentRepository
                .findByStudentIdAndOfferingId(studentId, request.getOfferingId())
                .filter(e -> e.getStatus() == EnrollmentStatus.APPROVED)
                .orElseThrow(() -> new ForbiddenException("You are not enrolled in this course"));
        Long offeringLecturerId = enrollment.getOffering().getLecturer().getId();

        // Cek sudah submit
        if (submissionRepository.existsByStudentIdAndOfferingIdAndIsSubmitted(
                studentId, request.getOfferingId(), true)) {
            throw new BadRequestException("You have already submitted evaluation for this course");
        }

        // Cek 16 pertemuan
        long sessionCount = attendanceSessionRepository
                .countByOfferingId(request.getOfferingId());
        if (sessionCount < REQUIRED_SESSIONS) {
            throw new BadRequestException("Evaluation is not available yet. " +
                    "Course must have at least 16 sessions.");
        }

        User student = findUserById(studentId);

        // Simpan semua response
        for (EvaluationResponseRequest responseReq : request.getResponses()) {
            // The client may omit lecturerId: the offering already defines it.
            Long responseLecturerId = responseReq.getLecturerId() != null
                    ? responseReq.getLecturerId()
                    : offeringLecturerId;

            if (!offeringLecturerId.equals(responseLecturerId)) {
                throw new BadRequestException("Lecturer does not teach this course");
            }

            EvaluationQuestion question = questionRepository.findById(responseReq.getQuestionId())
                    .orElseThrow(() -> new ResourceNotFoundException("Question not found"));

            User lecturer = findUserById(responseLecturerId);

            // Upsert response
            EvaluationResponse response = responseRepository
                    .findByStudentIdAndOfferingIdAndLecturerIdAndQuestionId(
                            studentId, request.getOfferingId(),
                            responseLecturerId, responseReq.getQuestionId())
                    .orElse(EvaluationResponse.builder()
                            .student(student)
                            .offering(findOfferingReference(request.getOfferingId()))
                            .lecturer(lecturer)
                            .question(question)
                            .build());

            response.setRating(responseReq.getEffectiveRating());
            response.setComment(responseReq.getComment());
            response.setSubmitted(true);
            responseRepository.save(response);
        }

        // Mark as submitted
        EvaluationSubmission submission = submissionRepository
                .findByStudentIdAndOfferingId(studentId, request.getOfferingId())
                .orElse(EvaluationSubmission.builder()
                        .student(student)
                        .offering(findOfferingReference(request.getOfferingId()))
                        .build());

        submission.setSubmitted(true);
        submissionRepository.save(submission);
    }

    @Override
    public List<EvaluationResultDto> getMyEvaluationResults(Long lecturerId) {
        // Ambil semua response untuk lecturer ini
        return responseRepository.findByOfferingIdAndLecturerId(null, lecturerId)
                .stream()
                .filter(r -> r.getRating() != null)
                .map(r -> EvaluationResultDto.builder()
                        .lecturerId(lecturerId)
                        .lecturerName(r.getLecturer().getFullName())
                        .courseCode(r.getOffering().getCourse().getCode())
                        .courseName(r.getOffering().getCourse().getName())
                        .classCode(r.getOffering().getClassCode())
                        .questionNumber(r.getQuestion().getNumber())
                        .questionText(r.getQuestion().getText())
                        .averageRating((double) r.getRating())
                        .totalResponses(1L)
                        .build())
                .toList();
    }

    @Override
    @Transactional
    public void initDefaultQuestions() {
        if (questionRepository.count() > 0) return;

        List<EvaluationQuestion> defaultQuestions = List.of(
                EvaluationQuestion.builder().number(1).isComment(false)
                        .text("The lecturer delivers course material clearly and systematically for easy understanding")
                        .build(),
                EvaluationQuestion.builder().number(2).isComment(false)
                        .text("The lecturer uses varied and interactive teaching methods (discussion, case studies, practicum, etc.)")
                        .build(),
                EvaluationQuestion.builder().number(3).isComment(false)
                        .text("The lecturer provides constructive feedback on assignments, quizzes, and exams")
                        .build(),
                EvaluationQuestion.builder().number(4).isComment(false)
                        .text("The lecturer arrives on time, acts professionally, and respects students throughout the course")
                        .build(),
                EvaluationQuestion.builder().number(5).isComment(true)
                        .text("Comments & Suggestions")
                        .build()
        );

        questionRepository.saveAll(defaultQuestions);
    }

    // ===== PRIVATE HELPERS =====

    private List<EvaluationLecturerDto> buildLecturerList(CourseOffering offering) {
        EvaluationLecturerDto mainLecturer = EvaluationLecturerDto.builder()
                .lecturerId(offering.getLecturer().getId())
                .lecturerName(offering.getLecturer().getFullName())
                .academicTitle(lecturerProfileRepository
                        .findByUserId(offering.getLecturer().getId())
                        .map(p -> p.getAcademicTitle())
                        .orElse(""))
                .build();

        return List.of(mainLecturer);
    }

    private CourseOffering findOfferingReference(Long offeringId) {
        CourseOffering offering = new CourseOffering();
        offering.setId(offeringId);
        return offering;
    }

    private User findUserById(Long id) {
        return userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "User not found with id: " + id));
    }

    private EvaluationQuestionDto mapToQuestionDto(EvaluationQuestion q) {
        return EvaluationQuestionDto.builder()
                .id(q.getId())
                .number(q.getNumber())
                .text(q.getText())
                .isComment(q.isComment())
                .build();
    }
}
