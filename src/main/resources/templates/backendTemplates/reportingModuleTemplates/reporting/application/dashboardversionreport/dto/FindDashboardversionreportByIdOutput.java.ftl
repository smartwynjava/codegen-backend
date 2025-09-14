package [=PackageName].application.dashboardversionreport.dto;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class FindDashboardversionreportByIdOutput {

	private Long dashboardId;
	private Long reportId;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>
	private String dasboardVersion;
	private String reportWidth;
	private Long orderId;
	private Long versiono;
	
}
