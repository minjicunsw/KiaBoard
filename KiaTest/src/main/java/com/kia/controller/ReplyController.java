package com.kia.controller;

import java.util.List;
import java.util.Map;

import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.kia.domain.Member;
import com.kia.domain.Reply;
import com.kia.mapper.MemberMapper;
import com.kia.service.ReplyService;

import jakarta.servlet.http.Cookie;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;

@RestController
@RequiredArgsConstructor
@RequestMapping(value = "/replies", produces = MediaType.APPLICATION_JSON_VALUE)
@Slf4j
public class ReplyController {

    private final ReplyService replyService;
    private final MemberMapper memberMapper;

    /** 테스트 핑 */
    @GetMapping("/ping")
    public Map<String, Object> ping() {
        log.debug("GET /replies/ping");
        return Map.of("ok", true);
    }

    /** 로그인 유저 ID (없으면 예외) */
    private Long currentUserId(Authentication auth) {
        if (auth == null || !auth.isAuthenticated()) {
            throw new AccessDeniedException("로그인이 필요합니다.");
        }
        Member m = memberMapper.selectByLoginId(auth.getName());
        if (m == null) throw new IllegalStateException("사용자 정보를 찾을 수 없습니다.");
        return m.getId();
    }

    /** 로그인 유저 ID (없으면 null) */
    private Long currentUserIdIfPresent(Authentication auth) {
        if (auth == null || !auth.isAuthenticated()) return null;
        Member m = memberMapper.selectByLoginId(auth.getName());
        if (m == null) throw new IllegalStateException("사용자 정보를 찾을 수 없습니다.");
        return m.getId();
    }

    /** 디바이스 ID */
    private String resolveDeviceId(HttpServletRequest req) {
        String did = req.getHeader("X-Device-Id");
        if (did != null && !did.isBlank()) return did;
        if (req.getCookies() != null) {
            for (Cookie c : req.getCookies()) {
                if ("did".equals(c.getName()) && c.getValue() != null && !c.getValue().isBlank()) {
                    return c.getValue();
                }
            }
        }
        return null;
    }

    /** 댓글 목록 */
    @GetMapping("/{postId}")
    public List<Reply> list(@PathVariable("postId") Long postId) {
        log.debug("GET /replies/{}", postId);
        return replyService.getRepliesOfPost(postId);
    }

    /** 원댓글 작성 */
    @PostMapping(path = "/{postId}", consumes = MediaType.APPLICATION_FORM_URLENCODED_VALUE)
    public Map<String, Object> writeRoot(@PathVariable("postId") Long postId,
                                         @RequestParam("content") String content,
                                         Authentication auth) {
        Long authorId = currentUserId(auth);
        log.debug("POST /replies/{} (root) by {}, content={}", postId, authorId, content);
        Long id = replyService.writeRoot(postId, authorId, content);
        return Map.of("ok", true, "id", id);
    }

    /** 대댓글 작성 */
    @PostMapping(path = "/{postId}/{parentId}", consumes = MediaType.APPLICATION_FORM_URLENCODED_VALUE)
    public Map<String, Object> writeChild(@PathVariable("postId") Long postId,
                                          @PathVariable("parentId") Long parentId,
                                          @RequestParam("content") String content,
                                          Authentication auth) {
        Long authorId = currentUserId(auth);
        log.debug("POST /replies/{}/{} (child) by {}, content={}", postId, parentId, authorId, content);
        Long id = replyService.writeChild(postId, parentId, authorId, content);
        return Map.of("ok", true, "id", id);
    }

    /** 댓글 수정 */
    @PostMapping(path = "/{replyId}/edit", consumes = MediaType.APPLICATION_FORM_URLENCODED_VALUE)
    public Map<String, Object> edit(@PathVariable("replyId") Long replyId,
                                    @RequestParam("content") String content,
                                    Authentication auth) {
        Long uid = currentUserId(auth);
        log.debug("POST /replies/{}/edit by {}, content={}", replyId, uid, content);
        replyService.edit(replyId, uid, content);
        return Map.of("ok", true);
    }

    /** 댓글 삭제 */
    @PostMapping(path = "/{replyId}/delete", consumes = MediaType.APPLICATION_FORM_URLENCODED_VALUE)
    public Map<String, Object> delete(@PathVariable("replyId") Long replyId,
                                      @RequestParam(name = "postId", required = false) Long postId,
                                      Authentication auth) {
        Long uid = currentUserId(auth);
        log.debug("POST /replies/{}/delete by {}, postId={}", replyId, uid, postId);
        replyService.deleteSoft(replyId, uid);
        return Map.of("ok", true);
    }

    /** 좋아요 (추천) - 회원/비회원 */
    @PostMapping("/{replyId}/like")
    public Map<String, Object> like(@PathVariable("replyId") Long replyId,
                                    Authentication auth,
                                    HttpServletRequest request) {
        Long memberId = currentUserIdIfPresent(auth);
        String deviceId = resolveDeviceId(request);
        replyService.voteOncePerDay(replyId, "U", memberId, deviceId);
        return Map.of("ok", true);
    }

    /** 싫어요 (반대) - 회원만 */
    @PostMapping("/{replyId}/dislike")
    public Map<String, Object> dislike(@PathVariable("replyId") Long replyId,
                                       Authentication auth,
                                       HttpServletRequest request) {
        Long memberId = currentUserId(auth); // 회원만 가능
        String deviceId = resolveDeviceId(request);
        replyService.voteOncePerDay(replyId, "D", memberId, deviceId);
        return Map.of("ok", true);
    }

    /** 신고 - 회원만, 유저당 하루 1회 */
    @PostMapping("/{replyId}/report")
    public Map<String, Object> report(@PathVariable("replyId") Long replyId,
                                      Authentication auth,
                                      HttpServletRequest request) {
        Long memberId = currentUserId(auth); // 회원만 가능
        String deviceId = resolveDeviceId(request);
        replyService.voteOncePerDay(replyId, "R", memberId, deviceId);
        return Map.of("ok", true);
    }

    /** 공통 에러 핸들링 */
    @ExceptionHandler({ IllegalArgumentException.class, IllegalStateException.class })
    public ResponseEntity<Map<String, String>> badReq(RuntimeException e) {
        return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
    }
}