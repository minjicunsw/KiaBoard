<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8" />
  <title>회원가입</title>
  <style>
    body { font-family: sans-serif; margin: 40px }
    .box { max-width: 520px; margin: 0 auto; padding: 24px; border: 1px solid #e5e5e5; border-radius: 12px }
    .row { margin: 8px 0 }
    .lbl { display: block; font-size: 14px; margin: 8px 0 6px; color: #333 }
    .req::before { content: "*"; color: #d00; margin-right: 4px }
    input, select { width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 8px }
    select.w120, .w120 { width: 120px }
    .btn { padding: 10px 12px; border: 1px solid #111; background: #111; color: #fff; border-radius: 8px; cursor: pointer }
    .btn.sub { background: #fafafa; color: #111; border-color: #ddd }
    .err { color: #d00; font-size: 12px; margin-top: 4px }
    .hint { color: #666; font-size: 12px }
    .ok { color: #090; font-size: 12px; margin-top: 4px }
    .inline { display: flex; gap: 8px; align-items: center }
    #countdown { color: #d00; font-size: 12px; margin-left: 6px; min-width: 42px; display: inline-block; text-align: right }
  </style>
</head>
<body>
  <div class="box">
    <h2 style="margin-top:0;">회원가입gd</h2>

    <form:form method="post" modelAttribute="form" action="${pageContext.request.contextPath}/auth/signup">

      <!-- 아이디 -->
      <label for="loginId" class="lbl req">아이디</label>
      <div class="row">
        <div class="inline">
          <form:input path="loginId" id="loginId" maxlength="16" placeholder="아이디(4~16자)"/>
          <button class="btn sub" type="button" id="btnUid">중복확인</button>
        </div>
        <form:errors path="loginId" cssClass="err be-err" element="div"/>
        <div id="uidMsg" class="hint"></div>
      </div>

      <!-- 비밀번호 -->
      <label for="password" class="lbl req">비밀번호</label>
      <div class="row">
        <form:password path="password" id="password" placeholder="비밀번호(8~64자)"/>
        <form:errors path="password" cssClass="err be-err" element="div" id="passServerErr"/>
        <div class="hint">영문/숫자/특수문자 조합 권장</div>
      </div>

      <!-- 비밀번호 확인 -->
      <label for="password2" class="lbl req">비밀번호 확인</label>
      <div class="row">
        <input type="password" id="password2" placeholder="비밀번호를 다시 입력"/>
        <div id="passMsg" class="hint"></div>
      </div>

      <!-- 이름 -->
      <label for="name" class="lbl req">이름</label>
      <div class="row">
        <form:input path="name" id="name" placeholder="이름"/>
        <form:errors path="name" cssClass="err be-err" element="div"/>
      </div>

      <!-- 닉네임 -->
      <label for="nickname" class="lbl req">닉네임</label>
      <div class="row">
        <div class="inline">
          <form:input path="nickname" id="nickname" maxlength="16" placeholder="닉네임(한글8/영문16 이내)"/>
          <button class="btn sub" type="button" id="btnNick">중복확인</button>
        </div>
        <form:errors path="nickname" cssClass="err be-err" element="div"/>
        <div id="nickMsg" class="hint"></div>
      </div>

      <!-- 이메일 -->
      <label for="email" class="lbl req">이메일</label>
      <div class="row">
        <div class="inline">
          <form:input path="email" id="email" placeholder="이메일(인증필수)"/>
		  <button class="btn sub" type="button" id="btnEmailDup">중복확인</button> <!-- [추가] -->
          <button class="btn sub" type="button" id="btnSend">코드발송</button>
          <input id="emailCode" type="text" placeholder="코드" style="width:120px"/>
          <button class="btn sub" type="button" id="btnVerify">확인</button>
          <span id="countdown"></span>
        </div>
        <form:errors path="email" cssClass="err be-err" element="div"/>
        <div id="emailMsg" class="hint"></div>
      </div>

      <!-- 휴대폰 -->
      <label for="phone" class="lbl">휴대폰</label>
      <div class="row">
        <form:input path="phone" id="phone" maxlength="13"  oninput="autoHyphen(this)" placeholder="휴대폰 010-0000-0000"/>
        <form:errors path="phone" cssClass="err be-err" element="div"/>
      </div>

      <!-- 생년월일 (선택, 한 가지 방식만 입력) -->
      <label class="lbl">생년월일 (선택, 한 가지 방식만 입력)</label>
      <div class="row">
        <input type="text" id="birthText" placeholder="예) 19991231 또는 1999-12-31" maxlength="10"/>
      </div>
      <div class="row">
        <input type="date" id="birthDatePicker"/>
      </div>
      <div class="row inline">
        <select id="birthYearSel" class="w120">
          <option value="">년</option>
        </select>
        <select id="birthMonthSel" class="w120">
          <option value="">월</option>
        </select>
        <select id="birthDaySel" class="w120">
          <option value="">일</option>
        </select>
      </div>

      <form:hidden path="birthDate" id="birthDateHidden"/>
      <form:hidden path="birthYear" id="birthYearHidden"/>
      <form:hidden path="birthMonth" id="birthMonthHidden"/>
      <form:hidden path="birthDay" id="birthDayHidden"/>

      <!-- 주소 -->
      <div class="row" style="margin-top:8px;">
        <strong>주소</strong>
      </div>
      <label for="zipNo" class="lbl">우편번호</label>
      <div class="row inline">
        <input type="text" id="zipNo" class="w120" placeholder="우편번호" value="${zipNoEcho}" readonly />
        <button type="button" class="btn sub" onclick="openJusoPopup()">주소검색</button>
      </div>

      <label for="roadAddr" class="lbl">도로명 주소</label>
      <div class="row">
        <input type="text" id="roadAddr" placeholder="도로명 주소" value="${roadAddrEcho}" readonly />
      </div>

      <label for="addrDetail" class="lbl">상세주소</label>
      <div class="row">
        <input type="text" id="addrDetail" placeholder="상세주소(동/호)"  value="${addrDetailEcho}" />
      </div>

      <form:hidden path="zipcode" id="zipcodeHidden" />
      <form:hidden path="address" id="addressHidden" />
      <form:hidden path="addressDetail" id="addressDetailHidden"/>

      <!-- CSRF -->
      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

      <div class="row" style="margin-top:12px;">
        <button type="submit" class="btn" id="btnSubmit">가입하기</button>
        <a class="btn sub" href="<c:url value='/auth/login'/>" style="margin-left:8px; text-decoration:none;">로그인</a>
      </div>

      <c:if test="${not empty errors}">
        <div class="err">${errors}</div>
      </c:if>

    </form:form>
  </div>

  <script>
    try {
      // ===== CSRF 유틸 =====
      function getCsrf() {
        var name   = '${_csrf.parameterName}';
        var header = '${_csrf.headerName}' || 'X-CSRF-TOKEN';
        var inp    = document.querySelector('input[name="' + name + '"]');
        var token  = inp ? inp.value : '';
        return { header, token };
      }

      // ===== 상태 플래그 =====
      var userReqId = 0, nickReqId = 0;
      var userOk = false, nickOk = false;
      var userCheckedValue = null, nickCheckedValue = null;

      var emailSent = false;     // 코드 발송됨
      var emailVerified = false; // 인증 완료됨

      var passOk = false;        // 비번 일치 힌트

      // 엘리먼트
      var $user = document.getElementById('loginId');
      var $nick = document.getElementById('nickname');
      var $pwd1 = document.getElementById('password');
      var $pwd2 = document.getElementById('password2');
      var $email = document.getElementById('email');

      var $uidMsg  = document.getElementById('uidMsg');
      var $nickMsg = document.getElementById('nickMsg');
      var $passMsg = document.getElementById('passMsg');

      // ===== 서버 오류 숨김 헬퍼 =====
      function hideServerErrorOf(el) {
        if (!el) return;
        var row = el.closest('.row') || el.parentElement;
        if (!row) return;
        row.querySelectorAll('.be-err').forEach(function(e) {
          e.style.display = 'none';
        });
      }

      // ===== 아이디/닉네임 입력 시 중복확인 상태 초기화 =====
      function resetUserState() {
        userOk = false; userCheckedValue = null;
        $uidMsg.textContent = '';
        $uidMsg.className = 'hint';
      }
      function resetNickState() {
        nickOk = false; nickCheckedValue = null;
        $nickMsg.textContent = '';
        $nickMsg.className = 'hint';
      }
      $user.addEventListener('input', function(){ resetUserState(); hideServerErrorOf($user); });
      $nick.addEventListener('input', function(){ resetNickState(); hideServerErrorOf($nick); });

      // ===== 이메일 입력 바뀜 처리 (발송 또는 인증 이후에만 경고 띄움) =====
      if ($email) {
        $email.addEventListener('input', function(){
          hideServerErrorOf($email);
          // 값이 바뀌면 인증 무효화
          emailVerified = false;

          var m = document.getElementById('emailMsg');

          // 아직 발송한 적도 없으면 굳이 에러 문구 노출 X
          if (!emailSent) {
            m.textContent = '';
            m.className = 'hint';
            return;
          }

          // 발송했거나 인증완료 후 수정 시 경고
          if (($email.value || '').trim()) {
            m.textContent = '이메일이 변경되었습니다. 다시 인증하세요.';
            m.className = 'err';
          } else {
            m.textContent = '';
            m.className = 'hint';
          }
        });
      }

	  // 주요 입력 입력/변경 시 서버에러 숨김 (생년월일/주소는 제외!)
	  [
	    'loginId','password','password2','name','nickname','email','phone'
	  ].forEach(function(id) {
	    var el = document.getElementById(id);
	    if (!el) return;
	    el.addEventListener('input', function(){ hideServerErrorOf(el); });
	    el.addEventListener('change', function(){ hideServerErrorOf(el); });
	  });

      // ===== 비밀번호 실시간 일치 힌트 =====
      function validatePasswords() {
        var p1 = ($pwd1.value || '');
        var p2 = ($pwd2.value || '');
        var lenOk = p1.length >= 8 && p1.length <= 64;

        hideServerErrorOf($pwd1);

        if (!p1 && !p2) {
          passOk = false;
          $passMsg.textContent = '';
          $passMsg.className = 'hint';
          return;
        }
        if (p1 && p2 && p1 !== p2) {
          passOk = false;
          $passMsg.textContent = '비밀번호가 일치하지 않습니다.';
          $passMsg.className = 'err';
          return;
        }
        if (!lenOk) {
          passOk = false;
          $passMsg.textContent = '비밀번호는 8~64자여야 합니다.';
          $passMsg.className = 'err';
          return;
        }
        if (p1 && p2 && p1 === p2) {
          passOk = true;
          $passMsg.textContent = '비밀번호가 일치합니다.';
          $passMsg.className = 'ok';
        } else {
          passOk = false;
          $passMsg.textContent = '';
          $passMsg.className = 'hint';
        }
      }
      $pwd1.addEventListener('input', validatePasswords);
      $pwd2.addEventListener('input', validatePasswords);
      window.addEventListener('DOMContentLoaded', validatePasswords);

      // ===== 아이디/닉네임 중복체크 =====
      document.getElementById('btnUid').onclick = async function() {
        var v = ($user.value || '').trim();
        hideServerErrorOf($user);
        if (!v) {
          $uidMsg.textContent = '아이디를 입력하세요.';
          $uidMsg.className = 'err';
          return;
        }
        var rid = ++userReqId;
        try {
          var res = await fetch('<c:url value="/api/auth/dup/loginId"/>' + '?value=' + encodeURIComponent(v), {
            method: 'GET',
            credentials: 'same-origin',
            headers: { 'Cache-Control': 'no-cache', 'Pragma': 'no-cache' }
          });
          if (!res.ok) throw new Error('dup check failed');
          var data = await res.json();
          if (rid !== userReqId) return;

          if (data.exists === true) {
            userOk = false; userCheckedValue = v;
            $uidMsg.textContent = '이미 사용 중인 아이디입니다.';
            $uidMsg.className = 'err';
          } else {
            userOk = true; userCheckedValue = v;
            $uidMsg.textContent = '사용 가능한 아이디입니다.';
            $uidMsg.className = 'ok';
          }
        } catch(e) {
          if (rid !== userReqId) return;
          userOk = false;
          $uidMsg.textContent = '중복 확인 실패';
          $uidMsg.className = 'err';
        }
      };

      document.getElementById('btnNick').onclick = async function() {
        var v = ($nick.value || '').trim();
        hideServerErrorOf($nick);
        if (!v) {
          $nickMsg.textContent = '닉네임을 입력하세요.';
          $nickMsg.className = 'err';
          return;
        }
        var rid = ++nickReqId;
        try {
          var res = await fetch('<c:url value="/api/auth/dup/nickname"/>' + '?value=' + encodeURIComponent(v), {
            method: 'GET',
            credentials: 'same-origin',
            headers: { 'Cache-Control': 'no-cache', 'Pragma': 'no-cache' }
          });
          if (!res.ok) throw new Error('dup check failed');
          var data = await res.json();
          if (rid !== nickReqId) return;

          if (data.exists === true) {
            nickOk = false; nickCheckedValue = v;
            $nickMsg.textContent = '이미 사용 중인 닉네임입니다.';
            $nickMsg.className = 'err';
          } else {
            nickOk = true; nickCheckedValue = v;
            $nickMsg.textContent = '사용 가능한 닉네임입니다.';
            $nickMsg.className = 'ok';
          }
        } catch(e) {
          if (rid !== nickReqId) return;
          nickOk = false;
          $nickMsg.textContent = '중복 확인 실패';
          $nickMsg.className = 'err';
        }
      };
	  
	  
	  
	  / 이메일이 이미 가입된 것으로 표시되어 있으면 막기 (프론트 보조)
	  var dupMsg = document.getElementById('emailDupMsg');
	  if (dupMsg && dupMsg.className === 'err') {
	    e.preventDefault();
	    document.getElementById('email').focus();
	    return;
	  }
	  // 이메일 입력이 바뀌면 중복 메시지/인증 상태 초기화
	  (function wireEmailChangeClear(){
	    var $email = document.getElementById('email');
	    if (!$email) return;
	    $email.addEventListener('input', function(){
	      var dup = document.getElementById('emailDupMsg');
	      if (dup) { dup.textContent = ''; dup.className = 'hint'; }
	      // 기존에 있던 인증 상태 초기화/문구 표시는 그대로 유지
	    });
	  })();

	  // [추가] 이메일 중복확인
	  (function wireEmailDupCheck(){
	    var btn = document.getElementById('btnEmailDup');
	    var $email = document.getElementById('email');
	    if (!btn || !$email) return;

	    btn.addEventListener('click', async function(){
	      var v = ($email.value || '').trim();
	      var m = document.getElementById('emailDupMsg');
	      // 서버측 에러 메시지 숨김
	      (function hideServerErrorOf(el){
	        if (!el) return;
	        var row = el.closest('.row') || el.parentElement;
	        if (!row) return;
	        row.querySelectorAll('.be-err').forEach(function(e){ e.style.display='none'; });
	      })($email);

	      if (!v) {
	        m.textContent = '이메일을 입력하세요.';
	        m.className = 'err';
	        $email.focus();
	        return;
	      }

	      try {
	        var res = await fetch('<c:url value="/api/auth/dup/email"/>' + '?value=' + encodeURIComponent(v), {
	          method: 'GET',
	          credentials: 'same-origin',
	          headers: { 'Cache-Control': 'no-cache', 'Pragma': 'no-cache' }
	        });
	        if (!res.ok) throw new Error('dup check failed');
	        var data = await res.json();
	        if (data && data.exists === true) {
	          m.textContent = '이미 가입된 이메일입니다.';
	          m.className = 'err';
	        } else {
	          m.textContent = '사용 가능한 이메일입니다.';
	          m.className = 'ok';
	        }
	      } catch (e) {
	        m.textContent = '중복 확인 실패';
	        m.className = 'err';
	      }
	    });
	  })();

      // ===== 휴대폰 하이픈 =====
      function autoHyphen(target) {
        let str = target.value.replace(/[^0-9]/g, '');
        let tmp = '';
        if (str.length < 4) tmp = str;
        else if (str.length < 7) tmp = str.substr(0, 3) + '-' + str.substr(3);
        else if (str.length < 11) tmp = str.substr(0, 3) + '-' + str.substr(3, 3) + '-' + str.substr(6);
        else tmp = str.substr(0, 3) + '-' + str.substr(3, 4) + '-' + str.substr(7, 4);
        target.value = tmp;
      }
      window.autoHyphen = autoHyphen;

      // ===== 이메일 카운트다운 =====
      var countdownTimer = null;
      function mmss(n) {
        var m = Math.floor(n / 60);
        var s = ('0' + (n % 60)).slice(-2);
        return m + ':' + s;
      }
      function startTimer(sec) {
        sec = Number(sec) || 0;
        var span = document.getElementById('countdown');
        clearInterval(countdownTimer);
        if (sec <= 0) { span.textContent = ''; return; }
        var remain = sec;
        span.textContent = mmss(remain);
        countdownTimer = setInterval(function() {
          remain--;
          if (remain <= 0) {
            clearInterval(countdownTimer);
            span.textContent = '만료';
          } else {
            span.textContent = mmss(remain);
          }
        }, 1000);
      }

      // 코드발송
      document.getElementById('btnSend').onclick = async function() {
        var email = ($email.value || '').trim();
        hideServerErrorOf($email);
        var m = document.getElementById('emailMsg');
        if (!email) {
          m.textContent = '이메일을 입력하세요.';
          m.className = 'err';
          return;
        }
        var csrf = getCsrf();
        var r = await fetch('<c:url value="/api/auth/email/send"/>', {
          method: 'POST',
          headers: { 'Content-Type': 'application/x-www-form-urlencoded', [csrf.header]: csrf.token },
          body: new URLSearchParams({ email: email, _csrf: csrf.token })
        });
        if (r.ok) {
          m.textContent = '인증코드를 전송했습니다. (3분 이내)';
          m.className = 'hint';
          emailSent = true;
          emailVerified = false;
          startTimer(180);
        } else {
          emailSent = false;
          m.textContent = (await r.text()) || '전송 실패';
          m.className = 'err';
        }
      };

      // 코드 확인(인증)
      document.getElementById('btnVerify').onclick = async function() {
        var email = ($email.value || '').trim();
        var code  = (document.getElementById('emailCode').value || '').trim();
        var m = document.getElementById('emailMsg');
        if (!email || !code) {
          m.textContent = '이메일/코드를 입력하세요.';
          m.className = 'err';
          return;
        }
        var csrf = getCsrf();
        var r = await fetch('<c:url value="/api/auth/email/verify"/>', {
          method: 'POST',
          headers: { 'Content-Type': 'application/x-www-form-urlencoded', [csrf.header]: csrf.token },
          body: new URLSearchParams({ email: email, code: code, _csrf: csrf.token })
        });
        if (r.ok) {
          m.textContent = '이메일 인증 완료';
          m.className = 'ok';
          emailVerified = true;
          emailSent = false; // 인증이 끝났으니 '발송중' 상태 해제
          clearInterval(countdownTimer);
          document.getElementById('countdown').textContent = '';
        } else {
          emailVerified = false;
          m.textContent = (await r.text()) || '코드가 올바르지 않거나 만료';
          m.className = 'err';
        }
      };

      // ===== 주소 검색 팝업 =====
      function openJusoPopup() {
        var confmKey  = 'devU01TX0FVVEgyMDI1MDkyMzE4MzcyMjExNjI1ODE='; // TODO: 운영키로 교체
        var returnUrl = '<c:url value="/auth/jusoPopup"/>';
        var url = 'https://business.juso.go.kr/addrlink/addrLinkUrl.do'
                + '?confmKey=' + encodeURIComponent(confmKey)
                + '&returnUrl=' + encodeURIComponent(location.origin + returnUrl)
                + '&resultType=json';
        window.open(url, 'jusoPopup', 'width=570,height=650,scrollbars=yes,resizable=yes');
      }
      window.openJusoPopup = openJusoPopup;

      async function refreshCsrf() {
        try {
          const res = await fetch('<c:url value="/api/csrf"/>', { credentials: 'same-origin' });
          if (!res.ok) return;
          const t = await res.json();
          const inp = document.querySelector('input[name="' + t.parameterName + '"]');
          if (inp) inp.value = t.token;
        } catch(e) {
          console.warn('[csrf refresh fail]', e);
        }
      }

      // 팝업 콜백
      function jusoCallBack(data) {
        var road = '';
        if (data && data.roadAddr && data.roadAddr.trim()) {
          road = data.roadAddr.trim();
        } else if (data && data.roadAddrPart1) {
          var p2 = (data.roadAddrPart2 || '').trim();
          road = (data.roadAddrPart1 + ' ' + p2).trim();
        } else if (data) {
          road = (data.roadFullAddr || data.jibunAddr || '').trim();
        }
        document.getElementById('zipNo').value = (data && data.zipNo) || '';
        document.getElementById('roadAddr').value = road || '';
        if (data && data.detail) document.getElementById('addrDetail').value = data.detail;

        document.getElementById('zipcodeHidden').value = (data && data.zipNo) || '';
        document.getElementById('addressHidden').value = road || '';
        document.getElementById('addressDetailHidden').value = document.getElementById('addrDetail').value || '';

        refreshCsrf();
      }
      window.jusoCallBack = jusoCallBack;

	  // 생년월일 UI(년/월/일) 채우기 + hidden 동기화
	   (function initBirthUi(){
	     var $year   = document.getElementById('birthYearSel');
	     var $month  = document.getElementById('birthMonthSel');
	     var $day    = document.getElementById('birthDaySel');
	     var $txt    = document.getElementById('birthText');
	     var $picker = document.getElementById('birthDatePicker');

	     var $hDate  = document.getElementById('birthDateHidden');  // yyyy-MM-dd
	     var $hYear  = document.getElementById('birthYearHidden');  // yyyy
	     var $hMonth = document.getElementById('birthMonthHidden'); // MM
	     var $hDay   = document.getElementById('birthDayHidden');   // dd

	     if (!$year || !$month || !$day || !$txt || !$picker || !$hDate || !$hYear || !$hMonth || !$hDay) return;

	     // 연도 채우기 (현재 ~ 현재-100년)
	     var now = new Date();
	     var thisYear = now.getFullYear();
	     for (var y = thisYear; y >= thisYear - 100; y--) {
	       var o = document.createElement('option');
	       o.value = y; o.textContent = y;
	       $year.appendChild(o);
	     }

	     // 월 채우기
	     for (var m = 1; m <= 12; m++) {
	       var om = document.createElement('option');
	       om.value = ('0' + m).slice(-2);
	       om.textContent = m;
	       $month.appendChild(om);
	     }

	     function fillDays(max) {
	       $day.innerHTML = '<option value="">일</option>';
	       for (var d = 1; d <= max; d++) {
	         var od = document.createElement('option');
	         od.value = ('0' + d).slice(-2);
	         od.textContent = d;
	         $day.appendChild(od);
	       }
	     }
	     function daysInMonth(y, m) {
	       return new Date(y, m, 0).getDate(); // m: 1~12
	     }
	     function syncHiddenFromYmd() {
	       var y = $year.value, m = $month.value, d = $day.value;
	       if (y && m && d) {
	         $hYear.value = y;
	         $hMonth.value = m;
	         $hDay.value = d;
	         $hDate.value = y + '-' + m + '-' + d;
	       }
	     }
	     function clearHidden() {
	       $hYear.value = '';
	       $hMonth.value = '';
	       $hDay.value = '';
	       $hDate.value = '';
	     }

	     // 기본 일수(31일)
	     fillDays(31);

	     // 셀렉트 변경 시
	     $year.addEventListener('change', function(){
	       var y = parseInt($year.value || '0', 10);
	       var m = parseInt($month.value || '0', 10);
	       if (y && m) fillDays(daysInMonth(y, m));
	       syncHiddenFromYmd();
	     });
	     $month.addEventListener('change', function(){
	       var y = parseInt($year.value || '0', 10);
	       var m = parseInt($month.value || '0', 10);
	       if (y && m) fillDays(daysInMonth(y, m));
	       syncHiddenFromYmd();
	     });
	     $day.addEventListener('change', syncHiddenFromYmd);

	     // 텍스트/데이트피커 입력 시 -> hidden 세팅
	     $txt.addEventListener('input', function(){
	       var v = ($txt.value || '').trim();
	       var m = v.match(/^(\d{4})[-.]?(\d{2})[-.]?(\d{2})$/); // YYYY[-]MM[-]DD 또는 YYYYMMDD
	       if (m) {
	         $hYear.value = m[1];
	         $hMonth.value = m[2];
	         $hDay.value = m[3];
	         $hDate.value = m[1] + '-' + m[2] + '-' + m[3];
	       } else {
	         clearHidden();
	       }
	     });
	     $picker.addEventListener('change', function(){
	       var v = ($picker.value || '').trim(); // YYYY-MM-DD
	       if (v) {
	         var parts = v.split('-'); // [yyyy, mm, dd]
	         if (parts.length === 3) {
	           $hYear.value = parts[0];
	           $hMonth.value = parts[1];
	           $hDay.value = parts[2];
	           $hDate.value = v;
	         }
	       } else {
	         clearHidden();
	       }
	     });

	     // ---- 최초 로딩 때 hidden 값으로 UI 초기 선택 (에러 후에도 값 유지) ----
	     window.addEventListener('DOMContentLoaded', function(){
	       var y0 = $hYear.value, m0 = $hMonth.value, d0 = $hDay.value;
	       var date0 = $hDate.value; // yyyy-MM-dd

	       if (y0) $year.value = y0;
	       if (m0) $month.value = m0;
	       if (y0 && m0) fillDays(daysInMonth(parseInt(y0,10), parseInt(m0,10)));
	       if (d0) $day.value = d0;

	       if (date0) {
	         $picker.value = date0;
	         $txt.value    = date0; // 보기 좋게 동일 표기
	       }
	     });
	   })();

      // ===== 가입 전 필수 체크 (중복확인/이메일 인증 강제) =====
      (function attachPreSubmitValidation(){
		var form = document.querySelector('form');
		form.addEventListener('submit', function(e){
		  var currentId   = ($user.value || '').trim();
		  var currentNick = ($nick.value || '').trim();

		  // 1) 아이디 중복확인
		  if (!(userOk && userCheckedValue === currentId)) {
		    e.preventDefault();
		    $uidMsg.textContent = '아이디 중복확인을 해주세요.';
		    $uidMsg.className = 'err';
		    document.getElementById('btnUid').focus();
		    return;
		  }

		  // 2) 닉네임 중복확인
		  if (!(nickOk && nickCheckedValue === currentNick)) {
		    e.preventDefault();
		    $nickMsg.textContent = '닉네임 중복확인을 해주세요.';
		    $nickMsg.className = 'err';
		    document.getElementById('btnNick').focus();
		    return;
		  }

		  // 3) 이메일 인증
		  if (!emailVerified) {
		    e.preventDefault();
		    var m = document.getElementById('emailMsg');
		    m.textContent = '이메일 인증을 완료하세요.';
		    m.className = 'err';
		    document.getElementById('btnSend').focus();
		    return;
		  }

		  // ✅ 4) 휴대폰, 생년월일, 주소 필수 체크 추가
		  var phone = (document.getElementById('phone').value || '').trim();
		  var birthDate = (document.getElementById('birthDateHidden').value || '').trim();
		  var zip = (document.getElementById('zipcodeHidden').value || '').trim();
		  var addr = (document.getElementById('addressHidden').value || '').trim();

		  if (!phone) {
		    e.preventDefault();
		    alert('휴대폰 번호를 입력하세요.');
		    document.getElementById('phone').focus();
		    return;
		  }

		  if (!birthDate) {
		    e.preventDefault();
		    alert('생년월일을 입력하세요.');
		    document.getElementById('birthText').focus();
		    return;
		  }

		  if (!zip || !addr) {
		    e.preventDefault();
		    alert('주소를 입력하세요.');
		    document.getElementById('zipNo').focus();
		    return;
		  }
        });
      })();

    } catch(e) {
      console.error('[signup page script error]', e);
    }
  </script>
</body>
</html>