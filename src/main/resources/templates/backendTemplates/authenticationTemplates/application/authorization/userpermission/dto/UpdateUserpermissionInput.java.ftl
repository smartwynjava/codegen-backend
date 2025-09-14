package [=PackageName].application.authorization.[=AuthenticationTable?lower_case]permission.dto;

import javax.validation.constraints.NotNull;
import org.hibernate.validator.constraints.Length;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class Update[=AuthenticationTable]permissionInput {

    @NotNull(message = "permissionId Should not be null")
    private Long permissionId;
  
    <#if AuthenticationType!="none" && !UserInput??>
    @NotNull(message = "user Id Should not be null")
    private Long [=AuthenticationTable?uncap_first]Id;
  	<#elseif AuthenticationType!="none" && UserInput??>
  	<#if PrimaryKeys??>
  	<#list PrimaryKeys as key,value>
   	<#if value?lower_case == "long" || value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "double" || value?lower_case == "boolean" || value?lower_case == "date" || value?lower_case == "string">
    @NotNull(message = "[=key?uncap_first] Should not be null")
    private [=value] [=AuthenticationTable?uncap_first][=key?cap_first];
  	</#if> 
  	</#list>
  	</#if>
  	</#if>
    private Boolean revoked;
    
    private Long version;
  
}
