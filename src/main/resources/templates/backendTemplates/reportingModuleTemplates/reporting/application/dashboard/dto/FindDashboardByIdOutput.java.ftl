package [=PackageName].application.dashboard.dto;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import java.util.List;
import [=PackageName].application.report.dto.FindReportByIdOutput;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class FindDashboardByIdOutput {

	private String description;
	private String title;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>
	private Long id;
	private Boolean isPublished;
	private Boolean isRefreshed;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long ownerId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] owner[=key?cap_first]; 
	</#list>
	</#if>
	private String ownerDescriptiveField;
	private List<FindReportByIdOutput> reportDetails;
	private Long versiono;
	<#if IncludeSharing>
	private Boolean editable;
	private Boolean isResetted;
//	private Boolean isRefreshed;
	private Boolean ownerSharingStatus;
	private Boolean recipientSharingStatus;
	private Boolean isAssignedByRole;
	private Boolean isResetable;
	private Boolean sharedWithMe;
	private Boolean sharedWithOthers;
	private Boolean isShareable;
	</#if>
}
