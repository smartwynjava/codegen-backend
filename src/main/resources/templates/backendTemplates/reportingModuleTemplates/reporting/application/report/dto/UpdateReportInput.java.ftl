package [=PackageName].application.report.dto;

import javax.validation.constraints.NotNull;
import java.math.BigInteger;
import java.math.BigDecimal;

import org.hibernate.validator.constraints.Length;
import org.json.simple.JSONObject;

import java.time.*;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateReportInput {

	@NotNull
	private Long id;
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
	private Boolean isPublished;
	private String ctype;
	private String description;
	private JSONObject query;
	@Length(max = 255, message = "reportType must be less than 255 characters")
	private String reportType;
	@NotNull
	private String title;
	private String reportWidth;
	<#if IncludeSharing>
    private Boolean isAssignedByDashboard;
    </#if>
    private Long versiono;
	
}
