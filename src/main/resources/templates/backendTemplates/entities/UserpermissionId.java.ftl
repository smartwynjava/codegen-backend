package [=PackageName].domain.model;

import java.io.Serializable;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;

@Getter @Setter
@NoArgsConstructor
public class [=AuthenticationTable]permissionId implements Serializable {

    private static final long serialVersionUID = 1L;
	private Long permissionId;
    <#if (AuthenticationType!="none" && !UserInput??)>
    private Long userId;
  	<#elseif AuthenticationType!="none" && UserInput??>
  	<#if PrimaryKeys??>
  	<#list PrimaryKeys as key,value>
   	<#if value?lower_case == "long" || value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "double" || value?lower_case == "boolean" || value?lower_case == "date" || value?lower_case == "string">
    private [=value] [=AuthenticationTable?uncap_first][=key?cap_first];
  	</#if> 
  	</#list>
  	</#if>
  	</#if>
    
    public [=AuthenticationTable]permissionId(Long permissionId,<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>[=value] [=AuthenticationTable?uncap_first][=key?cap_first],<#else>[=value] [=AuthenticationTable?uncap_first][=key?cap_first]</#if></#list></#if>){
  		this.permissionId =permissionId;
  		<#if (AuthenticationType!="none" && !UserInput??)>
   		this.userId =userId;
  	    <#elseif AuthenticationType!="none" && UserInput??>
        <#list PrimaryKeys as key,value>
        this.[=AuthenticationTable?uncap_first][=key?cap_first]=[=AuthenticationTable?uncap_first][=key?cap_first];
        </#list>
        </#if>
    }
    
}