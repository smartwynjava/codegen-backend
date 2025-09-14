package [=PackageName].application.core<#if (AuthenticationType == "database" || AuthenticationType == "ldap") && ClassName == AuthenticationTable>.authorization</#if>.[=AuthenticationTable?lower_case].dto;

import java.time.*;
import java.util.Date;
import java.util.UUID;
import java.sql.SQLXML;
import javax.validation.constraints.NotNull;
import org.hibernate.validator.constraints.Length;
import javax.validation.constraints.Pattern;
import lombok.Getter;
import lombok.Setter;
import java.math.BigDecimal;
import java.math.BigInteger;

@Getter @Setter
public class [=AuthenticationTable]Profile {

	<#if AuthenticationFields??>
	<#list AuthenticationFields as authKey,authValue>
	<#if authKey == "UserName">
	<#if Fields[authValue.fieldName]?? &&  Fields[authValue.fieldName].isPrimaryKey == false>
	@NotNull(message = "[=authValue.fieldName?uncap_first] Should not be null")
	<#if authValue.length !=0>
	@Length(max = [=authValue.length?c], message = "[=authValue.fieldName?uncap_first] must be less than [=authValue.length?c] characters")
	</#if>
	private String [=authValue.fieldName?uncap_first];
	
    </#if>
	<#elseif authKey== "EmailAddress">
	@NotNull(message = "[=authValue.fieldName?uncap_first] Should not be null")
	<#if authValue.length !=0>
	@Length(max = [=authValue.length?c], message = "[=authValue.fieldName?uncap_first] must be less than [=authValue.length?c] characters")
	</#if>
	@Pattern(regexp = "[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\\.[a-z0-9!#$%&'*+/=?^_`{|}~-]+)*@(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?", message = "[=authValue.fieldName?cap_first] should be valid")
	private String [=authValue.fieldName?uncap_first];
	
	</#if>
	</#list>
	<#list Fields as key,value>
	<#if CreateUpdateFields?seq_contains(key)>
	<#if value.isPrimaryKey == false>
   	<#if AuthenticationFieldsNames?? && !AuthenticationFieldsNames?seq_contains(value.fieldName)>
	<#if value.isNullable==false>
    @NotNull(message = "[=value.fieldName] Should not be null")
    </#if>
  	private [=value.fieldType] [=value.fieldName];
  	
    </#if> 
    </#if>
    </#if>
	</#list>
	<#else>
	<#if AuthenticationType =="database">	
	@NotNull(message = "emailAddress Should not be null")
	@Length(max = 256, message = "emailAddress must be less than 256 characters")
	@Pattern(regexp = "[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\\.[a-z0-9!#$%&'*+/=?^_`{|}~-]+)*@(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?", message = "Email Address should be valid")
	private String emailAddress;
	
	@NotNull(message = "firstName Should not be null")
	@Length(max = 32, message = "firstName must be less than 32 characters")
	private String firstName;
	
	@NotNull(message = "lastName Should not be null")
	@Length(max = 32, message = "lastName must be less than 32 characters")
	private String lastName;
	
	@Length(max = 32, message = "phoneNumber must be less than 32 characters")
	private String phoneNumber;
	
	</#if>
	@NotNull(message = "userName Should not be null")
	@Length(max = 32, message = "userName must be less than 32 characters")
	private String userName;
	</#if>
	
	private String theme;
    private String language;
	
}
