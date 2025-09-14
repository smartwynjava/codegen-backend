package com.fastcode.entitycodegen;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class MetaDataDetails {

	private Map<String, Boolean> autoIncrementFieldsMap = new HashMap<String, Boolean>();
	private Map<String, Boolean> nullableFieldsMap = new HashMap<String, Boolean>();
	private Map<String, String> colDefinitionMap = new HashMap<String, String>();
	private Map<String, String> colSizeMap = new HashMap<String, String>();
	private Map<String, String> decimalDigitMap = new HashMap<String, String>();
	private List<String> byteArrayColumns = new ArrayList<String>();
	private Map<String, EnumDetails> enumDetailsMap = new HashMap<String, EnumDetails>();

}
