package com.kia.controller;

import java.security.Principal;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.kia.domain.KiaBoard;
import com.kia.domain.Member;
import com.kia.mapper.MemberMapper;
import com.kia.service.KiaBoardService;

import lombok.RequiredArgsConstructor;

@Controller
@RequestMapping("/kiaboard")
@RequiredArgsConstructor
public class KiaBoardViewController {

	private final KiaBoardService kiaBoardService;
    private final MemberMapper memberMapper;    // ★ 추가 주입

    // 목록 화면
    @GetMapping("/list")
    public String listView() {
        return "kiaboard/list";
    }

    // 등록 화면 (로그인 필요)
    @PreAuthorize("isAuthenticated()")
    @GetMapping("/insert")
    public String insertView() {
        return "kiaboard/insert";
    }

    // ✅ 글 등록 처리 (POST) — 작성자를 '닉네임'으로 저장
    @PreAuthorize("isAuthenticated()") // 보안상 명시
    @PostMapping
    public String insertPost(@ModelAttribute KiaBoard form,
                             Principal principal,
                             RedirectAttributes ra) {
        // 로그인 보장되지만, 혹시 모를 null 대비
        String loginId = (principal != null) ? principal.getName() : null;

        String writerToSave = "익명";
        if (loginId != null) {
            // ★ loginId로 회원 조회 → 닉네임 사용
            //   (이미 존재하는 selectByLoginId를 사용)
            Member m = memberMapper.selectByLoginId(loginId); // SELECT ... WHERE LOGIN_ID = #{loginId}
            // 닉네임 있으면 닉네임, 없으면 loginId로 fallback
            if (m != null && m.getNickname() != null && !m.getNickname().isBlank()) {
                writerToSave = m.getNickname();
            } else {
                writerToSave = loginId;
            }
        }
        form.setWriter(writerToSave);

        Long id = kiaBoardService.create(form); // 서비스에서 DB insert 후 PK 반환

        ra.addFlashAttribute("message", "게시글이 등록되었습니다.");
        return "redirect:/kiaboard/" + id; // ✅ 저장 후 상세 화면으로 이동
    }

    // 상세 화면 (id는 숫자만 매칭)
    @GetMapping("/{id:\\d+}")
    public String detailView(@PathVariable("id") Long id, Model model) {
        model.addAttribute("id", id);
        return "kiaboard/detail";
    }

    // 수정 화면 (id는 숫자만 매칭)
    @GetMapping("/{id:\\d+}/edit")
    public String updateView(@PathVariable("id") Long id, Model model) {
        model.addAttribute("id", id);
        return "kiaboard/update";
    }


}
