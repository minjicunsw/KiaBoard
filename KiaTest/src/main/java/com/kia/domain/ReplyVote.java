package com.kia.domain;

import lombok.Data;

@Data
public class ReplyVote {
    private Long id;
    private Long replyId;
    private String voteType; // "U","D","R"
    private Long memberId;   // null 가능(익명)
    private String deviceId; // null 가능(로그인도 같이 보냄 권장)
}
