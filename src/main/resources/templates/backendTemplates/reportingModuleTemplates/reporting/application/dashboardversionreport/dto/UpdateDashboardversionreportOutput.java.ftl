package [=PackageName].application.dashboardversionreport.dto;

import lombok.Getter;
import lombok.Setter;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;

@Getter @Setter
public class UpdateDashboardversionreportOutput {

	private Long dashboardId;
	private Long reportId;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>
	private String dashboardVersion;
	private String reportWidth;
	private Long orderId;

}