package [=PackageName].domain.core;

public enum [=EnumName?cap_first] implements PersistableEnum<String> {
	<#list EnumValues as key, value>
	[=key?trim]("[=value?trim]")<#sep>,
	</#list>;
	
	private final String value;       

	private [=EnumName?cap_first](String s) {
		value = s;
	}

	public String getName() {
		return value;
	}

	@Override
	public String getValue() {
		return value;
	}
	
	public static class Converter extends AbstractEnumConverter<[=EnumName?cap_first], String> {
        public Converter() {
            super([=EnumName?cap_first].class);
        }
    }
}