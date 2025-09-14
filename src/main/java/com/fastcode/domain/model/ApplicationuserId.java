package com.fastcode.domain.model;

import java.io.Serializable;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter @Setter
@NoArgsConstructor
public class ApplicationuserId implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private Long applicationId;
    private Long userId;
    
    
	public ApplicationuserId(Long applicationId, Long userId) {
		super();
		this.applicationId = applicationId;
		this.userId = userId;
	}
    
}
