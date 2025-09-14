package com.fastcode.application.apps.dto;

import javax.validation.constraints.NotNull;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class GitGenerationInfo {
	
	private GenerationInfo generationInfo;
	
	@NotNull(message = "gitCompany should not be null")
	private String gitCompany;
	
	@NotNull(message = "gitProvider should not be null")
	private String gitProvider;
	
	@NotNull(message = "repositoryName should not be null")
	private String repositoryName;

}
