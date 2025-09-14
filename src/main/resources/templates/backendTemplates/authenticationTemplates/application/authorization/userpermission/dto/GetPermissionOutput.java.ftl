package [=PackageName].application.authorization.[=AuthenticationTable?lower_case]permission.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class GetPermissionOutput {

   	private String displayName;
   	private Long id;
   	private String name;

   	private Long [=AuthenticationTable?uncap_first]permissionPermissionId;
  
    <#if AuthenticationType!="none" && !UserInput?? >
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
