package com.fastcode.entitycodegen;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class RelationInfo {

	private String parentEntity;
	private String relationType;
	private String relationEntity;
	private Boolean isParent=false;
	
}
