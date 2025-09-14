package [=PackageName].application.report.dto;

import org.json.simple.JSONObject;

import java.math.BigInteger;
import java.math.BigDecimal;
import lombok.Getter;
import lombok.Setter;
import java.time.*;

@Getter @Setter
public class FindReportByIdOutput {

	private Long id;
	private Boolean isPublished;
	private String ctype;
	private String description;
	private JSONObject query;
	private String reportType;
	private String title;
	private String reportVersion;
	private String reportWidth;
	private Boolean isRefreshed;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long ownerId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] owner[=key?cap_first]; 
	</#list>
	</#if>
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>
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
	private Boolean isAssignedByDashboard;
	</#if>
	private Long orderId;
	private Long versiono;
	private String ownerDescriptiveField;
	
}
