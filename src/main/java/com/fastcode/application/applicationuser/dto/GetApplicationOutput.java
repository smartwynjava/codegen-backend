package com.fastcode.application.applicationuser.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class GetApplicationOutput {
   	
   	private Long id;
   	private String name;
   	private Long applicationuserApplicationId;
    private Long applicationuserUserId;
    
}
