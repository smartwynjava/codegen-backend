package com.fastcode.application.applicationuser.dto;

import javax.validation.constraints.NotNull;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateApplicationuserInput {

    @NotNull(message = "applicationId Should not be null")
    private Long applicationId;
    
    @NotNull(message = "user Id Should not be null")
    private Long userId;
    
    private Boolean revoked;
    
    private Long version;
 
}
