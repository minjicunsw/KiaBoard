package com.kia.service;

public interface EmailVerifyService {
	/** 코드 발송 (3분 TTL) */
    void sendCode(String email);

    /** 코드 확인(성공 시 true, 실패 시 예외 또는 false) */
    boolean verify(String email, String code);

    /** 회원가입 시 최종 확인용 */
    boolean isVerified(String email);

    /** 가입 완료 후 정리(선택) */
    void cleanup(String email);
}
