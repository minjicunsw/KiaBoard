package com.kia;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
//@MapperScan("com.kia.mapper")
public class KiaTestApplication {

	public static void main(String[] args) {
		SpringApplication.run(KiaTestApplication.class, args);
	}

}
