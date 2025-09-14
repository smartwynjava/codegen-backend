package [=PackageName].domain.reportuser;

import java.io.Serializable;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter @Setter
@NoArgsConstructor
public class ReportuserId implements Serializable {

	private static final long serialVersionUID = 1L;
    private Long reportId;
    <#if (AuthenticationType!="none" && !UserInput??)>
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>

    public ReportuserId(Long reportId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>) {
		super();
		this.reportId = reportId;
		<#if (AuthenticationType!="none" && !UserInput??)>
  	    this.userId = userId; 
	    <#elseif AuthenticationType!="none" && UserInput??>
	    <#list PrimaryKeys as key,value>
	    this.user[=key?cap_first] = user[=key?cap_first];
  	    </#list>
	    </#if>
	}
    
}
