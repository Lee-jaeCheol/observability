package com.example.hello.controller;

import com.example.hello.dto.HelloResponse;
import com.example.hello.service.HelloService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class HelloController {
    private final HelloService helloService;

    public HelloController(HelloService helloService) {
        this.helloService = helloService;
    }

    @GetMapping("/api/health")
    public HelloResponse health() {
        return new HelloResponse(helloService.healthMessage());
    }

    @GetMapping("/api/hello")
    public HelloResponse hello() {
        return new HelloResponse(helloService.helloMessage());
    }
}
