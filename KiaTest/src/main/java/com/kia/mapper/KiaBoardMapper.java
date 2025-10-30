package com.kia.mapper;

import java.util.List;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import com.kia.domain.KiaBoard;



@Mapper // 👈 @MapperScan을 쓰지 않는다면 반드시 @Mapper 달기
public interface KiaBoardMapper {

    // 목록/카운트는 네가 쓰던 @Param 이름과 XML에서 참조하는 이름이 일치하면 OK
    List<KiaBoard> findAll(
            @Param("searchType") String searchType,
            @Param("keyword") String keyword,
            @Param("periodMonths") int periodMonths,
            @Param("offset") int offset,
            @Param("size") int size
    );

    long count(
            @Param("searchType") String searchType,
            @Param("keyword") String keyword,
            @Param("periodMonths") int periodMonths
    );

    // ⛳️ 중요: 단일 스칼라 파라미터는 @Param("id")를 반드시 붙여!
    KiaBoard findById(@Param("id") Long id);

    // insert/update/delete는 int 반환으로 두는 게 일반적(영향 행 수)
    int insert(KiaBoard board);

    int update(KiaBoard board);

    int delete(@Param("id") Long id);         // ⛳️ @Param("id")

    int increaseHit(@Param("id") Long id);    // ⛳️ @Param("id")
}