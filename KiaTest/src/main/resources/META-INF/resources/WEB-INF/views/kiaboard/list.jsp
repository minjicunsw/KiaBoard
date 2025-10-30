<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="sec" uri="http://www.springframework.org/security/tags" %>
<%
    // 일부 톰캣 설정에서 contentType만으로 부족할 때 대비 (보수적)
    response.setCharacterEncoding("UTF-8");
%>
<!DOCTYPE html>
<html lang="ko">
<head>
  <meta charset="UTF-8" />
  <title>게시판 목록</title>
  <meta name="viewport" content="width=device-width, initial-scale=1" />

  <!-- 컨텍스트/CSRF 메타 -->
  <c:set var="ctx" value="${pageContext.request.contextPath}" />
  <sec:csrfMetaTags/>

  <style>
    body { font-family: system-ui, -apple-system, 'Segoe UI', Roboto, 'Noto Sans KR', sans-serif; margin: 24px; }
    .container { max-width: 1000px; margin: 0 auto; }
    .toolbar { display: flex; gap: 8px; margin-bottom: 12px; align-items: center; flex-wrap: wrap; }
    .toolbar input, .toolbar select { padding: 8px; border: 1px solid #ddd; border-radius: 8px; }
    .btn { padding: 8px 12px; border: 1px solid #ddd; border-radius: 8px; background: #fafafa; cursor: pointer; text-decoration: none; color: inherit; }
    .btn.primary { background: #111; color: #fff; border-color: #111; }
    table { width: 100%; border-collapse: collapse; }
    th, td { padding: 10px; border-bottom: 1px solid #eee; text-align: left; }
    th { background: #fafafa; }
    .pagination { display: flex; gap: 4px; margin-top: 12px; align-items: center; }
    .page-btn { padding: 6px 10px; border: 1px solid #ddd; background: #fff; border-radius: 6px; cursor: pointer; }
    .page-btn[disabled] { opacity: .5; cursor: not-allowed; }
    .muted { color:#888; }

    /* 우상단 유저 메뉴 */
    .topbar { display:flex; justify-content:flex-end; margin-bottom:16px; position: relative; }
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

  <!-- 상단 우측 로그인/회원가입/유저메뉴 -->
  <div class="topbar">
    <sec:authorize access="isAnonymous()">
      <a href="${ctx}/auth/login">로그인</a>&nbsp;|&nbsp;
      <a href="${ctx}/auth/signup">회원가입</a>
    </sec:authorize>

    <sec:authorize access="isAuthenticated()">
      <div class="user-menu">
        <button id="userTrigger" class="user-trigger" type="button">
          <sec:authentication property="name"/> ▾
        </button>
        <div id="userDropdown" class="user-dropdown">
          <a href="${ctx}/mypage/pwdCheck">내 정보</a>
          <form id="logoutForm" action="${ctx}/auth/logout" method="post" style="margin:0;">
            <input type="hidden" name="${_csrf.parameterName}" value="${_csrf.token}"/>
            <button type="submit">로그아웃</button>
          </form>
        </div>
      </div>
    </sec:authorize>
  </div>

  <div class="container">
    <h1 style="margin:0 0 10px;">게시판</h1>

    <form id="searchForm" class="toolbar">
      <select id="searchType" title="검색 대상">
        <option value="title">제목</option>
        <option value="content">내용</option>
        <option value="writer">작성자</option>
        <option value="all">전체</option>
      </select>
      <input id="keyword" type="text" placeholder="검색어" />
      <select id="periodMonths" title="검색 기간">
        <option value="0">전체기간</option>
        <option value="1">최근 1개월</option>
        <option value="3">최근 3개월</option>
        <option value="6">최근 6개월</option>
        <option value="12">최근 1년</option>
      </select>
      <button class="btn" id="searchBtn" type="submit">검색</button>

      <!-- 글쓰기 로그인 분기 -->
      <sec:authorize access="isAnonymous()">
        <button type="button" class="btn primary"
                onclick="alert('로그인 후 이용하시기 바랍니다.'); location.href='${ctx}/auth/login';">
          글쓰기
        </button>
      </sec:authorize>
      <sec:authorize access="isAuthenticated()">
        <a class="btn primary" href="${ctx}/kiaboard/insert">글쓰기</a>
      </sec:authorize>
    </form>

    <table>
      <thead>
      <tr>
        <th style="width:80px;">번호</th>
        <th>제목</th>
        <th style="width:160px;">작성자</th>
        <th style="width:120px;">조회수</th>
        <th style="width:200px;">작성일</th>
      </tr>
      </thead>
      <tbody id="tbody"></tbody>
    </table>

    <div class="pagination">
      <button id="prevBtn" class="page-btn" type="button">이전</button>
      <span id="pageInfo" style="padding:6px 8px;"></span>
      <button id="nextBtn" class="page-btn" type="button">다음</button>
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

    const $ = (id) => document.getElementById(id);
    const ctx = '${ctx}';
    let page = 0, size = 10;

    const esc = (s) => (s ?? '').toString()
      .replace(/&/g,'&amp;').replace(/</g,'&lt;')
      .replace(/>/g,'&gt;').replace(/"/g,'&quot;').replace(/'/g,'&#39;');

    function fmtDateTime(iso) {
      if (!iso) return '';
      const d = new Date(iso);
      const p = (n) => String(n).padStart(2,'0');
      return (
        d.getFullYear() + '-' + p(d.getMonth()+1) + '-' + p(d.getDate()) +
        ' ' + p(d.getHours()) + ':' + p(d.getMinutes())
      );
    }

    async function loadList(resetPage) {
      if (resetPage) page = 0;

      const params = new URLSearchParams({
        searchType:   $('searchType').value || 'title',
        keyword:      $('keyword').value || '',
        periodMonths: String(Number($('periodMonths').value || 0)),
        page:         String(page),
        size:         String(size)
      });

      const resp = await fetch(ctx + '/api/kiaboard?' + params.toString(), {
        headers: { 'Accept': 'application/json' }
      });
      if (!resp.ok) { alert('목록 조회 실패'); return; }
      const data = await resp.json();

      const rows = data.content || [];
      if (rows.length === 0) {
        $('tbody').innerHTML =
          '<tr><td colspan="5" class="muted">게시글이 없습니다.</td></tr>';
      } else {
        $('tbody').innerHTML = rows.map((b) => {
          const id = b.id;
          const title = esc(b.title ?? '');
          const writer = esc(b.writer ?? '');
          const views = b.views ?? 0;
          const rowNo = b.rowNo ?? '';
          const created = fmtDateTime(b.createdAt);

          return (
            '<tr>'
              + '<td>' + rowNo + '</td>'
              + '<td><a href="' + (ctx + '/kiaboard/' + id) + '">' + title + '</a></td>'
              + '<td>' + writer + '</td>'
              + '<td>' + views + '</td>'
              + '<td>' + created + '</td>'
            + '</tr>'
          );
        }).join('');
      }

      const totalPages = Math.max(1, data.totalPages ?? 1);
      $('prevBtn').disabled = !!data.first;
      $('nextBtn').disabled = !!data.last;
      $('pageInfo').textContent = ( (data.page ?? page) + 1 ) + ' / ' + totalPages;
    }

    $('prevBtn').onclick = () => { if (page > 0) { page--; loadList(false); } };
    $('nextBtn').onclick = () => { page++; loadList(false); };

    $('searchForm').addEventListener('submit', function (e) {
      e.preventDefault();
      loadList(true);
    });

    (function init(){
      $('periodMonths').value = '0';
      loadList(true);
    })();
  </script>
</body>
</html>