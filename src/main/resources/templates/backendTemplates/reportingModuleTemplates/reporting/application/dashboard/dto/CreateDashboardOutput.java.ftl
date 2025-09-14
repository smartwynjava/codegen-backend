package [=PackageName].application.dashboard.dto;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CreateDashboardOutput {

	private String description;
	private Long id;
	private String title;
	private Boolean isPublished;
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
	private Boolean isShareable;
	</#if>
	
}
