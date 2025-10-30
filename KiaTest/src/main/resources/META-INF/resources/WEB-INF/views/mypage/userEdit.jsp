<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c"   uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8"/>
  <title>내 정보</title>
  <style>
    body { font-family: system-ui,-apple-system,'Segoe UI',Roboto,'Noto Sans KR',sans-serif; margin: 40px; background:#fafafa; }
    .wrap { max-width: 760px; margin: 0 auto; }
    .topbar { display:flex; justify-content: flex-end; gap:10px; margin-bottom:14px; font-size:14px; }
    .box { padding: 24px; border: 1px solid #e5e5e5; border-radius: 12px; background:#fff; }
    .row { margin: 12px 0 }
    .grid { display:grid; grid-template-columns: 160px 1fr; gap:10px; align-items:center; }
    .lbl { color:#333; }
    input { width:100%; padding:10px; border:1px solid #ddd; border-radius:8px; }
    input[disabled], input[readonly] { background:#f7f7f7; color:#444; }
    .inline { display:flex; gap:8px; align-items:center; flex-wrap:wrap; }
    .w120 { width:120px; }
    .btn { padding: 10px 14px; border:1px solid #111; background:#111; color:#fff; border-radius:8px; cursor:pointer; }
    .btn.sub { background:#fafafa; color:#111; border-color:#ddd; }
    .err { color:#d00; font-size:12px; margin-top:4px; }
    .ok  { color:#059669; font-size:12px; margin-top:4px; }
    .muted { color:#666; font-size:13px; }
    .section { margin-top: 22px; padding-top: 14px; border-top:1px dashed #eee; }
    .actions { display:flex; gap:8px; margin-top:16px; }
    .alert { padding:10px 12px; border-radius:8px; }
    .alert.ok  { background:#ecfdf5; color:#065f46; border:1px solid #a7f3d0; }
    .alert.err { background:#fef2f2; color:#991b1b; border:1px solid #fecaca; }
  </style>
</head>
<body>
<div class="wrap">
  <!-- 상단 우측: 로그인 사용자 / 로그아웃 -->
  <div class="topbar">
    <sec:authorize access="isAuthenticated()">
      <span><strong><sec:authentication property="name"/></strong> 님</span>
      <form action="${pageContext.request.contextPath}/auth/logout" method="post" style="display:inline;">
        <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
        <button type="submit" class="btn sub" style="padding:6px 10px;">로그아웃</button>
      </form>
    </sec:authorize>
  </div>

  <div class="box">
    <h2 style="margin:0 0 4px;">내 정보</h2>

    <!-- 서버 메시지 -->
    <c:if test="${not empty message}">
      <div class="row"><div class="alert ok">${message}</div></div>
    </c:if>
    <c:if test="${not empty error}">
      <div class="row"><div class="alert err">${error}</div></div>
    </c:if>
    <form:errors path="*" element="div" cssClass="alert err"/>

    <!-- 폼 -->
    <form:form method="post" modelAttribute="form" action="${pageContext.request.contextPath}/mypage/userEdit" id="editForm">
      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

      <!-- 읽기 전용 정보들 -->
      <div class="row grid">
        <div class="lbl">아이디</div>
        <input type="text" value="${form.loginId}" readonly="readonly" aria-readonly="true"/>
      </div>

      <div class="row grid">
        <div class="lbl">닉네임</div>
        <input type="text" value="${form.nickname}" disabled="disabled"/>
        <input type="hidden" name="nickname" value="${form.nickname}" />
      </div>

      <div class="row grid">
        <div class="lbl">이름</div>
        <input type="text" value="${form.name}" disabled="disabled"/>
        <input type="hidden" name="name" value="${form.name}" />
      </div>

      <div class="row grid">
        <div class="lbl">생년월일</div>
        <input type="text" value="${form.birthDate}" disabled="disabled"/>
        <input type="hidden" name="birthDate" value="${form.birthDate}" />
      </div>

      <!-- 수정 가능: 이메일 -->
      <div class="section">
        <h3 style="margin:0 0 8px;">이메일</h3>
        <div class="row grid">
          <div class="lbl">이메일</div>
          <div>
            <form:input path="email" id="email" placeholder="you@example.com" maxlength="254"/>
            <form:errors path="email" cssClass="err"/>
            <div id="emailMsg" class="muted" style="margin-top:6px;"></div>

            <!-- 인증 영역 -->
            <div class="inline" style="margin-top:8px;">
              <button type="button" class="btn sub" id="btnSendCode">인증요청</button>
              <input type="text" id="code" class="w120" placeholder="인증코드" />
              <button type="button" class="btn sub" id="btnVerify">인증확인</button>
              <span id="verifyMsg" class="muted" style="margin-left:6px;"></span>
              <!-- 카운트다운: JS가 채움 (EL/커스텀함수 없음) -->
              <span id="countdown" class="muted" style="margin-left:6px;"></span>
            </div>
            <input type="hidden" id="emailVerified" name="emailVerified" value="false"/>
          </div>
        </div>
      </div>

      <!-- 수정 가능: 휴대폰 -->
      <div class="section">
        <h3 style="margin:0 0 8px;">연락처</h3>
        <div class="row grid">
          <div class="lbl">휴대폰</div>
          <div>
            <form:input path="phone" id="phone" maxlength="13" placeholder="010-0000-0000" oninput="autoHyphen(this)"/>
            <form:errors path="phone" cssClass="err"/>
          </div>
        </div>
      </div>

      <!-- 수정 가능: 주소 -->
      <div class="section">
        <h3 style="margin:0 0 8px;">주소</h3>
        <div class="row grid">
          <div class="lbl">우편번호</div>
          <div class="inline">
            <form:input path="zipcode" id="zipcode" cssClass="w120" readonly="true"/>
            <button class="btn sub" type="button" onclick="openJusoPopup()">주소검색</button>
          </div>
        </div>
        <div class="row grid">
          <div class="lbl">도로명 주소</div>
          <form:input path="address" id="address" readonly="true"/>
        </div>
        <div class="row grid">
          <div class="lbl">상세 주소</div>
          <form:input path="addressDetail" id="addressDetail" placeholder="상세주소(동/호)"/>
        </div>
      </div>

      <!-- 비밀번호 변경 (선택) -->
      <div class="section">
        <h3 style="margin:0 0 8px;">비밀번호 변경 (선택)</h3>
        <div class="row grid">
          <div class="lbl">새 비밀번호</div>
          <input type="password" id="newPassword" name="newPassword" placeholder="8~64자" autocomplete="new-password"/>
        </div>
        <div class="row grid">
          <div class="lbl">새 비밀번호 확인</div>
          <div>
            <input type="password" id="confirmPassword" name="confirmPassword" placeholder="다시 입력" autocomplete="new-password"/>
            <div id="pwMsg" class="muted"></div>
          </div>
        </div>
      </div>

      <div class="actions">
        <button type="submit" class="btn">저장</button>
        <a class="btn sub" href="<c:url value='/kiaboard/list'/>" style="text-decoration:none;">취소</a>
      </div>
    </form:form>
  </div>
</div>

<script>
  // ===== CSRF =====
  const CSRF_HEADER = '${_csrf.headerName}';
  const CSRF_TOKEN  = '${_csrf.token}';

  // 휴대폰 자동 하이픈
  function autoHyphen(target) {
    let s = (target.value || '').replace(/[^0-9]/g, '');
    if (s.length < 4)       target.value = s;
    else if (s.length < 7)  target.value = s.substr(0,3)+'-'+s.substr(3);
    else if (s.length < 11) target.value = s.substr(0,3)+'-'+s.substr(3,3)+'-'+s.substr(6);
    else                    target.value = s.substr(0,3)+'-'+s.substr(3,4)+'-'+s.substr(7,4);
  }

  // 이메일 형식 체크
  const $email = document.getElementById('email');
  const $emailMsg = document.getElementById('emailMsg');
  function checkEmail() {
    const v = ($email.value || '').trim();
    if (!v) { $emailMsg.textContent = ''; $emailMsg.className='muted'; return; }
    const ok = /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v);
    if (!ok) { $emailMsg.textContent='이메일 형식이 올바르지 않습니다.'; $emailMsg.className='err'; }
    else     { $emailMsg.textContent='형식이 올바릅니다.'; $emailMsg.className='ok'; }
  }
  if ($email) $email.addEventListener('input', () => {
    checkEmail();
    document.getElementById('emailVerified').value = 'false';
    document.getElementById('verifyMsg').textContent = '';
    stopCountdown('');
  });

  // 비밀번호 확인 메시지
  const $np  = document.getElementById('newPassword');
  const $cp  = document.getElementById('confirmPassword');
  const $msg = document.getElementById('pwMsg');
  function checkPw() {
    const p1 = $np.value || '';
    const p2 = $cp.value || '';
    if (!p1 && !p2) { $msg.textContent=''; $msg.className='muted'; return; }
    if (p1.length < 8 || p1.length > 64) { $msg.textContent='비밀번호는 8~64자여야 합니다.'; $msg.className='err'; return; }
    if (p1 !== p2) { $msg.textContent='비밀번호가 일치하지 않습니다.'; $msg.className='err'; return; }
    $msg.textContent='비밀번호가 일치합니다.'; $msg.className='ok';
  }
  if ($np) $np.addEventListener('input', checkPw);
  if ($cp) $cp.addEventListener('input', checkPw);

  // 도로명 주소 팝업
  function openJusoPopup() {
    var confmKey  = 'devU01TX0FVVEgyMDI1MDkyMzE4MzcyMjExNjI1ODE='; // 실제 키로 교체
    var returnUrl = '<c:url value="/auth/jusoPopup"/>';
    var url = 'https://business.juso.go.kr/addrlink/addrLinkUrl.do'
      + '?confmKey=' + encodeURIComponent(confmKey)
      + '&returnUrl=' + encodeURIComponent(location.origin + returnUrl)
      + '&resultType=json';
    window.open(url, 'jusoPopup', 'width=570,height=650,scrollbars=yes,resizable=yes');
  }
  window.openJusoPopup = openJusoPopup;

  // ===== 이메일 인증 공통 POST =====
  function formPost(url, paramsObj) {
    return fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
        [CSRF_HEADER]: CSRF_TOKEN
      },
      body: new URLSearchParams(paramsObj)
    });
  }

  // ===== 카운트다운 (JS만 사용; 화면은 빈 span에 JS로 채움) =====
  const $btnSend   = document.getElementById('btnSendCode');
  const $btnVerify = document.getElementById('btnVerify');
  const $code      = document.getElementById('code');
  const $verifyMsg = document.getElementById('verifyMsg');
  const $verified  = document.getElementById('emailVerified');
  const $countdown = document.getElementById('countdown');

  let timerId = null;
  let remainSec = 0;

  // ★ 템플릿 리터럴 제거 (EL 충돌 방지)
  function formatMMSS(sec) {
    const m = Math.floor(sec / 60).toString().padStart(2,'0');
    const s = (sec % 60).toString().padStart(2,'0');
    return m + ':' + s;
  }
  function stopCountdown(showMsg) {
    if (timerId) clearInterval(timerId);
    timerId = null;
    remainSec = 0;
    $btnSend.disabled = false;
    $countdown.textContent = showMsg ? showMsg : '';
  }
  function startCountdown(sec = 180) {
    if (timerId) clearInterval(timerId);
    remainSec = sec;
    $btnSend.disabled = true;
    $countdown.className = 'muted';
    $countdown.textContent = '남은시간 ' + formatMMSS(remainSec);
    timerId = setInterval(() => {
      remainSec--;
      if (remainSec <= 0) {
        stopCountdown('인증 제한시간이 만료되었습니다.');
        $verified.value = 'false';
        return;
      }
      $countdown.textContent = '남은시간 ' + formatMMSS(remainSec);
    }, 1000);
  }

  // --- 인증코드 전송 ---
  $btnSend.addEventListener('click', async () => {
    const email = ($email.value || '').trim();
    if (!email) { alert('이메일을 입력하세요.'); $email.focus(); return; }
    try {
      const res = await formPost('<c:url value="/api/auth/email/send"/>', { email });
      if (res.ok) {
        $verifyMsg.textContent = '인증코드를 전송했습니다.';
        $verifyMsg.className = 'ok';
        $verified.value = 'false';
        startCountdown(180);
      } else {
        const t = await res.text();
        $verifyMsg.textContent = '인증코드 전송 실패: ' + (t || res.status);
        $verifyMsg.className = 'err';
        stopCountdown('');
      }
    } catch (e) {
      $verifyMsg.textContent = '인증요청 중 오류가 발생했습니다.';
      $verifyMsg.className = 'err';
      stopCountdown('');
    }
  });

  // --- 인증코드 확인 ---
  $btnVerify.addEventListener('click', async () => {
    const email = ($email.value || '').trim();
    const code  = ($code.value  || '').trim();
    if (!email) { alert('이메일을 입력하세요.'); $email.focus(); return; }
    if (!code)  { alert('인증코드를 입력하세요.'); $code.focus(); return; }
    try {
      const res = await formPost('<c:url value="/api/auth/email/verify"/>', { email, code });
      if (res.ok) {
        $verified.value = 'true';
        $verifyMsg.textContent = '인증 완료';
        $verifyMsg.className = 'ok';
        stopCountdown('인증 완료');
      } else {
        $verified.value = 'false';
        const t = await res.text();
        $verifyMsg.textContent = '인증 실패: ' + (t || '코드를 확인하세요.');
        $verifyMsg.className = 'err';
        if (!timerId) $countdown.textContent = '';
      }
    } catch (e) {
      $verified.value = 'false';
      $verifyMsg.textContent = '인증 요청 중 오류';
      $verifyMsg.className = 'err';
      if (!timerId) $countdown.textContent = '';
    }
  });

  // 제출 전 유효성 (비번/이메일)
  document.getElementById('editForm').addEventListener('submit', function(e){
    const p1 = ($np && $np.value) || '';
    const p2 = ($cp && $cp.value) || '';
    if ((p1 && !p2) || (!p1 && p2)) {
      e.preventDefault(); alert('새 비밀번호를 둘 다 입력하세요.'); return;
    }
    if (p1 && p2) {
      if (p1.length < 8 || p1.length > 64) { e.preventDefault(); alert('비밀번호는 8~64자여야 합니다.'); return; }
      if (p1 !== p2) { e.preventDefault(); alert('비밀번호가 일치하지 않습니다.'); return; }
    }
    const v = ($email && $email.value || '').trim();
    if (v && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v)) {
      e.preventDefault(); alert('이메일 형식이 올바르지 않습니다.'); if ($email) $email.focus(); return;
    }
    const originalEmail = '${form.email}'.toLowerCase();
    if (v && originalEmail && v.toLowerCase() !== originalEmail && $verified.value !== 'true') {
      const go = confirm('이메일이 변경되었습니다. 인증을 완료하지 않으면 저장이 실패할 수 있습니다. 계속하시겠습니까?');
      if (!go) { e.preventDefault(); return; }
    }
  });
</script>
</body>
</html>