package com.fastcode.entitycodegen;

import java.util.List;
import java.util.Map;

import org.apache.commons.collections.map.HashedMap;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class EnumDetails {

	private String enumTable;
	private String enumSchema;
	private String enumName;
	private String enumType;
	private String enumColumn;
	private Map<String,String> enumValues = new HashedMap();
}
