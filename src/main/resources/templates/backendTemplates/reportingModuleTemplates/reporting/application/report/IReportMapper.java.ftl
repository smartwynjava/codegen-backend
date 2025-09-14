package [=PackageName].application.report;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=PackageName].application.report.dto.*;
import [=PackageName].application.reportversion.dto.CreateReportversionInput;
import [=PackageName].application.reportversion.dto.CreateReportversionOutput;
import [=PackageName].application.reportversion.dto.UpdateReportversionInput;
import [=PackageName].application.reportversion.dto.UpdateReportversionOutput;
import [=PackageName].domain.report.Report;
<#if IncludeSharing>
import [=PackageName].domain.reportuser.Reportuser;
import [=EntityPackage].domain.core.authorization.role.Role;
</#if>
import [=PackageName].domain.reportversion.Reportversion;

@Mapper(componentModel = "spring")
public interface IReportMapper {

	Report createReportInputToReport(CreateReportInput reportDto);
	
	@Mappings({  
	<#if (AuthenticationType!="none" && !UserInput??)>
	@Mapping(source = "ownerId", target = "userId"),
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
	@Mapping(source = "owner[=key?cap_first]", target = "user[=key?cap_first]"),
	</#list>
	</#if>                         
	}) 
	CreateReportversionInput createReportInputToCreateReportversionInput(CreateReportInput reportDto);

	@Mappings({ 
		@Mapping(source = "entity.id", target = "id"),     
	<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "entity.user.id", target = "ownerId"), 
		@Mapping(source = "entity.user.userName", target = "ownerDescriptiveField"),
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
		@Mapping(source = "entity.[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "owner[=key?cap_first]"),
	</#list>
	<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].fieldName??>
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
	CreateReportOutput reportAndCreateReportversionOutputToCreateReportOutput(Report entity, CreateReportversionOutput reportversionOutput);

	@Mappings({ 
		@Mapping(source = "report.id", target = "id"),   
		<#if (AuthenticationType!="none" && !UserInput??)>
	@Mapping(source = "report.user.id", target = "ownerId"), 
	@Mapping(source = "report.user.userName", target = "ownerDescriptiveField"),
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
	@Mapping(source = "report.[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "owner[=key?cap_first]"),
	</#list>
	<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].fieldName??>
   		@Mapping(source = "report.[=AuthenticationTable?uncap_first].<#if DescriptiveField[AuthenticationTable].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[AuthenticationTable].fieldName?cap_first]<#else>[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]</#if>", target = "ownerDescriptiveField"),  
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   		@Mapping(source = "report.[=AuthenticationTable?uncap_first].<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>", target = "ownerDescriptiveField"),
   		</#if>
   		</#list>
   		</#if>
   		</#if> 
	</#if>                  
		                 
	}) 
	CreateReportOutput reportAndReportversionToCreateReportOutput(Report report, Reportversion reportversion);

	<#if IncludeSharing>
	@Mappings({
		@Mapping(source = "role.id", target = "id"),  
		@Mapping(source = "report.id", target = "reportId"),
	})
	GetRoleOutput roleToGetRoleOutput(Role role, Report report);
	
    @Mappings({    
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "reportuser.user.userName", target = "ownerDescriptiveField"),
	<#elseif AuthenticationType!="none" && UserInput??>
	<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].fieldName??>
   		@Mapping(source = "reportuser.[=AuthenticationTable?uncap_first].<#if DescriptiveField[AuthenticationTable].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[AuthenticationTable].fieldName?cap_first]<#else>[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]</#if>", target = "ownerDescriptiveField"),  
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   		@Mapping(source = "reportuser.[=AuthenticationTable?uncap_first].<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>", target = "ownerDescriptiveField"),
   		</#if>
   		</#list>
   		</#if>
   		</#if> 
	</#if>      
		<#if IncludeSharing>  
		@Mapping(source = "reportuser.isRefreshed", target = "isRefreshed"),
		</#if>                           
	}) 
	</#if>
	FindReportByIdOutput createReportOutputToFindReportByIdOutput(CreateReportOutput report<#if IncludeSharing>, Reportuser reportuser</#if>);

	Report updateReportInputToReport(UpdateReportInput reportDto);
	
	UpdateReportversionInput updateReportInputToUpdateReportversionInput(UpdateReportInput reportDto);

	@Mappings({ 
		@Mapping(source = "entity.id", target = "id"), 
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "entity.user.id", target = "ownerId"), 
		@Mapping(source = "entity.user.userName", target = "ownerDescriptiveField"),
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
		@Mapping(source = "entity.[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "owner[=key?cap_first]"),
	</#list>
	<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].fieldName??>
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
	UpdateReportOutput reportAndUpdateReportversionOutputToUpdateReportOutput(Report entity, UpdateReportversionOutput reportversion);

	@Mappings({
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "reportversion.userId", target = "userId"), 
		@Mapping(source = "report.user.id", target = "ownerId"), 
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "reportversion.user[=key?cap_first]", target = "user[=key?cap_first]"), 
		@Mapping(source = "report.[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "owner[=key?cap_first]"),
		</#list>
		</#if>  
		<#if IncludeSharing>  
		@Mapping(source = "reportuser.isRefreshed", target = "isRefreshed"),
		</#if>
		@Mapping(source = "reportversion.reportId", target = "id"),
		@Mapping(source = "report.versiono", target = "versiono")
	})
	FindReportByIdOutput reportEntitiesToFindReportByIdOutput(Report report, Reportversion reportversion<#if IncludeSharing>, Reportuser reportuser</#if>);

	@Mappings({ 
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "entity.user.id", target = "ownerId"), 
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "entity.[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "owner[=key?cap_first]"),
		</#list>
		</#if>    
		@Mapping(source = "entity.versiono", target = "versiono")
	}) 
	FindReportByIdOutput reportToFindReportByIdOutput(Report entity, Reportversion reportversion);

	@Mappings({
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "user.id", target = "id"),
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>"),
		</#list>
		</#if>  
		@Mapping(source = "report.id", target = "reportId"),
	})
	Get[=AuthenticationTable]Output [=AuthenticationTable?uncap_first]ToGet[=AuthenticationTable]Output([=AuthenticationTable] [=AuthenticationTable?uncap_first], Report report);
	
	@Mappings({
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "reportversion.userId", target = "userId"), 
		<#if IncludeSharing>
		@Mapping(source = "report.user.id", target = "ownerId"), 
		</#if>
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "reportversion.user[=key?cap_first]", target = "user[=key?cap_first]"), 
		<#if IncludeSharing>
		@Mapping(source = "report.[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "owner[=key?cap_first]"),
		</#if>
		</#list>
		</#if>  
		<#if IncludeSharing>  
		@Mapping(source = "reportuser.isRefreshed", target = "isRefreshed"),
		</#if>
		@Mapping(source = "reportversion.reportId", target = "id")
	})
	ReportDetailsOutput reportEntitiesToReportDetailsOutput(Report report, Reportversion reportversion<#if IncludeSharing>, Reportuser reportuser</#if>);
	
}
