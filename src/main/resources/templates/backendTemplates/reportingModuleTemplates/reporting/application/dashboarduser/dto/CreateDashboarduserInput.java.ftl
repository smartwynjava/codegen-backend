package [=PackageName].application.dashboarduser.dto;

import javax.validation.constraints.NotNull;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CreateDashboarduserInput {

	<#if (AuthenticationType!="none" && !UserInput??)>
	@NotNull(message = "userId Should not be null")
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
	@NotNull(message = "user[=key?cap_first] Should not be null")
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>

	@NotNull(message = "dashboardId Should not be null")
	private Long dashboardId;
	
	private Boolean editable;
	private Boolean isResetted;
	private Boolean isRefreshed;
	private Boolean ownerSharingStatus;
	private Boolean recipientSharingStatus;
	private Boolean isAssignedByRole;

}
