package com.fastcode;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableAsync;

@SpringBootApplication 
@EnableAsync
public class CodegenApplication {

	public static void main(String[] args) {
	
		SpringApplication.run(CodegenApplication.class, args);

	}
}
