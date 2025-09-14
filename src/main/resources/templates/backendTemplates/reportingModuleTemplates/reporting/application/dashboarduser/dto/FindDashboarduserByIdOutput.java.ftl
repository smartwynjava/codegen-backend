package [=PackageName].application.dashboarduser.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class FindDashboarduserByIdOutput {

	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>
	private Long dashboardId;
	private Boolean editable;
	private Boolean isResetted;
	private Boolean isRefreshed;
	private Boolean ownerSharingStatus;
	private Boolean recipientSharingStatus;
	private Boolean isAssignedByRole; 
	private String userDescriptiveField;
	private Long versiono;
}
