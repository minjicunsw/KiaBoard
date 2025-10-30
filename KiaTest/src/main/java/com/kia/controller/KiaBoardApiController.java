package com.kia.controller;

import java.net.URI;

import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.core.userdetails.User;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.kia.domain.KiaBoard;
import com.kia.domain.Member;
import com.kia.dto.PageResponse;
import com.kia.mapper.MemberMapper;
import com.kia.service.KiaBoardService;

import lombok.RequiredArgsConstructor;

@RestController
@RequiredArgsConstructor
@RequestMapping(
        value = "/api/kiaboard",
        produces = MediaType.APPLICATION_JSON_VALUE + ";charset=UTF-8"
)
public class KiaBoardApiController {

	private final KiaBoardService service;
    private final MemberMapper memberMapper; // ★ 닉네임 조회

    /** 목록 (공개) */
    @GetMapping
    public ResponseEntity<PageResponse<KiaBoard>> list(
            @RequestParam(name = "searchType", defaultValue = "title") String searchType,
            @RequestParam(name = "keyword", defaultValue = "") String keyword,
            @RequestParam(name = "periodMonths", defaultValue = "0") int periodMonths,
            @RequestParam(name = "page", defaultValue = "0") int page,
            @RequestParam(name = "size", defaultValue = "10") int size
    ) {
        return ResponseEntity.ok(service.list(searchType, keyword, periodMonths, page, size));
    }

    /** 상세 (공개, 기본 조회수 증가) */
    @GetMapping("/{id}")
    public ResponseEntity<KiaBoard> get(
            @PathVariable("id") Long id,
            @RequestParam(name = "increaseHit", defaultValue = "true") boolean increaseHit
    ) {
        KiaBoard b = service.get(id, increaseHit);
        return (b != null) ? ResponseEntity.ok(b) : ResponseEntity.notFound().build();
    }

    /** 등록 (회원, JSON) — 작성자 이름을 '닉네임'으로 저장 */
    @PreAuthorize("hasAuthority('ROLE_USER')")
    @PostMapping(consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<Long> create(
            @RequestBody KiaBoard board,
            @AuthenticationPrincipal User user
    ) {
        // 로그인 아이디로 회원 조회 → 닉네임 추출
        String loginId = user.getUsername();
        String writerToSave = loginId; // 기본 fallback
        Member m = memberMapper.selectByLoginId(loginId);
        if (m != null && m.getNickname() != null && !m.getNickname().isBlank()) {
            writerToSave = m.getNickname();
        }
        board.setWriter(writerToSave); // ★ 화면 표시용 필드에는 닉네임 저장

        Long id = service.create(board);
        return ResponseEntity.created(URI.create("/kiaboard/" + id)).body(id);
    }

    /** 수정 (회원, JSON) — 권한 체크는 여전히 loginId 기반 */
    @PreAuthorize("hasAuthority('ROLE_USER')")
    @PutMapping(value = "/{id}", consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<?> update(
            @PathVariable("id") Long id,
            @RequestBody KiaBoard board,
            @AuthenticationPrincipal User user
    ) {
        boolean ok = service.update(id, board, user.getUsername()); // loginId로 권한 검증
        return ok ? ResponseEntity.noContent().build()
                  : ResponseEntity.status(HttpStatus.FORBIDDEN)
                                  .contentType(MediaType.APPLICATION_JSON)
                                  .body("{\"error\":\"수정 권한이 없습니다.\"}");
    }

    /** 삭제 (회원) — 권한 체크는 여전히 loginId 기반 */
    @PreAuthorize("hasAuthority('ROLE_USER')")
    @DeleteMapping("/{id}")
    public ResponseEntity<?> delete(
            @PathVariable("id") Long id,
            @AuthenticationPrincipal User user
    ) {
        try {
            boolean ok = service.delete(id, user.getUsername()); // loginId로 권한 검증
            return ok ? ResponseEntity.noContent().build()
                      : ResponseEntity.status(HttpStatus.FORBIDDEN)
                                      .contentType(MediaType.APPLICATION_JSON)
                                      .body("{\"error\":\"삭제 권한이 없습니다.\"}");
        } catch (IllegalStateException e) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                                 .contentType(MediaType.APPLICATION_JSON)
                                 .body("{\"error\":\"" + escapeJson(e.getMessage()) + "\"}");
        }
    }

    // 간단 JSON escape
    private static String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}