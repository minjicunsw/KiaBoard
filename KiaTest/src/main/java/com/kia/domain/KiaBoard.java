package com.kia.domain;

import java.time.LocalDateTime;

import lombok.Data;

@Data
public class KiaBoard {
	private Long id;
	private Integer rowNo; // 화면용 번호
	private String title;
	private String content;
	private String writer;
	private Integer views;
	private LocalDateTime createdAt;
	private LocalDateTime updatedAt;

}
