package com.kia.controller;

import java.security.Principal;
import java.time.Duration;
import java.time.Instant;

import org.springframework.beans.propertyeditors.StringTrimmerEditor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.WebDataBinder;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.InitBinder;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.kia.dto.UserDetailReq;
import com.kia.service.MemberService;

import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;

@Slf4j
@Controller
@RequestMapping("/mypage")
@RequiredArgsConstructor
@PreAuthorize("isAuthenticated()")
public class MypageController {

    private final MemberService memberService;

    /** 세션키 & 유효시간(원하면 조정) */
    private static final String PWD_VERIFIED_AT = "pwdVerifiedAt";
    private static final Duration PWD_VERIFY_TTL = Duration.ofMinutes(30);

    /** 빈 문자열("")을 null 로 변환해서 비번 미변경시 @Size 검증 회피 */
    @InitBinder
    public void initBinder(WebDataBinder binder) {
        binder.registerCustomEditor(String.class, new StringTrimmerEditor(true));
    }

    /** 1단계: 비밀번호 확인 화면 */
    @GetMapping("/pwdCheck")
    public String pwdCheckForm(Model model, @ModelAttribute("error") String flashErr) {
        log.info("[GET /mypage/pwdCheck] open, flashErr={}", flashErr);
        if (flashErr != null && !flashErr.isBlank()) {
            model.addAttribute("error", flashErr);
        }
        return "mypage/pwdCheck";
    }

    /** 1단계: 비밀번호 검증 */
    @PostMapping("/pwdCheck")
    public String verifyPassword(@RequestParam("currentPassword") String currentPassword,
                                 Principal principal,
                                 HttpSession session,
                                 Model model) {
        final String loginId = principal.getName();
        log.info("[POST /mypage/pwdCheck] try verify, loginId={}, pwLen={}",
                loginId, currentPassword == null ? 0 : currentPassword.length());

        boolean valid = memberService.matchesPassword(loginId, currentPassword);
        log.info("[POST /mypage/pwdCheck] verify result valid={}", valid);

        if (!valid) {
            model.addAttribute("error", "비밀번호가 올바르지 않습니다.");
            return "mypage/pwdCheck";
        }

        session.setAttribute(PWD_VERIFIED_AT, Instant.now());
        log.info("[POST /mypage/pwdCheck] verified OK -> redirect /mypage/userEdit");
        return "redirect:/mypage/userEdit";
    }

    /** 2단계: 내 정보 수정 화면 (세션 게이트) */
    @GetMapping("/userEdit")
    public String editView(Principal principal, HttpSession session, RedirectAttributes ra, Model model) {
        boolean verified = isVerifiedRecently(session);
        log.info("[GET /mypage/userEdit] verifiedRecently={}", verified);

        if (!verified) {
            ra.addFlashAttribute("error", "보안을 위해 비밀번호를 다시 확인해주세요.");
            log.warn("[GET /mypage/userEdit] gate block -> redirect /mypage/pwdCheck");
            return "redirect:/mypage/pwdCheck";
        }
        final String loginId = principal.getName();
        log.info("[GET /mypage/userEdit] load form for loginId={}", loginId);

        UserDetailReq form = memberService.loadUserDetail(loginId);
        form.setLoginId(loginId); // 방어
        model.addAttribute("form", form);
        return "mypage/userEdit";
    }

