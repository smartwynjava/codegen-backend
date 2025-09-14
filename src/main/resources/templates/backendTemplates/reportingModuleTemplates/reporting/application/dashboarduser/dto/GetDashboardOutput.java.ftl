package [=PackageName].application.dashboarduser.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class GetDashboardOutput {
	
	private String description;
	private Long id;
	private String title;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long dashboarduserUserId;
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] dashboarduserUser[=key?cap_first]; 
	</#list>
	</#if>
	

}
