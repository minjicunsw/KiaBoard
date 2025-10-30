package com.kia.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class KiaBoardCreateRequest {

	@NotBlank 
	private String title;
	@NotBlank 
	private String content;
	@NotBlank 
	private String writer;
}
