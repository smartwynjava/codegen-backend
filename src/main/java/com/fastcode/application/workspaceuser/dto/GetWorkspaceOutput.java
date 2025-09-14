package com.fastcode.application.workspaceuser.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class GetWorkspaceOutput {
    
    private Long id;
    private String name;
    private Long workspaceuserWorkspaceId;  
    private Long workspaceuserUserId;
  
}
