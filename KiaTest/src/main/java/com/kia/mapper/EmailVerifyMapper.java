package com.kia.mapper;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import com.kia.domain.EmailVerify;

@Mapper
public interface EmailVerifyMapper {
    EmailVerify findByEmail(@Param("email") String email);

    /** 없으면 INSERT, 있으면 UPDATE (코드/만료/verified/attempts 초기화) */
    int upsertForSend(EmailVerify ev);

    int markVerified(@Param("email") String email);

    int deleteByEmail(@Param("email") String email);

    /** 만료 레코드 일괄 정리 */
    int deleteExpired();

    /** 시도횟수 +1 */
    int increaseAttempts(@Param("email") String email);
}
