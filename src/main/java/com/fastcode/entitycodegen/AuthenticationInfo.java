package com.fastcode.entitycodegen;

import java.util.List;
import java.util.Map;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class AuthenticationInfo {
	private String authenticationTable;
	private AuthenticationType authenticationType;
	private Boolean userOnly = false;
	private Boolean isUsers = false;
	private Map<String, String> authenticationFieldMapping;
	private Map<String, String> properties;
	private Map<String, List<FieldInfo>> fieldsInfo;

}
