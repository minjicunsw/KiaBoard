<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core"%>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<title>로그인</title>
<style>
 body{font-family:sans-serif;margin:40px}
 .box{max-width:420px;margin:0 auto;padding:24px;border:1px solid #e5e5e5;border-radius:12px}
 .row{margin:8px 0}
 input{width:100%;padding:10px;border:1px solid #ddd;border-radius:8px}
 .btn{width:100%;padding:12px;border:1px solid #111;background:#111;color:#fff;border-radius:8px;cursor:pointer}
 .msg{color:#d00;margin-top:8px}
</style>
</head>
<body>
<div class="box">
  <h2 style="margin-top:0;">로그인</h2>

  <c:if test="${param.error != null}">
    <div class="msg">아이디 또는 비밀번호를 확인하세요.</div>
  </c:if>

  <c:if test="${param.signup == 'ok'}">
    <div class="msg" style="color:#090">회원가입이 완료되었습니다. 로그인 해주세요.</div>
  </c:if>

  <!-- action 경로 수정 -->
  <form method="post" action="<c:url value='/auth/login'/>">
    <div class="row">
      <input type="text" name="username" placeholder="아이디" required/>
    </div>
    <div class="row">
      <input type="password" name="password" placeholder="비밀번호" required/>
    </div>
    <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
    <div class="row">
      <button type="submit" class="btn">로그인</button>
    </div>
  </form>

  <div class="row" style="text-align:center;margin-top:12px">
    <a href="<c:url value='/auth/signup'/>">회원가입</a> |
    <a href="<c:url value='/kiaboard/list'/>">목록으로</a>
  </div>
</div>
</body>
</html>