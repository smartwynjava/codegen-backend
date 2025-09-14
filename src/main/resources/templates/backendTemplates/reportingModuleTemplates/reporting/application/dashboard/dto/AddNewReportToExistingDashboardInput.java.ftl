package [=PackageName].application.dashboard.dto;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

import [=PackageName].application.report.dto.CreateReportInput;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class AddNewReportToExistingDashboardInput {
	
	private Long id;
	private String description;
	private String title;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long ownerId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] owner[=key?cap_first]; 
	</#list>
	</#if>
    private Boolean isPublished;
	List<CreateReportInput> reportDetails= new ArrayList<>();

}
