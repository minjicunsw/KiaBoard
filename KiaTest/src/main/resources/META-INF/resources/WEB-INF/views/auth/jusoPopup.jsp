<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8">
  <title>주소선택</title>
</head>
<body>
<script>
  // 서버에서 넘어온 파라미터들을 EL로 안전하게 주입 (XML escape)
  var p = {
    roadAddr      : "${fn:escapeXml(param.roadAddr)}",
    roadAddrPart1 : "${fn:escapeXml(param.roadAddrPart1)}",
    roadAddrPart2 : "${fn:escapeXml(param.roadAddrPart2)}",
    roadFullAddr  : "${fn:escapeXml(param.roadFullAddr)}",
    jibunAddr     : "${fn:escapeXml(param.jibunAddr)}",
    zipNo         : "${fn:escapeXml(param.zipNo)}",
    addrDetail    : "${fn:escapeXml(param.addrDetail)}"
  };

  function pickRoadAddress(p){
    function t(v){ return (v||"").trim(); }
    if (t(p.roadAddr)) return t(p.roadAddr);
    if (t(p.roadAddrPart1) || t(p.roadAddrPart2)) {
      return (t(p.roadAddrPart1) + " " + t(p.roadAddrPart2)).trim();
    }
    if (t(p.roadFullAddr)) return t(p.roadFullAddr);
    // 최후: 지번이라도 채워서 공란 방지
    if (t(p.jibunAddr)) return t(p.jibunAddr);
    return "";
  }

  (function(){
    var data = {
      roadAddr  : pickRoadAddress(p),
      jibunAddr : p.jibunAddr || "",
      zipNo     : p.zipNo || "",
      detail    : p.addrDetail || ""
    };

    try {
      if (window.opener && typeof window.opener.jusoCallBack === 'function') {
        window.opener.jusoCallBack(data);
        window.close();
        return;
      }
      if (window.parent && typeof window.parent.jusoCallBack === 'function') {
        window.parent.jusoCallBack(data);
        window.close();
        return;
      }
      alert('원 창을 찾지 못해 주소를 전달하지 못했습니다.');
    } catch (e) {
      console.error(e);
      alert('주소 전달 중 오류가 발생했습니다.');
    }
  })();
</script>
</body>
</html>