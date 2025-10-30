package com.kia.service;

import com.kia.dto.SignupReq;
import com.kia.dto.UserDetailReq;

public interface MemberService {
    boolean existsLoginId(String username);
    boolean existsNickname(String nickname);
    boolean existsByEmail(String email);

    void signup(SignupReq req); // 이메일 인증 완료 여부 확인 + 저장
    
    boolean matchesPassword(String loginId, String rawPassword);
    UserDetailReq loadUserDetail(String loginId);
    void changePassword(String loginId, String rawNewPassword);
    void updateContactAndName(String loginId, String name,
                              String phone, String zipcode,
                              String address, String addressDetail, String email);
	
}