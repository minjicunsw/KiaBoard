package com.kia.domain;

import java.time.LocalDate;
import java.time.LocalDateTime;

import lombok.Data;

@Data
public class Member {

	 private Long id;
	 private String loginId;
	 private String password; // bcrypt hash
	 private String name;
	 private String nickname;
	 private String email;
	 private String phone;
	 private String address;
	 private String role;
	 private String enabled;
	 private LocalDateTime createdAt;
	 private String zipcode;        // 우편번호
	 private String addressDetail;  // 상세주소
	 private LocalDate birthDate;   // 생년월일
	 private LocalDateTime updatedAt;
}
