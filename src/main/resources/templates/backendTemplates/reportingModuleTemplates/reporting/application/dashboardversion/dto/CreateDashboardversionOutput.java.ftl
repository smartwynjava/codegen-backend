package [=PackageName].application.dashboardversion.dto;

import java.math.BigInteger;
import java.math.BigDecimal;
import lombok.Getter;
import lombok.Setter;
import java.time.*;

@Getter @Setter
public class CreateDashboardversionOutput {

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
	
}
