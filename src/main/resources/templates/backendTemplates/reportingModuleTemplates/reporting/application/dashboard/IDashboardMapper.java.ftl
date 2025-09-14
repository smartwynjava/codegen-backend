package [=PackageName].application.dashboard;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=PackageName].application.dashboard.dto.*;
import [=PackageName].application.dashboardversion.dto.CreateDashboardversionInput;
import [=PackageName].application.dashboardversion.dto.CreateDashboardversionOutput;
import [=PackageName].application.dashboardversion.dto.UpdateDashboardversionInput;
import [=PackageName].application.dashboardversion.dto.UpdateDashboardversionOutput;
import [=PackageName].application.report.dto.CreateReportInput;
import [=PackageName].domain.dashboard.Dashboard;
<#if IncludeSharing>
import [=PackageName].domain.dashboarduser.Dashboarduser;
import [=EntityPackage].domain.core.authorization.role.Role;
</#if>
import [=PackageName].domain.dashboardversion.Dashboardversion;
import [=PackageName].domain.report.Report;

@Mapper(componentModel = "spring")
public interface IDashboardMapper {

	@Mappings({ 
		<#if (AuthenticationType!="none" && !UserInput??)>
	    @Mapping(source = "ownerId", target = "userId") 
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "owner[=key?cap_first]", target = "user[=key?cap_first]"),
		</#list>
		</#if>                       
	}) 
	CreateDashboardversionInput creatDashboardInputToCreateDashboardversionInput(CreateDashboardInput dashboardDto);

	Dashboard createDashboardInputToDashboard(CreateDashboardInput dashboardDto);

	CreateDashboardInput addNewReportToNewDashboardInputTocreatDashboardInput(AddNewReportToNewDashboardInput input);
	
	CreateDashboardInput addExistingReportToNewDashboardInputTocreatDashboardInput(AddExistingReportToNewDashboardInput input);

	Dashboard addExistingReportToNewDashboardInputToDashboard(AddExistingReportToNewDashboardInput input);

	Report createDashboardAndReportInputToReport(CreateReportInput reportDto);

	@Mappings({ 
		@Mapping(source = "entity.id", target = "id"), 
		<#if (AuthenticationType!="none" && !UserInput??)>
	    @Mapping(source = "entity.[=AuthenticationTable?uncap_first].id", target = "ownerId"), 
	    @Mapping(source = "entity.[=AuthenticationTable?uncap_first].userName", target = "ownerDescriptiveField"),                   
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "entity.[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "owner[=key?cap_first]"), 
		</#list>
		<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   		@Mapping(source = "entity.[=AuthenticationTable?uncap_first].<#if DescriptiveField[AuthenticationTable].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[AuthenticationTable].fieldName?cap_first]<#else>[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]</#if>", target = "ownerDescriptiveField"),  
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   		@Mapping(source = "entity.[=AuthenticationTable?uncap_first].<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>", target = "ownerDescriptiveField"),
   		</#if>
   		</#list>
   		</#if>
   		</#if>                      
		</#if>                     
	}) 
	CreateDashboardOutput dashboardAndCreateDashboardversionOutputToCreateDashboardOutput(Dashboard entity, CreateDashboardversionOutput dashboardversion);

	@Mappings({ 
		@Mapping(source = "dashboardversion.dashboardId", target = "id"), 
		<#if (AuthenticationType!="none" && !UserInput??)>
	    @Mapping(source = "dashboardversion.userId", target = "ownerId"),  
	    @Mapping(source = "dashboardversion.user.userName", target = "ownerDescriptiveField"),                   
		    
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "dashboardversion.user[=key?cap_first]", target = "owner[=key?cap_first]"),      
		</#list>
		<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   		@Mapping(source = "dashboardversion.[=AuthenticationTable?uncap_first].<#if DescriptiveField[AuthenticationTable].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[AuthenticationTable].fieldName?cap_first]<#else>[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]</#if>", target = "ownerDescriptiveField"),  
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   		@Mapping(source = "dashboardversion.[=AuthenticationTable?uncap_first].<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>", target = "ownerDescriptiveField"),   
   		</#if>
   		</#list>
   		</#if>
   		</#if>  
		</#if>                               
	}) 
	CreateDashboardOutput dashboardAndDashboardversionToCreateDashboardOutput(Dashboard dashboard, Dashboardversion dashboardversion);

	
	UpdateDashboardversionInput updateDashboardInputToUpdateDashboardversionInput(UpdateDashboardInput dashboardDto);
	
	@Mappings({ 
		@Mapping(source = "entity.id", target = "id"), 
		<#if (AuthenticationType!="none" && !UserInput??)>
	    @Mapping(source = "entity.user.id", target = "ownerId"), 
	    @Mapping(source = "entity.user.userName", target = "ownerDescriptiveField"),
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "entity.[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "owner[=key?cap_first]"), 
		</#list>
		<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   		@Mapping(source = "entity.[=AuthenticationTable?uncap_first].<#if DescriptiveField[AuthenticationTable].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[AuthenticationTable].fieldName?cap_first]<#else>[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]</#if>", target = "ownerDescriptiveField"),  
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   		@Mapping(source = "entity.[=AuthenticationTable?uncap_first].<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>", target = "ownerDescriptiveField"),
   		</#if>
   		</#list>
   		</#if>
   		</#if>
		</#if>                 
			
	}) 
	UpdateDashboardOutput dashboardAndUpdateDashboardversionOutputToUpdateDashboardOutput(Dashboard entity, UpdateDashboardversionOutput dashboardversion);
	
	Dashboard updateDashboardInputToDashboard(UpdateDashboardInput dashboardDto);

	@Mappings({ 
		<#if (AuthenticationType!="none" && !UserInput??)>
	   @Mapping(source = "user.id", target = "ownerId")  
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "owner[=key?cap_first]"),
		</#list>
		</#if>                    
	}) 
	UpdateDashboardOutput dashboardToUpdateDashboardOutput(Dashboard entity);

	@Mappings({ 
		<#if (AuthenticationType!="none" && !UserInput??)>
	    @Mapping(source = "user.id", target = "ownerId"),  
		@Mapping(source = "user.userName", target = "ownerDescriptiveField") 
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "owner[=key?cap_first]"),
		</#list>
		<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   		@Mapping(source = "[=AuthenticationTable?uncap_first].<#if DescriptiveField[AuthenticationTable].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[AuthenticationTable].fieldName?cap_first]<#else>[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]</#if>", target = "ownerDescriptiveField"),  
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   		@Mapping(source = "[=AuthenticationTable?uncap_first].<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>", target = "ownerDescriptiveField"),
   		</#if>
   		</#list>
   		</#if>
   		</#if>
		</#if>                  
	}) 
	FindDashboardByIdOutput dashboardToFindDashboardByIdOutput(Dashboard entity);
	
	@Mappings({ 
		<#if (AuthenticationType!="none" && !UserInput??)>
	    @Mapping(source = "ownerId", target = "userId")  
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "owner[=key?cap_first]", target = "user[=key?cap_first]"),
		</#list>
		</#if>              
	}) 
	FindDashboardByIdOutput dashboardOutputToFindDashboardByIdOutput(CreateDashboardOutput entity);

	@Mappings({
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "dashboardversion.userId", target = "userId"), 
	    @Mapping(source = "dashboard.user.id", target = "ownerId"), 
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "dashboardversion.user[=key?cap_first]", target = "user[=key?cap_first]"), 
		@Mapping(source = "dashboard.[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "owner[=key?cap_first]"), 
		</#list>
		</#if> 
		@Mapping(source = "dashboardversion.dashboardId", target = "id"),
		<#if IncludeSharing>
		@Mapping(source = "dashboardversion.isRefreshed", target = "isRefreshed"),
		</#if>
		@Mapping(source = "dashboard.versiono", target = "versiono")
	})
	FindDashboardByIdOutput dashboardEntitiesToFindDashboardByIdOutput(Dashboard dashboard, Dashboardversion dashboardversion<#if IncludeSharing>, Dashboarduser dashboarduser</#if>);

	@Mappings({
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "dashboardversion.userId", target = "userId"), 
		<#if IncludeSharing>
	    @Mapping(source = "dashboard.user.id", target = "ownerId"), 
	    </#if>
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "dashboardversion.user[=key?cap_first]", target = "user[=key?cap_first]"),
		<#if IncludeSharing> 
		@Mapping(source = "dashboard.[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "owner[=key?cap_first]"), 
		</#if>
		</#list>
		</#if> 
		<#if IncludeSharing> 
		@Mapping(source = "dashboardversion.isRefreshed", target = "isRefreshed"),
		</#if>
		@Mapping(source = "dashboardversion.dashboardId", target = "id"),
	})
	DashboardDetailsOutput dashboardEntitiesToDashboardDetailsOutput(Dashboard dashboard, Dashboardversion dashboardversion<#if IncludeSharing>, Dashboarduser dashboarduser</#if>);

	@Mappings({
	    <#if (AuthenticationType!="none" && !UserInput??)>
	    @Mapping(source = "user.id", target = "id"), 
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>"), 
		</#list>
		</#if>    
		                 
		@Mapping(source = "dashboard.id", target = "dashboardId"),
	})
	Get[=AuthenticationTable]Output [=AuthenticationTable?uncap_first]ToGet[=AuthenticationTable]Output([=AuthenticationTable] [=AuthenticationTable?uncap_first], Dashboard dashboard);
	<#if IncludeSharing>
	
	@Mappings({
		@Mapping(source = "role.id", target = "id"),                  
		@Mapping(source = "dashboard.id", target = "dashboardId"),
	})
	GetRoleOutput roleToGetRoleOutput(Role role, Dashboard dashboard);
	</#if>
}
