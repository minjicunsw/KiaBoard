package com.kia.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class KiaBoardUpdateRequest {

	@NotBlank 
	private String title;
	@NotBlank 
	private String content;
}
