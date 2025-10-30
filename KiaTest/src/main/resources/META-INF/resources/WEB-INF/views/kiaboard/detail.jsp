<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%
    response.setCharacterEncoding("UTF-8");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8" />
  <meta http-equiv="Content-Type" content="text/html; charset=UTF-8" />
  <title>게시글 상세</title>
  <meta name="viewport" content="width=device-width, initial-scale=1" />

  <c:set var="ctx" value="${pageContext.request.contextPath}" />
  <sec:csrfMetaTags/>

  <style>
    body { font-family: system-ui,-apple-system,'Segoe UI',Roboto,'Noto Sans KR',sans-serif; margin: 24px; background:#fafafa;}
    .container { max-width: 900px; margin: 0 auto; }
    .topbar-wrap { display:flex; align-items:center; justify-content:space-between; margin-bottom:12px; }
    .btn { padding: 6px 10px; border: 1px solid #ddd; border-radius: 8px; background: #fff; cursor: pointer; text-decoration: none; color: #111; }
    .btn.primary { background: #111; color: #fff; border-color: #111; }
    .btn[disabled] { opacity:.5; cursor:not-allowed; }
    .card { border: 1px solid #e5e7eb; border-radius: 12px; padding: 16px; background: #fff; }
    .meta { color: #666; font-size: 14px; margin-bottom: 8px; display: flex; gap: 12px; flex-wrap: wrap; }
    .content { white-space: pre-wrap; line-height: 1.65; }
    .actions { display: flex; gap: 8px; justify-content: flex-end; margin-top: 16px; }
    .replies { margin-top: 24px; }
    .reply-card { border:1px solid #e5e7eb; border-radius:10px; padding:12px; margin-top:10px; background:#fff; }
    .reply-meta { font-size:13px; color:#666; display:flex; gap:8px; align-items:center;}
    .reply-body { margin-top:8px; white-space:pre-wrap; line-height:1.6; }
    .reply-actions { display:flex; gap:6px; margin-top:8px; flex-wrap: wrap; }
    .thread-children { margin-left:28px; border-left:3px solid #f0f0f0; padding-left:12px; }
    .badge-re { display:inline-block; font-size:12px; padding:1px 6px; border-radius:6px; background:#eef2ff; color:#3730a3; }
    .counts { margin-left:auto; display:inline-flex; gap:8px; color:#999; font-size:12px; }
    .muted { color:#9ca3af; font-style:italic; }
    textarea.reply-input { width:100%; min-height:80px; padding:8px; }
    /* OP 강조 */
    .reply-card.op { background: #FFF7E6; border-color:#FDE6C5; }
    .badge-op { display:inline-block; font-size:12px; padding:1px 6px; border-radius:6px; background:#ffe2b5; color:#8a4b08; }

    /* 우상단 유저 메뉴 (list.jsp와 동일) */
    .user-menu { position: relative; display:inline-block; }
    .user-trigger { background:none; border:none; color:#2563eb; cursor:pointer; font-weight:600; }
    .user-dropdown {
      position:absolute; right:0; top:calc(100% + 6px);
      background:#fff; border:1px solid #e5e7eb; border-radius:8px; min-width:160px;
      box-shadow: 0 8px 24px rgba(0,0,0,0.08); padding:6px; display:none; z-index: 10;
    }
    .user-dropdown a, .user-dropdown button {
      width:100%; text-align:left; padding:8px 10px; border:none; background:none; cursor:pointer;
      border-radius:6px; color:#111; text-decoration:none; display:block;
    }
    .user-dropdown a:hover, .user-dropdown button:hover { background:#f4f4f5; }
  </style>
</head>
<body>
  <div class="container">
    <!-- 상단 바: 좌측 ← 목록 / 우측 유저메뉴 -->
    <div class="topbar-wrap">
      <a href="${ctx}/kiaboard/list" class="btn">← 목록</a>

      <div>
        <sec:authorize access="isAuthenticated()">
          <div class="user-menu">
            <button id="userTrigger" class="user-trigger" type="button">
              <sec:authentication property="name"/> ▾
            </button>
            <div id="userDropdown" class="user-dropdown">
              <a href="${ctx}/mypage/pwdCheck">내 정보</a>
              <form id="logoutForm" action="${ctx}/auth/logout" method="post" style="margin:0;">
                <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}" />
                <button type="submit">로그아웃</button>
              </form>
            </div>
          </div>
        </sec:authorize>
        <sec:authorize access="isAnonymous()">
          <a href="${ctx}/auth/login" class="btn">로그인</a>
        </sec:authorize>
      </div>
    </div>

    <div class="card">
      <h1 id="title">제목 로딩중…</h1>
      <div class="meta">
        <span>작성자: <strong id="writer">-</strong></span>
        <span>조회수: <strong id="views">-</strong></span>
        <span>작성일: <strong id="createdAt">-</strong></span>
        <span>수정일: <strong id="updatedAt">-</strong></span>
      </div>
      <hr />
      <div id="content" class="content">내용 로딩중…</div>

      <div class="actions">
        <a id="editBtn" class="btn" style="display:none;">수정</a>
        <button id="deleteBtn" class="btn" type="button" style="display:none;">삭제</button>
      </div>
    </div>

    <div class="replies">
      <h2>댓글</h2>

      <sec:authorize access="isAnonymous()">
        <div class="card">
          <div class="muted">
            댓글은 <a href="${ctx}/auth/login">로그인</a> 후 작성할 수 있어요.
          </div>
        </div>
      </sec:authorize>

      <sec:authorize access="isAuthenticated()">
        <div class="card">
          <form id="rootReplyForm">
            <textarea class="reply-input" name="content" placeholder="댓글을 입력하세요"></textarea>
            <div class="actions" style="justify-content:flex-end; margin-top:8px;">
              <button type="submit" class="btn">등록</button>
            </div>
          </form>
        </div>
      </sec:authorize>

      <div id="replyList"></div>
    </div>
  </div>

  <script>
    // 우상단 유저 드롭다운
    (function(){
      const trig = document.getElementById('userTrigger');
      const dd   = document.getElementById('userDropdown');
      if (trig && dd) {
        trig.addEventListener('click', function(e){
          e.stopPropagation();
          dd.style.display = (dd.style.display === 'block') ? 'none' : 'block';
        });
        document.addEventListener('click', function(){ dd.style.display = 'none'; });
      }
    })();

    (function(){
      const ctx = '${ctx}';
      const path = window.location.pathname.replace(/\/+$/,'');
      const m = path.match(/\/kiaboard\/(\d+)(?:\/.*)?$/);
      if(!m){ return; }
      const postId = m[1];

      const loginUserLoginId = '<sec:authentication property="name" htmlEscape="true"/>';
      const isAuth = !!'${pageContext.request.userPrincipal != null}';

      function $(id){ return document.getElementById(id); }
      function esc(s){ return (s||'').replace(/[&<>"']/g, c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c])); }
      function fmt(iso){ try{var d=new Date(iso);return d.toLocaleString();}catch(e){return iso||'-';} }

      function csrfHeaders(h){
        const token = document.querySelector('meta[name="_csrf"]')?.getAttribute('content');
        const header= document.querySelector('meta[name="_csrf_header"]')?.getAttribute('content');
        if(token && header){ h[header]=token; }
        return h;
      }

      async function postForm(url, bodyObj){
        const headers = csrfHeaders({'Content-Type':'application/x-www-form-urlencoded', 'Accept':'application/json'});
        const body = new URLSearchParams(bodyObj || {});
        const res = await fetch(url, { method:'POST', headers, body });
        if(!res.ok){
          let msg = '';
          try {
            const ct = res.headers.get('Content-Type') || '';
            if (ct.includes('application/json')) {
              const j = await res.json();
              msg = j.error || '요청 실패';
            } else {
              msg = (await res.text()).slice(0,500);
            }
          } catch(e) { msg = '요청 실패: ' + res.status; }
          throw new Error(msg);
        }
        try { return await res.json(); } catch(e){ return {}; }
      }

      let OP_LOGIN_ID = null, OP_USER_ID = null, OP_NICKNAME = null;

      function normalizeStr(s) {
        if (s == null) return '';
        const map = {'&amp;':'&','&lt;':'<','&gt;':'>','&quot;':'"','&#39;':"'"};
        let t = String(s).replace(/(&(?:amp|lt|gt|quot|#39);)/g, m => map[m] || m);
        return t.trim().toLowerCase();
      }

      async function loadPost(){
        const res = await fetch(ctx + '/api/kiaboard/' + postId + '?increaseHit=true', { headers: { 'Accept': 'application/json' } });
        if(!res.ok){ alert("게시글을 불러오지 못했습니다."); return; }
        const data = await res.json();
        $("title").innerText = data.title || '(제목 없음)';
        $("writer").innerText = data.writer || '-';
        $("views").innerText = (data.views ?? 0);
        $("createdAt").innerText = fmt(data.createdAt);
        $("updatedAt").innerText = fmt(data.updatedAt);
        $("content").innerText = data.content || '(내용 없음)';

        OP_LOGIN_ID = data.authorLoginId || null;
        OP_USER_ID  = (data.authorId !== undefined && data.authorId !== null) ? data.authorId : null;
        OP_NICKNAME = data.authorNickname || data.writer || null;

        if (isAuth && data.writer && String(data.writer) === String(loginUserLoginId)) {
          $("editBtn").style.display = '';
          $("deleteBtn").style.display = '';
        } else {
          $("editBtn").style.display = 'none';
          $("deleteBtn").style.display = 'none';
        }
      }

      function isOwner(reply){
        return isAuth && loginUserLoginId && String(loginUserLoginId) === String(reply.authorLoginId || "");
      }

      function isOPReply(node){
        if (OP_LOGIN_ID && node.authorLoginId && String(OP_LOGIN_ID) === String(node.authorLoginId)) return true;
        if (OP_USER_ID != null && node.authorId != null && String(OP_USER_ID) === String(node.authorId)) return true;
        if (OP_NICKNAME && node.authorNickname) {
          return normalizeStr(OP_NICKNAME) === normalizeStr(node.authorNickname);
        }
        return false;
      }

      async function loadReplies(){
        const res = await fetch(ctx + '/replies/' + postId, { headers: { 'Accept': 'application/json' } });
        if(!res.ok){ return; }
        const list = await res.json();
        renderReplies(list || []);
      }

      function actionButtons(r, isChild){
        const deleted = r.isDeleted === 'Y';
        let html = '';
        html += '<button class="btn" data-like="' + r.id + '" ' + (deleted ? 'disabled' : '') + '>'
              + '추천 ' + (r.likeCount ?? 0) + '</button>';
        if(isAuth){
          html += ' <button class="btn" data-dislike="' + r.id + '" ' + (deleted ? 'disabled' : '') + '>'
               +  '반대 ' + (r.dislikeCount ?? 0) + '</button>';
          html += ' <button class="btn" data-report="' + r.id + '" ' + (deleted ? 'disabled' : '') + '>신고</button>';
          if(!isChild){
            html += ' <button class="btn" data-reply="' + r.id + '" ' + (deleted ? 'disabled' : '') + '>답글</button>';
          }
          if(isOwner(r)){
            html += ' <button class="btn" data-edit="' + r.id + '" ' + (deleted ? 'disabled' : '') + '>수정</button>';
            html += ' <button class="btn" data-del="' + r.id + '" ' + (deleted ? 'disabled' : '') + '>삭제</button>';
          }
        } else {
          html += ' <button class="btn" onclick="alert(\'로그인이 필요합니다.\');return false;">반대</button>';
          html += ' <button class="btn" onclick="alert(\'로그인이 필요합니다.\');return false;">신고</button>';
        }
        return html;
      }

      function renderReplies(flat){
        const byId = new Map();
        flat.forEach(r => byId.set(r.id, { ...r, children: [] }));

        const roots = [];
        byId.forEach(node => {
          const pid = node.parentId ?? node.parent_id ?? null;
          if (pid && byId.has(pid)) byId.get(pid).children.push(node);
          else roots.push(node);
        });

        function sortTree(nodes){
          nodes.sort((a,b)=>(a.id-b.id));
          nodes.forEach(n=>sortTree(n.children));
        }
        sortTree(roots);

        const rootEl = document.getElementById('replyList');
        rootEl.innerHTML = '';
        roots.forEach(n => renderThread(n, rootEl));
      }

      function renderThread(node, container){
        const isChild = !!(node.parentId ?? node.parent_id);

        const card = document.createElement('div');
        card.className = 'reply-card';
        card.dataset.id = node.id;

        const displayName = function(r){ return r.authorNickname; };

        const isOP = isOPReply(node);
        if (isOP) card.classList.add('op');

        const body = (node.isDeleted === 'Y')
          ? '<span class="muted">(삭제된 댓글)</span>'
          : esc(node.content || '');

        let inner = '';
        inner += '<div class="reply-meta">';
        if (isChild) inner += '<span class="badge-re">RE</span>';
        if (isOP)   inner += '<span class="badge-op">작성자</span>';
        inner += '<span>작성자 ' + esc(displayName(node)) + '</span>';
        inner += '<span class="counts">'
              +   '<span>추천 ' + (node.likeCount ?? 0) + '</span>'
              +   '<span>반대 ' + (node.dislikeCount ?? 0) + '</span>'
              +   '<span>신고 ' + (node.reportCount ?? 0) + '</span>'
              + '</span>'
              + '</div>'
              + '<div class="reply-body">' + body + '</div>'
              + '<div class="reply-actions">' + actionButtons(node, isChild) + '</div>';

        card.innerHTML = inner;
        container.appendChild(card);

        if (node.children && node.children.length){
          const childBox = document.createElement('div');
          childBox.className = 'thread-children';
          card.appendChild(childBox);
          node.children.forEach(ch => renderThread(ch, childBox));
        }
      }

      document.getElementById('editBtn').onclick = function(){
        window.location.href = ctx + '/kiaboard/' + postId + '/edit';
      };

      document.getElementById('deleteBtn').onclick = async function(){
        if(!confirm('정말로 삭제하시겠습니까?')) return;
        try{
          await fetch(ctx + '/api/kiaboard/' + postId, {
            method: 'DELETE',
            headers: csrfHeaders({'Accept':'application/json'})
          });
          alert('삭제되었습니다.');
          window.location.href = ctx + '/kiaboard/list';
        }catch(e){
          alert(e.message || '삭제 실패');
        }
      };

      document.addEventListener('click', async function(e){
        const t = e.target;
        try {
          if(t.matches('[data-like]')){
            const rid = t.getAttribute('data-like');
            await postForm(ctx + '/replies/' + rid + '/like');
            await loadReplies();
          }
          if(t.matches('[data-dislike]')){
            if(!isAuth){ alert('로그인이 필요합니다.'); return; }
            const rid = t.getAttribute('data-dislike');
            await postForm(ctx + '/replies/' + rid + '/dislike');
            await loadReplies();
          }
          if (t.matches('[data-report]')) {
            if (!isAuth) { alert('로그인이 필요합니다.'); return; }
            const rid = t.getAttribute('data-report');
            let reason = prompt('신고 사유를 입력하세요 (예: 욕설, 광고 등)');
            if (reason === null) return;
            reason = (reason || '').trim();
            if (!reason) { alert('신고 사유를 입력해주세요.'); return; }
            await postForm(ctx + '/replies/' + rid + '/report', { reason });
            await loadReplies();
          }
          if (t.matches('[data-reply]')) {
            if (!isAuth) { alert('로그인이 필요합니다.'); return; }
            const parentId = t.getAttribute('data-reply');
            const card = t.closest('.reply-card');
            let form = card.querySelector('.child-reply-form');
            if (form) { form.remove(); return; }
            form = document.createElement('form');
            form.className = 'child-reply-form';
            form.style.marginTop = '8px';
            form.innerHTML =
              '<textarea class="reply-input" name="content" placeholder="답글을 입력하세요"></textarea>' +
              '<div class="reply-actions" style="justify-content:flex-end;margin-top:6px;">' +
              '  <button type="submit" class="btn">등록</button>' +
              '</div>';
            card.appendChild(form);

            form.addEventListener('submit', async function(ev){
              ev.preventDefault();
              const content = (form.content?.value || '').trim();
              if (!content) { alert('답글 내용을 입력하세요.'); return; }
              try {
                await postForm(ctx + '/replies/' + postId + '/' + parentId, { content });
                await loadReplies();
              } catch (err) { alert(err.message); }
            });
          }
          if (t.matches('[data-edit]')) {
            const rid = t.getAttribute('data-edit');
            const card = t.closest('.reply-card');
            const current = (card?.querySelector('.reply-body')?.innerText || '')
                            .replace('(삭제된 댓글)','').trim();
            const next = prompt('내용을 수정하세요', current);
            if (next == null) return;
            const content = (next || '').trim();
            if (!content) { alert('내용을 입력하세요.'); return; }
            await postForm(ctx + '/replies/' + rid + '/edit', { content });
            await loadReplies();
          }
          if (t.matches('[data-del]')) {
            const rid = t.getAttribute('data-del');
            if (!confirm('이 댓글을 삭제하시겠습니까?')) return;
            await postForm(ctx + '/replies/' + rid + '/delete', { postId });
            await loadReplies();
          }
        } catch(err){ alert(err.message); }
      });

      const rootForm = document.getElementById('rootReplyForm');
      if (rootForm) {
        rootForm.addEventListener('submit', async function(e){
          e.preventDefault();
          const content = (rootForm.content?.value || '').trim();
          if (!content) { alert('댓글 내용을 입력하세요.'); return; }
          try {
            await postForm(ctx + '/replies/' + postId, { content });
            rootForm.reset();
            await loadReplies();
          } catch (err) { alert(err.message); }
        });
      }

      (async () => {
        await loadPost();
        await loadReplies();
      })();
    })();
  </script>
</body>
</html>