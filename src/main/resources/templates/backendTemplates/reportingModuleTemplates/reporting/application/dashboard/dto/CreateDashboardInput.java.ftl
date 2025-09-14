package [=PackageName].application.dashboard.dto;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import javax.validation.constraints.NotNull;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CreateDashboardInput {

	private String description;
	private Boolean isPublished;
	@NotNull
	private String title;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long ownerId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] owner[=key?cap_first]; 
	</#list>
	</#if>
	<#if IncludeSharing>
	private Boolean isShareable;
	</#if>
	
}
