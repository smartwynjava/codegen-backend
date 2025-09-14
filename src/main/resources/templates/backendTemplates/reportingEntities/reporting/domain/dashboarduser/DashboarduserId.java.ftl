package [=PackageName].domain.dashboarduser;

import java.io.Serializable;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter @Setter
@NoArgsConstructor
public class DashboarduserId implements Serializable {

	private static final long serialVersionUID = 1L;
    private Long dashboardId;
    <#if (AuthenticationType!="none" && !UserInput??)>
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>

    public DashboarduserId(Long dashboardId,<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>) {
		super();
		this.dashboardId = dashboardId;
		<#if (AuthenticationType!="none" && !UserInput??)>
  	    this.userId = userId; 
	    <#elseif AuthenticationType!="none" && UserInput??>
	    <#list PrimaryKeys as key,value>
	    this.user[=key?cap_first] = user[=key?cap_first];
  	    </#list>
	    </#if>
	}
    
}
