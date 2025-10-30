package com.kia.service;

import java.time.LocalDate;
import java.time.Period;
import java.time.format.DateTimeFormatter;
import java.time.format.DateTimeParseException;
import java.util.Objects;
import java.util.regex.Pattern;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.kia.domain.Member;
import com.kia.dto.SignupReq;
import com.kia.dto.UserDetailReq;
import com.kia.mapper.MemberMapper;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;

@Slf4j
@Service
@RequiredArgsConstructor
public class MemberServiceImpl implements MemberService {

    private final MemberMapper memberMapper;
    private final PasswordEncoder passwordEncoder;
    private final EmailVerifyService emailVerifyService;

    @Value("${feature.allow-duplicate-email:false}")
    private boolean allowDupEmail;

    private static final Pattern USERNAME_PTN = Pattern.compile("^[a-zA-Z0-9._-]{4,50}$");
    private static final Pattern EMAIL_PTN    = Pattern.compile("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$");
    private static final Pattern PHONE_PTN    = Pattern.compile("^0\\d{1,2}-?\\d{3,4}-?\\d{4}$");

    // ====== Exists API ======
    @Override
    @Transactional(readOnly = true)
    public boolean existsLoginId(String loginId) {
        String u = safeTrim(loginId);
        boolean exists = u != null && memberMapper.countByLoginId(u) > 0;
        log.debug("[existsLoginId] loginId={}, exists={}", loginId, exists);
        return exists;
    }

    @Override
    @Transactional(readOnly = true)
    public boolean existsNickname(String nickname) {
        String n = safeTrim(nickname);
        boolean exists = n != null && memberMapper.countByNickname(n) > 0;
        log.debug("[existsNickname] nickname={}, exists={}", nickname, exists);
        return exists;
    }

    @Override
    @Transactional(readOnly = true)
    public boolean existsByEmail(String email) {
        String e = normalizeEmail(email);
        boolean exists = e != null && memberMapper.countByEmail(e) > 0;
        log.debug("[existsByEmail] email={}, exists={}", e, exists);
        return exists;
    }

    // ====== Signup ======
    @Override
    @Transactional
    public void signup(SignupReq req) {
        Objects.requireNonNull(req, "요청이 없습니다.");
        log.info("=== [signup] start === loginId={}, email={}, phone={}", req.getLoginId(), req.getEmail(), req.getPhone());

        final String loginId       = safeTrim(req.getLoginId());
        final String rawPassword   = req.getPassword(); // trim 금지
        final String name          = safeTrim(req.getName());
        final String nickname      = safeTrim(req.getNickname());
        final String email         = normalizeEmail(req.getEmail());
        final String phone         = normalizePhone(req.getPhone());
        final String zipcode       = safeTrim(req.getZipcode());
        final String address       = safeTrim(req.getAddress());
        final String addressDetail = safeTrim(req.getAddressDetail());

        log.debug("[signup] parsed loginId={}, email={}, phone={}, zipcode={}", loginId, email, phone, zipcode);

        require(loginId != null && USERNAME_PTN.matcher(loginId).matches(), "아이디 형식이 올바르지 않습니다.");
        require(rawPassword != null && rawPassword.length() >= 8 && rawPassword.length() <= 64, "비밀번호 길이가 올바르지 않습니다.");
        require(name != null, "이름은 비어 있을 수 없습니다.");
        validateNickname(nickname);
        require(email != null && EMAIL_PTN.matcher(email).matches(), "이메일 형식이 올바르지 않습니다.");
        if (phone != null) require(PHONE_PTN.matcher(phone).matches(), "휴대폰 번호 형식이 올바르지 않습니다.");
        if (address != null) require(zipcode != null, "우편번호가 필요합니다.");

        LocalDate birthDate = parseBirthDate(req);
        if (birthDate != null) {
            require(!birthDate.isAfter(LocalDate.now()), "생년월일이 미래일 수 없습니다.");
            int age = Period.between(birthDate, LocalDate.now()).getYears();
            log.debug("[signup] birthDate={}, age={}", birthDate, age);
            require(age >= 14, "만 14세 이상만 가입할 수 있습니다.");
        }

        log.info("[signup] dup check ...");
        require(memberMapper.countByLoginId(loginId) == 0, "이미 존재하는 아이디입니다.");
        require(memberMapper.countByNickname(nickname) == 0, "이미 사용 중인 닉네임입니다.");
        if (!allowDupEmail) require(memberMapper.countByEmail(email) == 0, "이미 가입된 이메일입니다.");
        require(emailVerifyService.isVerified(email), "이메일 인증이 필요합니다.");

        final String encPwd = passwordEncoder.encode(rawPassword);
        Member m = new Member();
        m.setId(memberMapper.nextId());
        m.setLoginId(loginId);
        m.setPassword(encPwd);
        m.setName(name);
        m.setNickname(nickname);
        m.setEmail(email); // 회원가입은 중복 금지 정책
        m.setPhone(phone);
        m.setZipcode(zipcode);
        m.setAddress(address);
        m.setAddressDetail(addressDetail);
        m.setBirthDate(birthDate);
        m.setRole("ROLE_USER");
        m.setEnabled("Y");

        try {
            log.debug("[signup] INSERT {}", m);
            memberMapper.insert(m);
            log.info("[signup] inserted loginId={}", loginId);
        } catch (DuplicateKeyException dup) {
            log.error("[signup] DuplicateKeyException: {}", dup.getMessage());
            throw dup;
        }

        emailVerifyService.cleanup(email);
        log.info("=== [signup] done loginId={} ===", loginId);
    }

