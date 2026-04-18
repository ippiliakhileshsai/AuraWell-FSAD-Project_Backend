package com.aurawell.backend.repository;

import com.aurawell.backend.entity.UserSession;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface UserSessionRepository extends JpaRepository<UserSession, Long> {

    List<UserSession> findByUserIdAndIsActiveTrue(Long userId);

    @Modifying
    @Query("UPDATE UserSession s SET s.isActive = false, s.loggedOutAt = CURRENT_TIMESTAMP " +
           "WHERE s.user.id = :userId AND s.isActive = true")
    void deactivateAllSessionsForUser(Long userId);
}
