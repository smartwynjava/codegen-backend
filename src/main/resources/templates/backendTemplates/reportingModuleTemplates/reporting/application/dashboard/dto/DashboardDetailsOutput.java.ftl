package [=PackageName].application.dashboard.dto;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class DashboardDetailsOutput {

	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>
	private Long id;
	private String description;
	private String dashboardVersion;
	private Boolean isPublished;
	private String title;
	private Boolean isRefreshed;
	<#if IncludeSharing>
	private Boolean editable;
	private Boolean isResetted;
//	private Boolean isRefreshed;
	private Boolean ownerSharingStatus;
	private Boolean recipientSharingStatus;
	private Boolean isAssignedByRole;
	private Boolean sharedWithMe;
	private Boolean sharedWithOthers;
	private Boolean isShareable;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long ownerId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] owner[=key?cap_first]; 
	</#list>
	</#if>
	</#if>
	private String ownerDescriptiveField;

}