    private void validateNickname(String nickname) {
        log.debug("[validateNickname] input={}", nickname);

        if (nickname == null) {
            log.warn("[validateNickname] 닉네임 null");
            throw new IllegalArgumentException("닉네임을 입력하세요.");
        }

        String n = nickname.trim();
        if (n.length() < 2) {
            log.warn("[validateNickname] too short: {}", n);
            throw new IllegalArgumentException("닉네임은 최소 2자 이상이어야 합니다.");
        }

        if (!n.matches("^[가-힣a-zA-Z0-9]+$")) {
            log.warn("[validateNickname] invalid characters: {}", n);
            throw new IllegalArgumentException("닉네임은 한글, 영문, 숫자만 사용할 수 있습니다.");
        }

        int wlen = 0;
        for (int i = 0; i < n.length(); i++) {
            char c = n.charAt(i);
            wlen += (c >= '가' && c <= '힣') ? 2 : 1;
            if (wlen > 16) {
                log.warn("[validateNickname] too long wlen={} value={}", wlen, n);
                throw new IllegalArgumentException("닉네임은 (한글 2, 영문/숫자 1 기준) 총 16 이내여야 합니다.");
            }
        }

        log.debug("[validateNickname] valid nickname={}", n);
    }

    // ====== UserDetail ======
    /** (1) 비밀번호 일치 확인 */
    @Override
    @Transactional(readOnly = true)
    public boolean matchesPassword(String loginId, String rawPassword) {
        log.info("[matchesPassword] loginId={}, rawLen={}", loginId, (rawPassword == null ? 0 : rawPassword.length()));
        String encoded = memberMapper.findPwd(loginId);
        boolean ok = encoded != null && !encoded.isBlank() && passwordEncoder.matches(rawPassword, encoded);
        log.info("[matchesPassword] result={}", ok);
        return ok;
    }

    /** (2) 수정 폼 로딩 */
    @Override
    @Transactional(readOnly = true)
    public UserDetailReq loadUserDetail(String loginId) {
        log.debug("[loadUserDetail] loginId={}", loginId);
        Member m = memberMapper.findByLoginId(loginId);
        if (m == null) {
            log.warn("[loadUserDetail] not found loginId={}", loginId);
            throw new IllegalArgumentException("회원을 찾을 수 없습니다.");
        }
        UserDetailReq dto = new UserDetailReq();
        dto.setLoginId(m.getLoginId());
        dto.setEmail(m.getEmail());
        dto.setNickname(m.getNickname());
        if (m.getBirthDate() != null) dto.setBirthDate(m.getBirthDate().toString());
        else dto.setBirthDate("");
        dto.setName(nvl(m.getName()));
        dto.setPhone(nvl(m.getPhone()));
        dto.setZipcode(nvl(m.getZipcode()));
        dto.setAddress(nvl(m.getAddress()));
        dto.setAddressDetail(nvl(m.getAddressDetail()));
        log.debug("[loadUserDetail] dto={}", dto);
        return dto;
    }

