package com.fastcode.application.workspace.dto;

import java.util.Date;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class FindWorkspaceByIdOutput {

	private Long id;
	private String name;
	private String description;
	private Date createdDate;
	private Long creatorId;
	private Boolean isAssigned;
	private Long version;

}
