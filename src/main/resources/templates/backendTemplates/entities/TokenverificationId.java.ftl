package [=PackageName].domain.model;

import java.io.Serializable;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter @Setter
@NoArgsConstructor
public class TokenverificationId implements Serializable {

	private static final long serialVersionUID = 1L;
    private String tokenType;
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
  
	public TokenverificationId(String tokenType,<#if (AuthenticationType!="none" && !UserInput??)>Long id<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>[=value] [=key?uncap_first],<#else>[=value] [=key?uncap_first]</#if></#list></#if>) {
  		this.tokenType = tokenType;
  		<#if (AuthenticationType!="none" && !UserInput??)>
   		this.userId = id;
  	    <#elseif AuthenticationType!="none" && UserInput??>
        <#list PrimaryKeys as key,value>
        this.[=AuthenticationTable?uncap_first][=key?cap_first]=[=key?uncap_first];
        </#list>
        </#if>
    }
}