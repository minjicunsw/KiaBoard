package com.kia.mapper;

import java.time.LocalDate;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import com.kia.domain.Member;

@Mapper
public interface MemberMapper {
	// 중복체크(가볍고 안전)
    int countByLoginId(@Param("loginId") String loginId);
    int countByNickname(@Param("nickname") String nickname);
    int countByEmail(@Param("email") String email);                    // ← 추가
    
    // (프로필 수정용) 자기 자신 제외 중복체크
    int countByNicknameExceptId(@Param("nickname") String nickname, @Param("id") long id);
    int countByEmailExceptId(@Param("email") String email, @Param("id") long id); // ← 선택 추가

    // 단건조회(로그인/조회 등에 필요하면 사용)
    Member findByLoginId(@Param("loginId") String loginId);
    Member findByNickname(@Param("nickname") String nickname);
    Member findByEmail(@Param("email") String email);

    long nextId();
    int insert(Member member);
    
    Member selectByLoginId(@Param("loginId") String loginId);
    
    // ===== 업데이트 =====
 // 비밀번호 관련
    String findPwd(@Param("loginId") String loginId);
    int updatePwd(@Param("loginId") String loginId, @Param("encodedPassword") String encodedPassword);

    // 프로필 수정
    int updateInfo(@Param("loginId") String loginId,
                   @Param("name") String name,
                   @Param("phone") String phone,
                   @Param("zipcode") String zipcode,
                   @Param("address") String address,
                   @Param("addressDetail") String addressDetail,
                   @Param("email") String email
    );
    
 // 신규: 로그인ID 기준 본인 제외 중복 체크
    int countByEmailExceptLoginId(@Param("email") String email, @Param("loginId") String loginId);
    
}
