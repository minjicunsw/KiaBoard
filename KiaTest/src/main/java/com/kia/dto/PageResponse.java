package com.kia.dto;

import java.util.List;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;


@Data   // getter, setter, toString, equals, hashCode 자동 생성
@NoArgsConstructor  // 기본 생성자
@AllArgsConstructor // 모든 필드 받는 생성자
public class PageResponse<T> {
    private List<T> content;
    private int page;
    private int size;
    private long totalElements;
    private int totalPages;
    private boolean first;
    private boolean last;
}