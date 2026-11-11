package com.presgo.academic.grade;

import com.presgo.academic.grade.dto.*;

import java.util.List;

public interface GradeService {

    // Lecturer
    GradeDto inputGrade(Long offeringId, Long lecturerId, InputGradeRequest request);
    List<GradeDto> getGradesByOffering(Long offeringId, Long lecturerId);

    // Student
    List<GradeDto> getMyGradesByOffering(Long studentId, Long offeringId);
    TranscriptDto getMyTranscript(Long studentId);

    // Staff/Admin
    TranscriptDto getTranscriptByStudent(Long studentId);
}