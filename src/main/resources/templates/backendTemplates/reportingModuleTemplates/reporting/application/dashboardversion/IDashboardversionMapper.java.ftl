package [=PackageName].application.dashboardversion;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=PackageName].application.dashboardversion.dto.*;
import [=PackageName].domain.dashboardversion.Dashboardversion;
import [=PackageName].domain.dashboardversionreport.Dashboardversionreport;
import [=PackageName].domain.reportversion.Reportversion;

@Mapper(componentModel = "spring")
public interface IDashboardversionMapper {
	
   Dashboardversion createDashboardversionInputToDashboardversion(CreateDashboardversionInput dashboardversionDto);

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
   	}) 
   	CreateDashboardversionOutput dashboardversionToCreateDashboardversionOutput(Dashboardversion entity);

   	Dashboardversion updateDashboardversionInputToDashboardversion(UpdateDashboardversionInput dashboardversionDto);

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
   	                   
   	}) 
   	UpdateDashboardversionOutput dashboardversionToUpdateDashboardversionOutput(Dashboardversion entity);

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
   	}) 
   	FindDashboardversionByIdOutput dashboardversionToFindDashboardversionByIdOutput(Dashboardversion entity);

   	@Mappings({ 
	<#if (AuthenticationType!="none" && !UserInput??)>
	@Mapping(source = "userId", target = "userId"),
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
	@Mapping(source = "user[=key?cap_first]", target = "user[=key?cap_first]"),
	</#list>
	</#if>  
	@Mapping(source = "dversion", target = "dashboardVersion")
	}) 
	Dashboardversion dashboardversionToDashboardversion(Dashboardversion entity,<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>, String dversion);

   	@Mappings({ 
	<#if (AuthenticationType!="none" && !UserInput??)>
	@Mapping(source = "userId", target = "userId"),
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
	@Mapping(source = "user[=key?cap_first]", target = "user[=key?cap_first]"),
	</#list>
	</#if>  
	@Mapping(source = "dversion", target = "dashboardVersion")
	}) 
    Dashboardversionreport dashboardversionreportToDashboardversionreport(Dashboardversionreport dashboardreport,<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>,String dversion);
   
   	@Mappings({
	<#if (AuthenticationType!="none" && !UserInput??)>
	@Mapping(source = "user.id", target = "id"),
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
	@Mapping(source = "[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>"),
	</#list>
	</#if>                
	@Mapping(source = "dashboardversion.dashboardVersion", target = "dashboardVersion"),
	})
    Get[=AuthenticationTable]Output [=AuthenticationTable?uncap_first]ToGet[=AuthenticationTable]Output([=AuthenticationTable] [=AuthenticationTable?uncap_first], Dashboardversion dashboardversion);

}
