package com.fastcode.application.workspace.dto;

import javax.validation.constraints.NotNull;
import org.hibernate.validator.constraints.Length;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateWorkspaceInput {

	@NotNull(message = "id Should not be null")
	private Long id;
	
	@NotNull(message = "name Should not be null")
	@Length(max = 255, message = "name must be less than 255 characters")
	private String name;

	@Length(max = 255, message = "description must be less than 255 characters")
	private String description;
	private Long version;


}
