package [=PackageName].application.dashboard.dto;

import java.util.List;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;

import [=PackageName].application.report.dto.FindReportByIdOutput;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateDashboardOutput {

	private String description;
	private Long id;
	private String title;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long ownerId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] owner[=key?cap_first]; 
	</#list>
	</#if>
	private String ownerDescriptiveField;
	<#if IncludeSharing>
	private Boolean isShareable;
	</#if>
	private List<FindReportByIdOutput> reportDetails;
	private Boolean isRefreshed;
	private Long versiono;

}