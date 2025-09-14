package [=PackageName].application.dashboarduser;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;

import [=PackageName].application.dashboarduser.dto.*;
import [=PackageName].domain.dashboard.Dashboard;
import [=PackageName].domain.dashboarduser.Dashboarduser;

@Mapper(componentModel = "spring")
public interface IDashboarduserMapper {

	Dashboarduser createDashboarduserInputToDashboarduser(CreateDashboarduserInput dashboarduserDto);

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
		@Mapping(source = "dashboardId", target = "dashboardId")                                  
	}) 
	CreateDashboarduserOutput dashboarduserToCreateDashboarduserOutput(Dashboarduser entity);

	Dashboarduser updateDashboarduserInputToDashboarduser(UpdateDashboarduserInput dashboarduserDto);

	@Mappings({ 
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "userId", target = "userId"),
		@Mapping(source = "user.userName", target = "userDescriptiveField") ,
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
		@Mapping(source = "dashboardId", target = "dashboardId")                 
	}) 
	UpdateDashboarduserOutput dashboarduserToUpdateDashboarduserOutput(Dashboarduser entity);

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
		@Mapping(source = "dashboardId", target = "dashboardId")                  
	}) 
	FindDashboarduserByIdOutput dashboarduserToFindDashboarduserByIdOutput(Dashboarduser entity);

	@Mappings({
		<#if (AuthenticationType!="none" && !UserInput??)>
		@Mapping(source = "dashboarduser.userId", target = "dashboarduserUserId")
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		@Mapping(source = "dashboarduser.user[=key?cap_first]", target = "dashboarduserUser[=key?cap_first]")<#sep>,
		</#list>
		</#if>
	})
	GetDashboardOutput dashboardToGetDashboardOutput(Dashboard dashboard, Dashboarduser dashboarduser);

}
