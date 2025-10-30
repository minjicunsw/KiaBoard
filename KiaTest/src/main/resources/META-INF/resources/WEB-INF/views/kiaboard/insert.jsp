<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>
<%
    response.setCharacterEncoding("UTF-8");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8" />
  <title>글 등록</title>
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <c:set var="ctx" value="${pageContext.request.contextPath}" />
  <sec:csrfMetaTags/>
  <style>
    body { font-family: system-ui,-apple-system,'Segoe UI',Roboto,'Noto Sans KR',sans-serif; margin:24px; background:#fafafa;}
    .container { max-width:800px; margin:0 auto; }
    .field { margin-bottom:12px; }
    .field input, .field textarea { width:100%; padding:10px; border:1px solid #ddd; border-radius:8px; }
    .btn { padding:8px 12px; border:1px solid #ddd; border-radius:8px; background:#fff; cursor:pointer; }
    .btn.primary { background:#111; color:#fff; border-color:#111; }
  </style>
</head>
<body>
  <div class="container">
    <h1>글쓰기</h1>
    <form id="insertForm">
      <div class="field">
        <input id="title" type="text" name="title" placeholder="제목" required />
      </div>
      <div class="field">
        <textarea id="content" name="content" rows="12" placeholder="내용" required></textarea>
      </div>
      <div style="display:flex; gap:8px;">
        <button type="submit" class="btn primary">등록</button>
        <a href="<c:url value='/kiaboard/list'/>" class="btn">목록</a>
      </div>
    </form>
  </div>

  <script>
    (function(){
      const ctx='${ctx}';
      function csrfHeaders(h){
        const token=document.querySelector('meta[name="_csrf"]')?.getAttribute('content');
        const header=document.querySelector('meta[name="_csrf_header"]')?.getAttribute('content');
        if(token && header){ h[header]=token; }
        return h;
      }

      document.getElementById('insertForm').addEventListener('submit', async function(e){
        e.preventDefault();
        const payload = {
          title: (document.getElementById('title').value||'').trim(),
          content: (document.getElementById('content').value||'').trim()
        };
        if(!payload.title || !payload.content){ alert('제목/내용을 입력하세요.'); return; }

        const res = await fetch(ctx + '/api/kiaboard', {
          method:'POST',
          headers: csrfHeaders({
            'Accept':'application/json',
            'Content-Type':'application/json;charset=UTF-8'
          }),
          body: JSON.stringify(payload)
        });
        if(!res.ok){
          const txt = await res.text();
          alert('등록 실패\n' + txt.slice(0,300));
          return;
        }
        const id = await res.json(); // 서버에서 PK 반환한다고 가정
        location.href = ctx + '/kiaboard/' + id;
      });
    })();
  </script>
</body>
</html>