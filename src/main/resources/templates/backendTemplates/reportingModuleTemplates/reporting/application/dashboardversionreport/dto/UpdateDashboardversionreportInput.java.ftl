package [=PackageName].application.dashboardversionreport.dto;

import javax.validation.constraints.NotNull;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateDashboardversionreportInput {

	@NotNull(message = "dashboardId Should not be null")
	private Long dashboardId;
	@NotNull(message = "reportId Should not be null")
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
    private Long versiono;
    
}
