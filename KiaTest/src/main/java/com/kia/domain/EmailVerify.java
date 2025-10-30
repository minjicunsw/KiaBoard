package com.kia.domain;

import java.time.LocalDateTime;

import lombok.Data;

@Data
public class EmailVerify {
    private String email;
    private String code;
    private LocalDateTime expiresAt;
    private String verified;   // "Y" / "N"
    private Integer attempts;  // 시도 횟수
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
