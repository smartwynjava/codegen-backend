package [=PackageName].application.reportuser;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;

import [=PackageName].application.reportuser.dto.*;
import [=PackageName].domain.report.Report;
import [=PackageName].domain.reportuser.Reportuser;

@Mapper(componentModel = "spring")
public interface IReportuserMapper {

	Reportuser createReportuserInputToReportuser(CreateReportuserInput reportuserDto);

	@Mappings({ 
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "userId", target = "userId"),
		@Mapping(source = "user.userName", target = "userDescriptiveField"),    
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
		@Mapping(source = "user[=key?cap_first]", target = "user[=key?cap_first]"),
	</#list>
	<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   		@Mapping(source = "[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]", target = "userDescriptiveField"),  
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   		@Mapping(source = "[=AuthenticationTable?uncap_first].[=authValue.fieldName?uncap_first]", target = "userDescriptiveField"),   
   		</#if>
   		</#list>
   		</#if>
   		</#if>   
	</#if>    
		@Mapping(source = "reportId", target = "reportId"),                
	//	@Mapping(source = "report.title", target = "reportDescriptiveField"),                    
	}) 
	CreateReportuserOutput reportuserToCreateReportuserOutput(Reportuser entity);

	Reportuser updateReportuserInputToReportuser(UpdateReportuserInput reportuserDto);

	@Mappings({ 
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "userId", target = "userId"),
		@Mapping(source = "user.userName", target = "userDescriptiveField"), 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
		@Mapping(source = "user[=key?cap_first]", target = "user[=key?cap_first]"),
	</#list>
	<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   		@Mapping(source = "[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]", target = "userDescriptiveField"),  
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   		@Mapping(source = "[=AuthenticationTable?uncap_first].[=authValue.fieldName?uncap_first]", target = "userDescriptiveField"),   
   		</#if>
   		</#list>
   		</#if>
   		</#if>   
	</#if>   
		@Mapping(source = "reportId", target = "reportId"),                   
	//	@Mapping(source = "report.title", target = "reportDescriptiveField"),                    
	}) 
	UpdateReportuserOutput reportuserToUpdateReportuserOutput(Reportuser entity);

	@Mappings({ 
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "userId", target = "userId"),
		@Mapping(source = "user.userName", target = "userDescriptiveField"), 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
		@Mapping(source = "user[=key?cap_first]", target = "user[=key?cap_first]"),
	</#list>
	<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   		@Mapping(source = "[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]", target = "userDescriptiveField"),  
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   		@Mapping(source = "[=AuthenticationTable?uncap_first].[=authValue.fieldName?uncap_first]", target = "userDescriptiveField"),   
   		</#if>
   		</#list>
   		</#if>
   		</#if> 
	</#if>   
		@Mapping(source = "reportId", target = "reportId"),                   
	//	@Mapping(source = "report.title", target = "reportDescriptiveField"),                    
	}) 
	FindReportuserByIdOutput reportuserToFindReportuserByIdOutput(Reportuser entity);

	@Mappings({
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "reportuser.userId", target = "reportuserUserId"),
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
	    @Mapping(source = "reportuser.user[=key?cap_first]", target = "reportuserUser[=key?cap_first]"),
	</#list>
	</#if>   
	//	@Mapping(source = "reportuser.reportId", target = "reportuserReportId"),
	})
	GetReportOutput reportToGetReportOutput(Report report, Reportuser reportuser);

}
