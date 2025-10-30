package com.kia.mapper;

import org.apache.ibatis.annotations.Param;

import com.kia.domain.ReplyVote;

public interface ReplyVoteMapper {

    int countToday(
        @Param("replyId")  Long replyId,
        @Param("voteType") String voteType,  // "U" | "D" | "R"
        @Param("memberId") Long memberId,
        @Param("deviceId") String deviceId
    );

    int insertVote(ReplyVote v); // v.replyId, v.memberId, v.deviceId, v.voteType 사용
}