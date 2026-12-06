package com.presgo.academic.course;

import com.presgo.common.SecurityUtils;
import com.presgo.common.exception.ResourceNotFoundException;
import com.presgo.user.Role;
import com.presgo.user.User;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class OfferingAccessChecker {

    private final CourseOfferingRepository offeringRepository;

    /** Dosen pengampu, STAFF, atau ADMIN. Selain itu 403. Offering nggak ada -> 404. */
    public CourseOffering assertCanManage(Long offeringId) {
        CourseOffering offering = offeringRepository.findById(offeringId)
                .orElseThrow(() -> new ResourceNotFoundException(
                        "Course offering not found with id: " + offeringId));

        User current = SecurityUtils.getCurrentUser();
        boolean privileged = current.getRole() == Role.ADMIN || current.getRole() == Role.STAFF;
        if (!privileged && !offering.getLecturer().getId().equals(current.getId())) {
            throw new AccessDeniedException("You are not the lecturer of this course");
        }
        return offering;
    }
}