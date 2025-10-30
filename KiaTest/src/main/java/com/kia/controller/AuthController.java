package com.kia.controller;

import java.beans.PropertyEditorSupport;
import java.util.Map;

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
import org.springframework.web.bind.annotation.ResponseBody;

import com.kia.dto.SignupReq;
import com.kia.service.MemberService;

import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;

@Controller
@RequiredArgsConstructor
@RequestMapping("/auth")
public class AuthController {

    private final MemberService memberService;

    /**
     * 모든 String 입력값 trim 처리 (null 허용)
     */
    @InitBinder
    public void initBinder(WebDataBinder binder) {
        binder.registerCustomEditor(String.class, new PropertyEditorSupport() {
            @Override public void setAsText(String text) {
                setValue(text == null ? null : text.trim());
            }
            @Override public String getAsText() {
                Object value = getValue();
                return value == null ? "" : value.toString();
            }
        });
    }

    @GetMapping("/login")
    public String authLoginPage() {
        return "auth/login";
    }

    @GetMapping("/signup")
    public String signupPage(Model model) {
        // 최초 진입 시 빈 폼 주입
        if (!model.containsAttribute("form")) {
            model.addAttribute("form", new SignupReq());
        }
        // 주소 표시 input(읽기전용)에 넣어줄 값도 세팅 (빈 값이면 공백)
        bindAddressEchoToModel(model, null, null, null);
        return "auth/signup";
    }

    @PostMapping("/signup")
    public String doSignup(@ModelAttribute("form") @Valid SignupReq form,
                           BindingResult binding,
                           Model model) {
        // 검증 에러: 주소 보이는 input이 비지 않도록 모델에 다시 세팅
        if (binding.hasErrors()) {
            bindAddressEchoToModel(model, form.getZipcode(), form.getAddress(), form.getAddressDetail());
            return "auth/signup";
        }

        try {
            memberService.signup(form);
        } catch (IllegalArgumentException e) {
            // 서비스 단계에서 발생한 가입 불가 사유를 화면에 표시
            binding.reject("signup", e.getMessage());
            bindAddressEchoToModel(model, form.getZipcode(), form.getAddress(), form.getAddressDetail());
            return "auth/signup";
        } catch (Exception e) {
            // 기타 예외는 일반 메시지 처리(로그는 서비스/전역 예외처리에서 남긴다고 가정)
            binding.reject("signup", "회원가입 처리 중 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.");
            bindAddressEchoToModel(model, form.getZipcode(), form.getAddress(), form.getAddressDetail());
            return "auth/signup";
        }

        return "/auth/login";
    }
    
    
    @GetMapping("/api/auth/dup/email")
    @ResponseBody
    public Map<String, Object> dupEmail(@RequestParam("value") String email) {
        boolean exists = memberService.existsByEmail(email);
        return Map.of("exists", exists);
    }
    

    /**
     * 주소검색 팝업 콜백 (GET/POST 모두 허용)
     * 팝업에서 돌아올 때 화면의 읽기전용 input들에 바로 채울 수 있도록 모델에 심어둠.
     */
    @GetMapping("/jusoPopup")
    public String jusoPopupGet(
            Model model,
            @RequestParam(name = "roadAddr",      required = false) String roadAddr,
            @RequestParam(name = "roadAddrPart1", required = false) String roadAddrPart1,
            @RequestParam(name = "roadAddrPart2", required = false) String roadAddrPart2,
            @RequestParam(name = "roadFullAddr",  required = false) String roadFullAddr,
            @RequestParam(name = "jibunAddr",     required = false) String jibunAddr,
            @RequestParam(name = "zipNo",         required = false) String zipNo,
            @RequestParam(name = "addrDetail",    required = false) String addrDetail
    ) {
        model.addAttribute("roadAddr", roadAddr);
        model.addAttribute("roadAddrPart1", roadAddrPart1);
        model.addAttribute("roadAddrPart2", roadAddrPart2);
        model.addAttribute("roadFullAddr",  roadFullAddr);
        model.addAttribute("jibunAddr", jibunAddr);
        model.addAttribute("zipNo", zipNo);
        model.addAttribute("addrDetail", addrDetail);
        return "auth/jusoPopup";
    }

    @PostMapping("/jusoPopup")
    public String jusoPopupPost(
            Model model,
            @RequestParam(name = "roadAddr",      required = false) String roadAddr,
            @RequestParam(name = "roadAddrPart1", required = false) String roadAddrPart1,
            @RequestParam(name = "roadAddrPart2", required = false) String roadAddrPart2,
            @RequestParam(name = "roadFullAddr",  required = false) String roadFullAddr,
            @RequestParam(name = "jibunAddr",     required = false) String jibunAddr,
            @RequestParam(name = "zipNo",         required = false) String zipNo,
            @RequestParam(name = "addrDetail",    required = false) String addrDetail
    ) {
        model.addAttribute("roadAddr", roadAddr);
        model.addAttribute("roadAddrPart1", roadAddrPart1);
        model.addAttribute("roadAddrPart2", roadAddrPart2);
        model.addAttribute("roadFullAddr",  roadFullAddr);
        model.addAttribute("jibunAddr", jibunAddr);
        model.addAttribute("zipNo", zipNo);
        model.addAttribute("addrDetail", addrDetail);
        return "auth/jusoPopup";
    }

    /**
     * JSP의 읽기전용 주소 input( zipNo / roadAddr / addrDetail ) 에 값이 유지되도록 모델에 심어주는 헬퍼
     */
    private void bindAddressEchoToModel(Model model, String zip, String road, String detail) {
        model.addAttribute("zipNoEcho",     zip    == null ? "" : zip);
        model.addAttribute("roadAddrEcho",  road   == null ? "" : road);
        model.addAttribute("addrDetailEcho",detail == null ? "" : detail);
    }
}