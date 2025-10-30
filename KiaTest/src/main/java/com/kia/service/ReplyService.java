package com.kia.service;

import java.util.List;
import com.kia.domain.Reply;

public interface ReplyService {
    List<Reply> getRepliesOfPost(Long postId);
    Long writeRoot(Long postId, Long authorId, String content);
    Long writeChild(Long postId, Long parentId, Long authorId, String content);
    void edit(Long replyId, Long authorId, String content);
    void deleteSoft(Long replyId, Long authorId);
    void voteOncePerDay(Long replyId, String voteType, Long memberId, String deviceId);
}