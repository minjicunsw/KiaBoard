package com.kia.controller;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.kia.service.EmailVerifyService;

import lombok.RequiredArgsConstructor;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/auth/email")
public class EmailVerifyApiController {
	 private final EmailVerifyService emailVerifyService;

	 /** 인증 코드 발송 */
	    @PostMapping("/send")
	    public ResponseEntity<?> send(@RequestParam("email") String email) {
	        if (email == null || email.isBlank()) {
	            return ResponseEntity.badRequest().body("email is required");
	        }
	        try { // MOD
	            emailVerifyService.sendCode(email);
	            return ResponseEntity.ok().build();
	        } catch (IllegalArgumentException e) { // MOD
	            return ResponseEntity.badRequest().body(e.getMessage());
	        } catch (Exception e) { // MOD: 예기치 못한 오류 방어
	            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
	                                 .body("서버 내부 오류");
	        }
	    }

	    /** 인증 코드 검증 */
	    @PostMapping("/verify")
	    public ResponseEntity<?> verify(@RequestParam("email") String email,
	                                    @RequestParam("code") String code) {
	        if (email == null || email.isBlank() || code == null || code.isBlank()) {
	            return ResponseEntity.badRequest().body("email and code are required");
	        }
	        try { // MOD
	            // 서비스가 boolean을 리턴하든(ok) 예외를 던지든 모두 커버
	            boolean ok = emailVerifyService.verify(email, code);
	            if (ok) return ResponseEntity.ok().build();
	            return ResponseEntity.badRequest().body("코드가 올바르지 않거나 만료되었습니다.");
	        } catch (IllegalArgumentException e) { // MOD
	            // 예: "인증코드가 올바르지 않습니다", "만료되었습니다" 등
	            return ResponseEntity.badRequest().body(e.getMessage());
	        } catch (Exception e) { // MOD
	            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
	                                 .body("서버 내부 오류");
	        }
	    }
}
