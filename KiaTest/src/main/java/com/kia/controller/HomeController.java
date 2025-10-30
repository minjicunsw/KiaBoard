package com.kia.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class HomeController {

    // 루트(/)로 들어오면 로그인 화면으로 보냄
    @GetMapping("/")
    public String home() {
        return "redirect:/kiaboard/list";
    }
}