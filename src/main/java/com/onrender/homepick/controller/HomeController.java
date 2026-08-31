package com.onrender.homepick.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ResponseBody;

// 자동 임포트 : shift + alt + o  (3번 4번줄이 자동으로 생김)
@Controller
public class HomeController{

    // 브라우저 화면에 "Hello World" 텍스트 그대로 출력
    @GetMapping("/")
    public String abcdef(){
        return "index";
    }

    // @RestController = @Controller + @ResponseBody
    // 데이터 자체(JSON 또는 Text)를 반환하려면
    // @ResponseBody필요

    @ResponseBody
    @GetMapping("/hello")
    public String home(){
        return "index";
    }
}