package com.fastcode.application.apps.dto;

import javax.validation.constraints.NotNull;
import org.hibernate.validator.constraints.Length;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateAppsInput {
	
	@NotNull
	private Long id;
	@Length(max = 500, message = "description must be less than 500 characters")
	private String description;
	@NotNull
	@Length(max = 255, message = "App name must be less than 255 characters")
	private String name;
	private Long version;
	private Boolean processAdminApp;
 	private Boolean taskApp;
 	private Long tenantId;
}
