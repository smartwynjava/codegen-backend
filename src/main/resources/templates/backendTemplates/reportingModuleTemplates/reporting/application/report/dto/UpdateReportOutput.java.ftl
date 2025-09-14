package [=PackageName].application.report.dto;

import org.hibernate.validator.constraints.Length;
import org.json.simple.JSONObject;
import java.math.BigInteger;
import java.math.BigDecimal;

import java.time.*;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateReportOutput {

	private Long id;
	private Boolean isPublished;
	private String ctype;
	private String description;
	private JSONObject query;
	@Length(max = 255, message = "reportType must be less than 255 characters")
	private String reportType;
	private String title;
	private String reportWidth;
	private Boolean isRefreshed;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long ownerId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] owner[=key?cap_first]; 
	</#list>
	</#if>
	private String ownerDescriptiveField;
	<#if IncludeSharing>
	private Boolean isAssignedByDashboard;
	</#if>

}