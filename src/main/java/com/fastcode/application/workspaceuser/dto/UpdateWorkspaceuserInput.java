package com.fastcode.application.workspaceuser.dto;

import javax.validation.constraints.NotNull;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateWorkspaceuserInput {

	@NotNull(message = "workspaceId Should not be null")
	private Long workspaceId;

	@NotNull(message = "user Id Should not be null")
	private Long userId;
	private Long version;

}
