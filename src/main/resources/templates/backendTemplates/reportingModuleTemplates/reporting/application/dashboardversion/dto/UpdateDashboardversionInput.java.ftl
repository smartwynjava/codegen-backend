package [=PackageName].application.dashboardversion.dto;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import javax.validation.constraints.NotNull;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateDashboardversionInput {

	private String description;
	@NotNull(message = "id Should not be null")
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
	private Long dashboardId;
	private String dashboardVersion;
	private Long versiono;

}
