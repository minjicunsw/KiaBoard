<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>
<%
    response.setCharacterEncoding("UTF-8");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8"/>
  <title>본인 확인</title>
  <c:set var="ctx" value="${pageContext.request.contextPath}" />
  <style>
    body { font-family: system-ui, -apple-system, 'Segoe UI', Roboto, 'Noto Sans KR', sans-serif; margin: 40px; background:#fafafa; }
    .container { max-width: 420px; margin: 0 auto; }
    .topbar { display:flex; justify-content:space-between; align-items:center; margin-bottom:16px; }
    .btnlink { padding:6px 10px; border:1px solid #ddd; border-radius:8px; text-decoration:none; color:#111; background:#fff; }
    .btnlink.primary { background:#111; border-color:#111; color:#fff; }
    .box { padding: 24px; border: 1px solid #e5e5e5; border-radius: 12px; background:#fff; }
    .row { margin: 12px 0; }
    .lbl { display:block; margin: 6px 0; color:#333; }
    input { width:100%; padding:10px; border:1px solid #ddd; border-radius:8px; }
    .btn { width:100%; padding: 12px; border:1px solid #111; background:#111; color:#fff; border-radius:8px; cursor:pointer; }
    .err { color:#d00; font-size: 13px; margin-top: 6px; }
    .hint { color:#666; font-size:12px; margin-bottom:8px; }
    .links { margin-top: 12px; text-align:center; }
    .links a { color:#2563eb; text-decoration:none; }
  </style>
</head>
<body>
<div class="container">

  <!-- 상단 바 -->
  <div class="topbar">
    <a href="${ctx}/kiaboard/list" class="btnlink">← 게시판</a>
    <div>
      <sec:authorize access="isAuthenticated()">
        &nbsp;
        <form action="${ctx}/auth/logout" method="post" style="display:inline;">
          <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
          <button type="submit" class="btnlink">로그아웃</button>
        </form>
      </sec:authorize>
      <sec:authorize access="isAnonymous()">
        <a href="${ctx}/auth/login" class="btnlink primary">로그인</a>
      </sec:authorize>
    </div>
  </div>

  <!-- 본문 -->
  <div class="box">
    <h2 style="margin-top:0;">본인 확인</h2>
    <p class="hint">내 정보를 수정하기 위해 현재 비밀번호를 입력해주세요.</p>

    <c:if test="${not empty error}">
      <div class="err">${error}</div>
    </c:if>

    <form method="post" action="${ctx}/mypage/pwdCheck">
      <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>

      <div class="row">
        <label class="lbl" for="currentPassword">현재 비밀번호</label>
        <input type="password" id="currentPassword" name="currentPassword"
               placeholder="현재 비밀번호" required autofocus autocomplete="current-password"/>
        <div style="margin-top:6px;">
          <label style="font-size:12px;color:#666;">
            <input type="checkbox" id="showPw"> 비밀번호 표시
          </label>
        </div>
      </div>

      <div class="row">
        <button class="btn" type="submit">확인</button>
      </div>
    </form>

    <div class="links">
      <a href="${ctx}/kiaboard/list">← 게시판으로 돌아가기</a>
    </div>
  </div>
</div>

<script>
  // 비밀번호 보기 토글
  const $pw = document.getElementById('currentPassword');
  const $show = document.getElementById('showPw');
  $show?.addEventListener('change', () => {
    $pw.type = $show.checked ? 'text' : 'password';
  });

  // 엔터로 제출
  $pw.addEventListener('keydown', e => {
    if (e.key === 'Enter') e.target.form?.submit();
  });
</script>
</body>
</html>