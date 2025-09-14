package [=PackageName].application.authorization.[=AuthenticationTable?lower_case]permission.dto;

import java.util.Date;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class Get[=AuthenticationTable]Output {
 
   <#list Fields as key,value>
   <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "string">
   private [=value.fieldType] [=key?uncap_first];
   </#if> 
   </#list>

   	private Long [=AuthenticationTable]permissionPermissionId;

   <#if AuthenticationType!="none" && !UserInput??>
   	private Long [=AuthenticationTable?uncap_first]permission[=AuthenticationTable]Id;
   	
   <#elseif AuthenticationType!="none" && UserInput??>
   <#if PrimaryKeys??>
   <#list PrimaryKeys as key,value>
   <#if value?lower_case == "long" || value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "double" || value?lower_case == "boolean" || value?lower_case == "date" || value?lower_case == "string">
    private [=value] [=AuthenticationTable?uncap_first]permission[=AuthenticationTable?cap_first][=key?cap_first];
  
   </#if> 
   </#list>
   </#if>
   </#if>
}
