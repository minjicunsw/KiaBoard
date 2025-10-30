package com.kia.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class UserDetailReq {
	
	// 읽기 전용 표시용 (JSP에서 disabled로 보여줄 예정)
	private String loginId;
	private String userId;
	
	private String nickname;
	private String birthDate;
	
	
    @NotBlank(message = "이름은 필수 입력입니다.")
    @Size(max = 100)
    private String name;

    @NotBlank(message = "휴대폰 번호는 필수 입력입니다.")
    @Size(max = 13)
    private String phone;

    @NotBlank(message = "우편번호는 필수 입력입니다.")
    @Size(max = 10)
    private String zipcode;

    @NotBlank(message = "주소는 필수 입력입니다.")
    @Size(max = 300)
    private String address;

    @NotBlank(message = "상세주소는 필수 입력입니다.")
    @Size(max = 255)
    private String addressDetail;

    // 비밀번호 변경용 — 선택 입력
    @Size(min = 8, max = 64, message = "비밀번호는 8~64자여야 합니다.")
    private String newPassword;

    @Size(min = 8, max = 64)
    private String confirmPassword;
    
    @NotBlank(message = "이메일은 필수 입력입니다.")
    private String email;
    
    
}
