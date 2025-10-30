package com.kia.service;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import com.kia.domain.Reply;
import com.kia.domain.ReplyVote;
import com.kia.mapper.ReplyMapper;
import com.kia.mapper.ReplyVoteMapper;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ReplyServiceImpl implements ReplyService {

    private final ReplyMapper replyMapper;
    private final ReplyVoteMapper replyVoteMapper;

    @Override
    public List<Reply> getRepliesOfPost(Long postId) {
        return replyMapper.selectByPostId(postId);
    }

    @Override
    @Transactional
    public Long writeRoot(Long postId, Long authorId, String content) {
        validate(postId, authorId, content);
        Reply r = new Reply();
        r.setPostId(postId);
        r.setParentId(null);
        r.setAuthorId(authorId);
        r.setContent(content.trim());
        r.setDepth(0);
        r.setIsDeleted("N");
        r.setLikeCount(0);
        replyMapper.insert(r);
        return r.getId();
    }

    @Override
    @Transactional
    public Long writeChild(Long postId, Long parentId, Long authorId, String content) {
        validate(postId, authorId, content);
        if (parentId == null) throw new IllegalArgumentException("parentId is required.");

        Reply parent = replyMapper.selectById(parentId);
        if (parent == null || !"N".equals(parent.getIsDeleted())) {
            throw new IllegalStateException("부모 댓글이 없거나 삭제됨.");
        }

        Reply r = new Reply();
        r.setPostId(postId);
        r.setParentId(parentId);
        r.setAuthorId(authorId);
        r.setContent(content.trim());
        r.setDepth(1);
        r.setIsDeleted("N");
        r.setLikeCount(0);
        replyMapper.insert(r);
        return r.getId();
    }

    @Override
    @Transactional
    public void edit(Long replyId, Long authorId, String content) {
        if (!StringUtils.hasText(content)) throw new IllegalArgumentException("content is empty.");
        int rows = replyMapper.updateContent(replyId, authorId, content.trim());
        if (rows == 0) throw new IllegalStateException("본인 글만 수정 가능하거나 존재하지 않습니다.");
    }

    @Override
    @Transactional
    public void deleteSoft(Long replyId, Long authorId) {
        int rows = replyMapper.softDelete(replyId, authorId);
        if (rows == 0) throw new IllegalStateException("본인 글만 삭제 가능하거나 존재하지 않습니다.");
    }

    /**
     * 추천/반대/신고 - 하루 1회만 허용
     */
    @Override
    @Transactional
    public void voteOncePerDay(Long replyId, String voteType, Long memberId, String deviceId) {
        if (replyId == null) throw new IllegalArgumentException("replyId is null");
        if (!"U".equals(voteType) && !"D".equals(voteType) && !"R".equals(voteType))
            throw new IllegalArgumentException("invalid voteType");

        if ("U".equals(voteType)) {
            if (deviceId == null || deviceId.isBlank())
                throw new IllegalArgumentException("deviceId required for like");
            // (memberId OR deviceId) 기준 중복 체크는 Mapper에서 처리
        } else if ("D".equals(voteType)) {
            // ✅ 비회원 차단 (null 또는 0 이하인 경우)
            if (memberId == null || memberId <= 0) {
                throw new IllegalArgumentException("로그인이 필요합니다.");
            }
        } else { // "R"
            // ✅ 비회원 차단 (null 또는 0 이하인 경우)
            if (memberId == null || memberId <= 0) {
                throw new IllegalArgumentException("로그인이 필요합니다.");
            }
        }

        // 사전 중복 체크(친절 메시지) - 선택적: DB 유니크가 최종 방어선
        int dup = replyVoteMapper.countToday(replyId, voteType, memberId, deviceId);
        if (dup > 0) throw new IllegalStateException(alertMsg(voteType));

        try {
            ReplyVote v = new ReplyVote();
            v.setReplyId(replyId);
            v.setVoteType(voteType);
            v.setMemberId(memberId);   // 로그인 시 세팅
            v.setDeviceId(deviceId);   // 항상 세팅(로그인/비로그인 모두)
            replyVoteMapper.insertVote(v);
        } catch (org.springframework.dao.DuplicateKeyException e) {
            throw new IllegalStateException(alertMsg(voteType));
        }

        switch (voteType) {
            case "U" -> replyMapper.increaseLike(replyId);
            case "D" -> replyMapper.increaseDislike(replyId);
            case "R" -> replyMapper.increaseReport(replyId);
        }
    }

    private String alertMsg(String voteType) {
        return switch (voteType) {
            case "U" -> "이미 추천하셨습니다.";
            case "D" -> "이미 반대하셨습니다.";
            default  -> "이미 신고하셨습니다.";
        };
    }

    private void validate(Long postId, Long authorId, String content) {
        if (postId == null) throw new IllegalArgumentException("postId is null");
        if (authorId == null) throw new IllegalArgumentException("authorId is null");
        if (!StringUtils.hasText(content)) throw new IllegalArgumentException("content is empty");
    }
}