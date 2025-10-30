package com.kia.service;

import com.kia.domain.KiaBoard;
import com.kia.dto.PageResponse;

public interface KiaBoardService {

	  PageResponse<KiaBoard> list(String searchType, String keyword,
              int periodMonths, int page, int size);

KiaBoard get(Long id, boolean increaseHit);

Long create(KiaBoard board);

/** 작성자 검증 포함: 성공 시 true, 권한없음 false */
boolean update(Long id, KiaBoard board, String username);

/** 작성자 검증 포함: 성공 시 true, 권한없음 false (무결성 제약 시 IllegalStateException) */
boolean delete(Long id, String username);
}
