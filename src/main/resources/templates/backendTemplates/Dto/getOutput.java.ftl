package [=PackageName]<#if ClassName == "File">.addons.docmgmt.application<#else>.application.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].dto;

import java.util.Date;
import java.util.UUID;
import java.io.File;
import java.util.List;
import java.time.*;
import lombok.Getter;
import lombok.Setter;
import java.math.BigDecimal;
import java.math.BigInteger;
<#list EnumDetails as key, value> 
<#if value.enumTable?lower_case == ClassName?lower_case >
import [=PackageName].domain.core.[=value.enumName?cap_first];
</#if>	
</#list> 

@Getter @Setter
public class Get[=RelationEntityName]Output {

 <#list RelationEntityFields as value>
    <#if value.fieldType?lower_case != "byte[]">
 	private [=value.fieldType] [=value.fieldName?uncap_first];
 	</#if>
</#list>
<#list Fields as fkey,fvalue>
 <#if fvalue.isPrimaryKey>
  	private [=fvalue.fieldType] [=ClassName?uncap_first][=fvalue.fieldName?cap_first];
  </#if>
</#list>

}
