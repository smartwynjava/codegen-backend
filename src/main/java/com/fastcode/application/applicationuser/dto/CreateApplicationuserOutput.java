package com.fastcode.application.applicationuser.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CreateApplicationuserOutput {

  	private Long applicationId;
    private Long userId;
    private String userDescriptiveField;
  	private String applicationDescriptiveField;
  	private Boolean revoked;
    
}
