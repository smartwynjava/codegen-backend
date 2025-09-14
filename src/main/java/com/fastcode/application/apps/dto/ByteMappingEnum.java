package com.fastcode.application.apps.dto;

public enum ByteMappingEnum {
    FIXED_POINT_NUMBER_ARRAY("List<Double>"),
    FLOATING_POINT_NUMBER_ARRAY("List<Double>"),
    CHARACTER_ARRAY("char[]"),
    STRING("String"),
    BINARY_FILE("File");

    private String label;

	private ByteMappingEnum(String label) {
        this.label = label;
    }
	
	public String getLabel() {
		return this.label;
	}
}
