package com.kia.service;

import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.Objects;

import org.springframework.mail.MailSender;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.kia.domain.EmailVerify;
import com.kia.mapper.EmailVerifyMapper;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class EmailVerifyServiceImpl implements EmailVerifyService {

	  private final EmailVerifyMapper emailVerifyMapper;
	    private final MailSender mailSender; // 실제 메일 전송용 (인터페이스/빈으로 가정)

	    private static final int CODE_LEN = 6;
	    private static final int TTL_MINUTES = 3;       // ★ 3분 TTL
	    private static final int MAX_ATTEMPTS = 5;      // 실무: 시도 횟수 제한 권장

	    @Override
	    @Transactional
	    public void sendCode(String email) {
	        Objects.requireNonNull(email, "이메일이 없습니다.");
	        String norm = normalizeEmail(email);

	        // 1) 6자리 코드 생성
	        String code = generateNumericCode(CODE_LEN);

	        // 2) DB upsert (만료=현재+3분, verified='N', attempts=0)
	        EmailVerify ev = new EmailVerify();
	        ev.setEmail(norm);
	        ev.setCode(code);
	        ev.setExpiresAt(LocalDateTime.now().plusMinutes(TTL_MINUTES));
	        emailVerifyMapper.upsertForSend(ev);

	     // 3) 메일 발송 (비동기 권장)
	        SimpleMailMessage message = new SimpleMailMessage();
	        message.setTo(norm); // 수신자
	        message.setSubject("[KiaBoard] 이메일 인증코드");
	        message.setText("인증코드: " + code + " (유효시간 " + TTL_MINUTES + "분)");

	        // from 주소는 설정 파일에서 spring.mail.username 을 읽거나 직접 지정
	        message.setFrom("noreply@kiaboard.com"); 

	        mailSender.send(message);

	        // (선택) 오래된 만료 데이터 정리
	        emailVerifyMapper.deleteExpired();
	    }

	    @Override
	    @Transactional
	    public boolean verify(String email, String code) {
	        Objects.requireNonNull(email, "이메일이 없습니다.");
	        Objects.requireNonNull(code, "코드가 없습니다.");
	        String norm = normalizeEmail(email);

	        EmailVerify ev = emailVerifyMapper.findByEmail(norm);
	        if (ev == null) {
	            throw new IllegalArgumentException("코드를 먼저 발송하세요.");
	        }

	        // 만료 강제 (백엔드가 최종 보안 장치)
	        if (ev.getExpiresAt() == null || ev.getExpiresAt().isBefore(LocalDateTime.now())) {
	            throw new IllegalArgumentException("인증코드가 만료되었습니다. 다시 발송하세요.");
	        }

	        // 시도 횟수 제한
	        if (ev.getAttempts() != null && ev.getAttempts() >= MAX_ATTEMPTS) {
	            throw new IllegalArgumentException("인증 시도 횟수를 초과했습니다. 다시 발송하세요.");
	        }

	        // 코드 일치 체크
	        boolean ok = ev.getCode() != null && ev.getCode().equals(code);
	        if (!ok) {
	            emailVerifyMapper.increaseAttempts(norm);
	            throw new IllegalArgumentException("인증코드가 올바르지 않습니다.");
	        }

	        // 성공 → VERIFIED = 'Y'로 표시(혹은 바로 삭제)
	        emailVerifyMapper.markVerified(norm);
	        return true;
	    }

	    @Override
	    @Transactional(readOnly = true)
	    public boolean isVerified(String email) {
	        if (email == null) return false;
	        EmailVerify ev = emailVerifyMapper.findByEmail(normalizeEmail(email));
	        return ev != null && "Y".equalsIgnoreCase(ev.getVerified());
	    }

	    @Override
	    @Transactional
	    public void cleanup(String email) {
	        if (email == null) return;
	        emailVerifyMapper.deleteByEmail(normalizeEmail(email));
	    }

	    // ===== util =====
	    private static String generateNumericCode(int len) {
	        SecureRandom r = new SecureRandom();
	        StringBuilder sb = new StringBuilder(len);
	        for (int i = 0; i < len; i++) sb.append(r.nextInt(10));
	        return sb.toString();
	    }

	    private static String normalizeEmail(String email) {
	        return email.trim().toLowerCase();
	    }
}