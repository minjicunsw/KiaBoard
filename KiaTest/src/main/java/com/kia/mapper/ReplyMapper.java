package com.kia.mapper;

import java.util.List;

import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import com.kia.domain.Reply;

@Mapper
public interface ReplyMapper {

    List<Reply> selectByPostId(@Param("postId") Long postId);

    Reply selectById(@Param("id") Long id);

    int insert(Reply reply);  // <selectKey>로 id 세팅

    int updateContent(@Param("replyId") Long replyId,
                      @Param("authorId") Long authorId,
                      @Param("content") String content);

    int softDelete(@Param("replyId") Long replyId,
                   @Param("authorId") Long authorId);

    int increaseLike(@Param("replyId") Long replyId);
    int increaseDislike(@Param("replyId") Long replyId);
    int increaseReport(@Param("replyId") Long replyId);

    int insertVoteHistory(@Param("replyId") Long replyId,
                          @Param("memberId") Long memberId,
                          @Param("voteType") String voteType); // 'L' or 'D'

    int countTodayVote(@Param("replyId") Long replyId,
                       @Param("memberId") Long memberId,
                       @Param("voteType") String voteType);
}