package com.kia.service;

import java.util.List;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.kia.domain.KiaBoard;
import com.kia.dto.PageResponse;
import com.kia.mapper.KiaBoardMapper;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class KiaBoardServiceImpl implements KiaBoardService {

	private final KiaBoardMapper mapper;

    @Override
    @Transactional(readOnly = true)
    public PageResponse<KiaBoard> list(String searchType, String keyword,
                                       int periodMonths, int page, int size) {
        int offset = page * size;
        List<KiaBoard> rows = mapper.findAll(searchType, keyword, periodMonths, offset, size);
        long total = mapper.count(searchType, keyword, periodMonths);
        int totalPages = (int) Math.ceil((double) total / size);
        return new PageResponse<>(rows, page, size, total, totalPages,
                page == 0, page + 1 >= totalPages);
    }

    @Override
    @Transactional(readOnly = true)
    public KiaBoard get(Long id, boolean increaseHit) {
        KiaBoard board = mapper.findById(id);
        if (increaseHit && board != null) {
            mapper.increaseHit(id);
        }
        return board;
    }

    @Override
    @Transactional
    public Long create(KiaBoard board) {
        mapper.insert(board);
        return board.getId();
    }

    @Override
    @Transactional
    public void update(Long id, KiaBoard board) {
        board.setId(id);
        mapper.update(board);
    }

    @Override
    @Transactional
    public void delete(Long id) {
        mapper.delete(id);
    }
}
