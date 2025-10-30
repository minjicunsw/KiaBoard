package com.kia.controller;

import java.util.Map;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.kia.service.MemberService;

import lombok.RequiredArgsConstructor;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/auth/dup")
public class DupCheckApiController {
	private final MemberService memberService;

	 @GetMapping("/ping")                 // 간단 매핑 확인용
	    public Map<String,String> ping() { return Map.of("ok","true"); }

	    @GetMapping("/loginId")
	    public Map<String,Boolean> loginId(@RequestParam("value") String v){
	        boolean exists = v!=null && !v.trim().isEmpty() && memberService.existsLoginId(v.trim());
	        return Map.of("exists", exists);
	    }

	    @GetMapping("/nickname")
	    public Map<String,Boolean> nickname(@RequestParam("value") String v){
	        boolean exists = v!=null && !v.trim().isEmpty() && memberService.existsNickname(v.trim());
	        return Map.of("exists", exists);
	    }
	}