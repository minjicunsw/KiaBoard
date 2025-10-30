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
  <title>글 수정</title>
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <c:set var="ctx" value="${pageContext.request.contextPath}" />
  <sec:csrfMetaTags/>
  <style>
    body { font-family: system-ui,-apple-system,'Segoe UI',Roboto,'Noto Sans KR',sans-serif; margin: 24px; background:#fafafa;}
    .container { max-width: 800px; margin: 0 auto; }
    .field { margin-bottom: 12px; }
    .field input, .field textarea { width:100%; padding:10px; border:1px solid #ddd; border-radius:8px; }
    .btn { padding:8px 12px; border:1px solid #ddd; border-radius:8px; background:#fff; cursor:pointer; }
    .btn.primary { background:#111; color:#fff; border-color:#111; }
  </style>
</head>
<body>
  <div class="container">
    <h1>글 수정</h1>
    <form id="editForm">
      <div class="field">
        <input id="title" type="text" name="title" placeholder="제목" required />
      </div>
      <div class="field">
        <textarea id="content" name="content" rows="12" placeholder="내용" required></textarea>
      </div>
      <div style="display:flex; gap:8px;">
        <button type="submit" class="btn primary">저장</button>
        <a id="cancelBtn" href="#" class="btn">취소</a>
      </div>
    </form>
  </div>

  <script>
    (function(){
      const ctx='${ctx}';
      const path = location.pathname.replace(/\/+$/,'');
      const m = path.match(/\/kiaboard\/(\d+)\/edit$/);
      if(!m){ return; }
      const postId = m[1];

      function csrfHeaders(h){
        const token = document.querySelector('meta[name="_csrf"]')?.getAttribute('content');
        const header= document.querySelector('meta[name="_csrf_header"]')?.getAttribute('content');
        if(token && header){ h[header]=token; }
        return h;
      }

      async function load(){
        const res = await fetch(ctx + '/api/kiaboard/' + postId, { headers: { 'Accept':'application/json' } });
        if(!res.ok){ alert('불러오기 실패'); return; }
        const j = await res.json();
        document.getElementById('title').value = j.title || '';
        document.getElementById('content').value = j.content || '';
        document.getElementById('cancelBtn').href = ctx + '/kiaboard/' + postId;
      }

      document.getElementById('editForm').addEventListener('submit', async function(e){
        e.preventDefault();
        const payload = {
          title: (document.getElementById('title').value || '').trim(),
          content: (document.getElementById('content').value || '').trim()
        };
        if(!payload.title || !payload.content){ alert('제목/내용을 입력하세요.'); return; }

        const res = await fetch(ctx + '/api/kiaboard/' + postId, {
          method:'PUT',
          headers: csrfHeaders({
            'Accept':'application/json',
            'Content-Type':'application/json;charset=UTF-8'
          }),
          body: JSON.stringify(payload)
        });
        if(!res.ok){
          const txt = await res.text();
          alert('수정 실패\n' + txt.slice(0,300));
          return;
        }
        location.href = ctx + '/kiaboard/' + postId;
      });

      load();
    })();
  </script>
</body>
</html>