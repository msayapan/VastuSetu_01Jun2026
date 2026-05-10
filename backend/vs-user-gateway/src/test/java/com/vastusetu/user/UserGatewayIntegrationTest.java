package com.vastusetu.user;

import static org.assertj.core.api.Assertions.assertThat;

import com.vastusetu.user.dto.RegisterUserRequest;
import com.vastusetu.user.entity.UserEntity.UserType;
import com.vastusetu.user.repository.UserRepository;
import com.vastusetu.user.service.UserService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.test.context.ActiveProfiles;
import org.testcontainers.containers.MySQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;

/**
 * Integration test for vs-user-gateway. Boots the full Spring context against a MySQL container.
 *
 * <p>Requires Docker to be running. CI provides Docker by default.
 */
@SpringBootTest
@Testcontainers
@ActiveProfiles("test")
class UserGatewayIntegrationTest {

    @Container
    @ServiceConnection
    static final MySQLContainer<?> mysql =
            new MySQLContainer<>("mysql:8.0")
                    .withDatabaseName("vs_user")
                    .withUsername("test")
                    .withPassword("test");

    @Autowired private UserService userService;
    @Autowired private UserRepository userRepository;

    @Test
    void registersAndPersistsAUser() {
        RegisterUserRequest req =
                new RegisterUserRequest(
                        "buyer@example.com",
                        "+919876543210",
                        "Test Buyer",
                        "VerySecurePassword123!",
                        UserType.BUYER,
                        null);

        var saved = userService.register(req);

        assertThat(saved.getId()).isNotNull();
        assertThat(saved.getReferralCode()).hasSize(8);
        assertThat(saved.getKycStatus()).isEqualTo(com.vastusetu.user.entity.UserEntity.KycStatus.NOT_STARTED);
        assertThat(saved.getPasswordHash()).isNotEqualTo("VerySecurePassword123!");

        assertThat(userRepository.findByEmailAddress("buyer@example.com")).isPresent();
    }

    @Test
    void rejectsDuplicateEmail() {
        userService.register(
                new RegisterUserRequest(
                        "dup@example.com",
                        "+919800000001",
                        "First",
                        "Password123!",
                        UserType.BUYER,
                        null));

        org.junit.jupiter.api.Assertions.assertThrows(
                com.vastusetu.common.exception.BusinessException.class,
                () ->
                        userService.register(
                                new RegisterUserRequest(
                                        "dup@example.com",
                                        "+919800000002",
                                        "Second",
                                        "Password123!",
                                        UserType.BUYER,
                                        null)));
    }
}
