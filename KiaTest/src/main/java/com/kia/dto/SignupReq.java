package com.kia.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class SignupReq {
	
	@NotBlank(message = "필수 입력 항목입니다.")
	  @Size(min=4, max=50)
	  private String loginId;

	  @NotBlank(message = "필수 입력 항목입니다.")
	  @Size(min=8, max=64)
	  private String password;

	  @NotBlank(message = "필수 입력 항목입니다.")
	  @Size(min=2, max=100)
	  private String name;

	  @NotBlank(message = "필수 입력 항목입니다.")
	  @Size(min=2, max=50)
	  private String nickname;

	  @NotBlank(message = "필수 입력 항목입니다.")
	  @Email
	  @Size(max=200)
	  private String email;

	  @NotBlank(message = "필수 입력 항목입니다.")
	  // 선택: 형식까지 강제하고 싶으면 패턴 추가
	  // @Pattern(regexp="^01[0-9]-\\d{3,4}-\\d{4}$", message="휴대폰 형식은 010-0000-0000")
	  private String phone;

	  @NotBlank(message = "필수 입력 항목입니다.")
	  @Size(max=300)
	  private String address;

	  @NotBlank(message = "필수 입력 항목입니다.")
	  @Size(max = 255)
	  private String addressDetail;

	  @NotBlank(message = "필수 입력 항목입니다.")
	  @Size(max = 10)
	  private String zipcode;

	  // 화면에서 조합해서 하나만 서버로 보낼 거면 birthDate만 필수로 유지
	  private String birthYear;
	  private String birthMonth;
	  private String birthDay;

	  @NotBlank(message = "필수 입력 항목입니다.")
	  // 선택: yyyy-MM-dd 형식 강제
	  // @Pattern(regexp="^\\d{4}-\\d{2}-\\d{2}$", message="생년월일은 yyyy-MM-dd 형식이어야 합니다.")
	  private String birthDate;
	    

}
