package [=PackageName].application.dashboardversion.dto;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import java.util.List;

import [=PackageName].application.report.dto.FindReportByIdOutput;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class FindDashboardversionByIdOutput {

	private String description;
	private Long id;
	private String title;
	private Boolean isRefreshed;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>
	private String userDescriptiveField;
	private List<FindReportByIdOutput> reportDetails;
	private Long versiono;
	
}
