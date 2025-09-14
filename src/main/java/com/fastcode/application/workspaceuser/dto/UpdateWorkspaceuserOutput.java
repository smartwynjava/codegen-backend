package com.fastcode.application.workspaceuser.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateWorkspaceuserOutput {

  private Long workspaceId;
  private Long userId;
  private String userDescriptiveField;
  private String workspaceDescriptiveField;

}