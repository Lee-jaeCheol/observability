package com.example.hello.service;

import org.springframework.stereotype.Service;

@Service
public class HelloService {
    public String healthMessage() {
        return "ok";
    }

    public String helloMessage() {
        return "hello";
    }
}
