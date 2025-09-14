package [=PackageName].application.reportversion;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import [=PackageName].application.reportversion.dto.CreateReportversionInput;
import [=PackageName].application.reportversion.dto.CreateReportversionOutput;
import [=PackageName].application.reportversion.dto.FindReportversionByIdOutput;
import [=PackageName].application.reportversion.dto.Get[=AuthenticationTable]Output;
import [=PackageName].application.reportversion.dto.UpdateReportversionInput;
import [=PackageName].application.reportversion.dto.UpdateReportversionOutput;
import [=PackageName].domain.reportversion.Reportversion;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];


@Mapper(componentModel = "spring")
public interface IReportversionMapper {
	Reportversion createReportversionInputToReportversion(CreateReportversionInput reportversionDto);

	@Mappings({ 
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "userId", target = "userId"),
		@Mapping(source = "user.userName", target = "userDescriptiveField"),
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
		@Mapping(source = "user[=key?cap_first]", target = "user[=key?cap_first]"),
	</#list>
	<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].fieldName??>
   		@Mapping(source = "[=AuthenticationTable?uncap_first].<#if DescriptiveField[AuthenticationTable].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[AuthenticationTable].fieldName?cap_first]<#else>[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]</#if>", target = "userDescriptiveField"),  
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   		@Mapping(source = "[=AuthenticationTable?uncap_first].<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>", target = "userDescriptiveField"),   
   		</#if>
   		</#list>
   		</#if>
   		</#if> 
	</#if>   
		@Mapping(source = "report.id", target = "reportId")
		
	}) 
	CreateReportversionOutput reportversionToCreateReportversionOutput(Reportversion entity);

	@Mappings({ 
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "userId", target = "userId"),
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
		@Mapping(source = "user[=key?cap_first]", target = "user[=key?cap_first]"),
	</#list>
	</#if>   
		@Mapping(source = "version", target = "reportVersion")
	}) 
	Reportversion reportversionToReportversion(Reportversion entity,<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>, String version);

	Reportversion updateReportversionInputToReportversion(UpdateReportversionInput reportversionDto);

	@Mappings({  
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "userId", target = "userId"),
		@Mapping(source = "user.userName", target = "userDescriptiveField"),
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
		@Mapping(source = "user[=key?cap_first]", target = "user[=key?cap_first]"),
	</#list>
	<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].fieldName??>
   		@Mapping(source = "[=AuthenticationTable?uncap_first].<#if DescriptiveField[AuthenticationTable].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[AuthenticationTable].fieldName?cap_first]<#else>[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]</#if>", target = "userDescriptiveField"),  
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   		@Mapping(source = "[=AuthenticationTable?uncap_first].<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>", target = "userDescriptiveField"),   
   		</#if>
   		</#list>
   		</#if>
   		</#if> 
	</#if>    
		@Mapping(source = "report.id", target = "reportId")                   
	}) 
	UpdateReportversionOutput reportversionToUpdateReportversionOutput(Reportversion entity);

	@Mappings({ 
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "userId", target = "userId"),
		@Mapping(source = "user.userName", target = "userDescriptiveField"), 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
		@Mapping(source = "user[=key?cap_first]", target = "user[=key?cap_first]"),
	</#list>
	<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].fieldName??>
   		@Mapping(source = "[=AuthenticationTable?uncap_first].<#if DescriptiveField[AuthenticationTable].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[AuthenticationTable].fieldName?cap_first]<#else>[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]</#if>", target = "userDescriptiveField"),  
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   		@Mapping(source = "[=AuthenticationTable?uncap_first].<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>", target = "userDescriptiveField"),   
   		</#if>
   		</#list>
   		</#if>
   		</#if> 
	</#if>            
		@Mapping(source = "report.id", target = "reportId")                  
	}) 
	FindReportversionByIdOutput reportversionToFindReportversionByIdOutput(Reportversion entity);


	@Mappings({
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "user.id", target = "id"),
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
		@Mapping(source = "[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>"),
	</#list>
	</#if>                  
		@Mapping(source = "reportversion.reportVersion", target = "reportVersion"),
	})
	Get[=AuthenticationTable]Output [=AuthenticationTable?uncap_first]ToGet[=AuthenticationTable]Output([=AuthenticationTable] [=AuthenticationTable?uncap_first], Reportversion reportversion);

}