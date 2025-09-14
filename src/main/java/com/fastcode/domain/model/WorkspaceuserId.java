package com.fastcode.domain.model;

import java.io.Serializable;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter @Setter
@NoArgsConstructor
public class WorkspaceuserId implements Serializable {

	private static final long serialVersionUID = 1L;
    private Long workspaceId;
    private Long userId;
    
	public WorkspaceuserId(Long workspaceId, Long userId) {
		super();
		this.workspaceId = workspaceId;
		this.userId = userId;
	}
    
}