    /** (3) 비밀번호 변경 */
    @Override
    @Transactional
    public void changePassword(String loginId, String rawNewPassword) {
        log.info("[changePassword] loginId={}, newLen={}", loginId, (rawNewPassword == null ? 0 : rawNewPassword.length()));
        if (rawNewPassword == null || rawNewPassword.length() < 8 || rawNewPassword.length() > 64) {
            log.warn("[changePassword] invalid length");
            throw new IllegalArgumentException("비밀번호는 8~64자여야 합니다.");
        }
        String enc = passwordEncoder.encode(rawNewPassword);
        int updated = memberMapper.updatePwd(loginId, enc);
        log.info("[changePassword] updated={}", updated);
        if (updated != 1) throw new IllegalStateException("비밀번호 변경에 실패했습니다.");
    }

    /** (4) 연락처/주소/이름/이메일 변경 */
    @Override
    @Transactional
    public void updateContactAndName(
            String loginId,
            String name,
            String phone,
            String zipcode,
            String address,
            String addressDetail,
            String email
    ) {
        log.info("[updateContactAndName] IN loginId={}, name={}, email={}, phone={}, zipcode={}, address={}, detail={}",
                loginId, name, email, phone, zipcode, address, addressDetail);

        // 기본 검증
        require(safeTrim(name) != null, "이름은 필수입니다.");
        String nPhone = normalizePhone(phone);
        require(nPhone == null || PHONE_PTN.matcher(nPhone).matches(), "휴대폰 번호 형식이 올바르지 않습니다.");

        // 현재 정보 조회 (이메일 변경 여부 판단)
        Member cur = memberMapper.findByLoginId(loginId);
        if (cur == null) throw new IllegalArgumentException("회원을 찾을 수 없습니다.");

        String newEmail = normalizeEmail(email);
        require(newEmail != null && EMAIL_PTN.matcher(newEmail).matches(), "이메일 형식이 올바르지 않습니다.");

        boolean emailChanged = !newEmail.equalsIgnoreCase(cur.getEmail());
        if (emailChanged) {
            // (1) 본인 제외 중복 체크
            if (memberMapper.countByEmailExceptLoginId(newEmail, loginId) > 0) {
                throw new IllegalArgumentException("이미 가입된 이메일입니다.");
            }
            // (2) 이메일 인증 여부
            if (!emailVerifyService.isVerified(newEmail)) {
                throw new IllegalArgumentException("이메일 인증이 필요합니다.");
            }
        }

        int updated = memberMapper.updateInfo(loginId, name, nPhone, zipcode, address, addressDetail, newEmail);
        log.info("[updateContactAndName] updated={}", updated);
        if (updated != 1) throw new IllegalStateException("회원 정보 변경에 실패했습니다.");

        if (emailChanged) {
            // 인증 토큰/캐시 정리
            emailVerifyService.cleanup(newEmail);
        }
    }

    // ===== helper =====
    private static String safeTrim(String s) {
        if (s == null) return null;
        String t = s.trim();
        return t.isEmpty() ? null : t;
    }

    private static String normalizeEmail(String email) {
        String e = safeTrim(email);
        return e == null ? null : e.toLowerCase();
    }

    private static String normalizePhone(String phone) {
        String p = phone == null ? null : phone.replaceAll("\\s+", "");
        if (p == null || p.isEmpty()) return null;
        if (p.matches("^\\d{10,11}$")) {
            if (p.length() == 10) {
                return p.substring(0, 3) + "-" + p.substring(3, 6) + "-" + p.substring(6);
            } else {
                return p.substring(0, 3) + "-" + p.substring(3, 7) + "-" + p.substring(7);
            }
        }
        return p;
    }

    private static void require(boolean cond, String msg) {
        if (!cond) {
            log.warn("[require] {}", msg);
            throw new IllegalArgumentException(msg);
        }
    }

    private static LocalDate parseBirthDate(SignupReq req) {
        String birth = safeTrim(req.getBirthDate());
        if (birth != null) {
            try {
                return LocalDate.parse(birth, DateTimeFormatter.ISO_LOCAL_DATE);
            } catch (DateTimeParseException e) {
                log.error("[parseBirthDate] invalid format: {}", birth);
                throw new IllegalArgumentException("생년월일 형식이 올바르지 않습니다.(yyyy-MM-dd)");
            }
        }
        return null;
    }

    private static String nvl(String s) { return (s == null) ? "" : s; }
}