package com.kia.domain;

import java.time.LocalDateTime;

import lombok.Data;

@Data
public class Reply {
	
	private Long id;            // PK
    private Long postId;        // TB_KIA_BOARD.id
    private Long parentId;      // 부모 댓글 (null = 원댓글)
    private Long authorId;      // TB_MEMBER.id
    private String authorNickname; // 조인 표시용
    private String authorLoginId; // ★ 추가: 로그인 아이디(소유자 판별용)
    private String content;     // 본문
    private Integer depth;      // 0=댓글, 1=대댓글
    private Integer likeCount;  // 좋아요 수
    private String isDeleted;   // 'Y'/'N'
    private LocalDateTime  createdAt;
    private LocalDateTime  updatedAt;
    private Integer dislikeCount;
    private Integer reportCount;   // ★ 추가
}