    /** 2단계: 수정 처리 (세션 게이트) */
    @PostMapping("/userEdit")
    public String edit(@Valid @ModelAttribute("form") UserDetailReq form,
                       BindingResult binding,
                       Principal principal,
                       HttpSession session,
                       RedirectAttributes ra,
                       Model model) {
        boolean verified = isVerifiedRecently(session);
        final String loginId = principal.getName();
        form.setLoginId(loginId); // 서버 확정

        log.info("[POST /mypage/userEdit] enter loginId={}, email={}, phone={}, zip={}, addr={}, addrDtl={}",
                loginId, form.getEmail(), form.getPhone(), form.getZipcode(), form.getAddress(), form.getAddressDetail());
        log.debug("[POST /mypage/userEdit] raw form: {}", form);

        if (!verified) {
            ra.addFlashAttribute("error", "보안을 위해 비밀번호를 다시 확인해주세요.");
            log.warn("[POST /mypage/userEdit] gate block -> redirect /mypage/pwdCheck");
            return "redirect:/mypage/pwdCheck";
        }

        if (binding.hasErrors()) {
            log.warn("[POST /mypage/userEdit] binding errors={}", binding.getAllErrors());
            hydrateReadonlyFields(form, loginId);
            return "mypage/userEdit";
        }

        // 비밀번호 변경(선택)
        boolean pwReq = hasText(form.getNewPassword()) || hasText(form.getConfirmPassword());
        log.info("[POST /mypage/userEdit] passwordChangeRequested={}", pwReq);
        if (pwReq) {
            int npLen = form.getNewPassword() == null ? 0 : form.getNewPassword().length();
            int cpLen = form.getConfirmPassword() == null ? 0 : form.getConfirmPassword().length();
            log.info("[POST /mypage/userEdit] pw lens new={}, confirm={}", npLen, cpLen);

            if (!hasText(form.getNewPassword()) || !hasText(form.getConfirmPassword())) {
                log.warn("[POST /mypage/userEdit] password fields incomplete");
                binding.rejectValue("confirmPassword", "required", "새 비밀번호를 둘 다 입력하세요.");
                hydrateReadonlyFields(form, loginId);
                return "mypage/userEdit";
            }
            if (npLen < 8 || npLen > 64) {
                log.warn("[POST /mypage/userEdit] new password length invalid={}", npLen);
                binding.rejectValue("newPassword", "length", "비밀번호는 8~64자여야 합니다.");
                hydrateReadonlyFields(form, loginId);
                return "mypage/userEdit";
            }
            if (!form.getNewPassword().equals(form.getConfirmPassword())) {
                log.warn("[POST /mypage/userEdit] password mismatch");
                binding.rejectValue("confirmPassword", "mismatch", "새 비밀번호와 확인이 일치하지 않습니다.");
                hydrateReadonlyFields(form, loginId);
                return "mypage/userEdit";
            }
            log.info("[POST /mypage/userEdit] call changePassword(loginId={})", loginId);
            memberService.changePassword(loginId, form.getNewPassword());
        }

        try {
            log.info("[POST /mypage/userEdit] call updateContactAndName(loginId={})", loginId);
            memberService.updateContactAndName(
                loginId,
                form.getName(),
                form.getPhone(),
                form.getZipcode(),
                form.getAddress(),
                form.getAddressDetail(),
                form.getEmail()
            );
            log.info("[POST /mypage/userEdit] update success -> redirect to /kiaboard/list");
            ra.addFlashAttribute("message", "회원정보가 수정되었습니다.");
            return "redirect:/kiaboard/list"; // ✅ 성공 시 게시판으로 이동
        } catch (IllegalArgumentException | IllegalStateException e) {
            log.warn("[POST /mypage/userEdit] update failed: {}", e.getMessage());
            model.addAttribute("error", e.getMessage());
            hydrateReadonlyFields(form, loginId);
            return "mypage/userEdit";
        }
    }

    /** 에러로 뷰 복귀 시 읽기 전용 필드 재주입 */
    private void hydrateReadonlyFields(UserDetailReq form, String loginId) {
        log.debug("[hydrateReadonlyFields] loginId={}", loginId);
        UserDetailReq fromDb = memberService.loadUserDetail(loginId);
        form.setLoginId(loginId);
        form.setNickname(fromDb.getNickname());
        form.setName(fromDb.getName());
        form.setBirthDate(fromDb.getBirthDate());
        // 이메일/연락처/주소는 사용자 입력 유지
    }

    private boolean isVerifiedRecently(HttpSession session) {
        Object v = session.getAttribute(PWD_VERIFIED_AT);
        if (!(v instanceof Instant)) return false;
        Instant at = (Instant) v;
        boolean ok = Instant.now().isBefore(at.plus(PWD_VERIFY_TTL));
        if (!ok) log.info("[verifyGate] TTL expired: at={}, ttlMin={}", at, PWD_VERIFY_TTL.toMinutes());
        return ok;
    }

    private boolean hasText(String s) {
        return s != null && !s.trim().isEmpty();
    }
}