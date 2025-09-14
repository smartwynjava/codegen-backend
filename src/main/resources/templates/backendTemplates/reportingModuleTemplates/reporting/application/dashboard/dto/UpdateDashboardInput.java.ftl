package [=PackageName].application.dashboard.dto;

import java.util.ArrayList;
import java.util.List;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;

import javax.validation.constraints.NotNull;
import [=PackageName].application.report.dto.UpdateReportInput;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateDashboardInput {

	private String description;
	@NotNull(message = "id Should not be null")
	private Long id;
	@NotNull
	private String title;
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
	List<UpdateReportInput> reportDetails= new ArrayList<>();
	<#if IncludeSharing>
	private Boolean isShareable;
	</#if>
	private Long versiono;
	
}
