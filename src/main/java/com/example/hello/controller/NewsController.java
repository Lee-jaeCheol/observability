package com.example.hello.controller;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class NewsController {
    @GetMapping({"/news", "/news/"})
    public String news() {
        return "forward:/news/index.html";
    }
}
