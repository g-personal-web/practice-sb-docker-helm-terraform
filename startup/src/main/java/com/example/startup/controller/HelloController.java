package com.example.startup.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class HelloController {
	
    @GetMapping("/hello") // Maps HTTP GET requests to /hello
    public String sayHello() {
        return "Hello from Spring Boot!";
    }
    
    @GetMapping("/greeting") // Maps HTTP GET requests to /greeting
    public String getGreeting() {
        return "Greetings, user!";
    }

}
