package [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+"preference" || ClassName == "Tokenverification" || ClassName == "Jwtentity")>.authorization</#if>.[=ClassName?lower_case];

import java.time.*;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.util.Date;
import javax.persistence.*;
import java.io.Serializable;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;

@Getter @Setter
@NoArgsConstructor
public class [=ClassName]Id implements Serializable {

	private static final long serialVersionUID = 1L;
	
<#list Fields as key,value>
 <#if value.isPrimaryKey>
  <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsettime" || value.fieldType?lower_case == "offsetdatetime">
    private [=value.fieldType] [=value.fieldName];
  <#elseif value.fieldType?lower_case == "date">
  	<#if value.temporalType?? && value.temporalType?lower_case == "date">
  	@Temporal(TemporalType.DATE)
  	private Date [=value.fieldName];
  	<#else>
  	private Date [=value.fieldName];
  	</#if>
  <#elseif value.fieldType?lower_case == "java.sql.time">
  	private java.sql.Time [=value.fieldName];
  </#if> 
 </#if>
</#list>
    
    public [=ClassName]Id(<#list PrimaryKeys?keys?sort as key><#if key_has_next>[=PrimaryKeys[key]] [=key],<#else>[=PrimaryKeys[key]] [=key]</#if></#list>) {
    <#list Fields as key,value>
    <#if value.isPrimaryKey>
    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsettime" || value.fieldType?lower_case == "offsetdatetime">
 	this.[=value.fieldName] = [=value.fieldName];
 	</#if> 
 	</#if>
    </#list>
    }
    
}