package com.fastcode.application.apps.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class DeleteAppsInput {
 
	private Boolean deleteLocal;
	private Boolean deleteGit;
}
