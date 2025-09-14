package [=PackageName].restcontrollers.extended;

import org.springframework.web.bind.annotation.*;
import [=PackageName].restcontrollers.core.[=ClassName]Controller;
import [=PackageName].application.extended<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].I[=ClassName]AppServiceExtended;

<#assign pList = []/>
<#list Relationship as relationKey,relationValue>
<#if !(ClassName == AuthenticationTable && (relationValue.eName?lower_case == "dashboard" || relationValue.eName?lower_case == "dashboardversion" || relationValue.eName?lower_case == "report" || relationValue.eName?lower_case == "reportversion" || relationValue.eName?lower_case == "tokenverification" || relationValue.eName?lower_case == "jwtentity" || relationValue.eName == AuthenticationTable+"preference"))>
<#if !pList?seq_contains(relationValue.eName)>
<#if !BackendExcludedEntityList?seq_contains(relationValue.eName)>
<#if ClassName != relationValue.eName && relationValue.eName !="OneToMany">
import [=PackageName].application.extended<#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == AuthenticationTable+"preference" || relationValue.eName == "Tokenverification")>.authorization</#if>.[=relationValue.eName?lower_case].I[=relationValue.eName]AppServiceExtended;
<#assign pList = pList + [relationValue.eName]/>
</#if>
</#if>
</#if>
</#if>
</#list>
<#if AuthenticationType != "none" && (AuthenticationType == "database" || AuthenticationType == "ldap")>
<#if ClassName == AuthenticationTable>
<#if AuthenticationType == "database">
import org.springframework.security.crypto.password.PasswordEncoder;
</#if>
</#if>
<#if ClassName == AuthenticationTable || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+ "permission">
<#if AuthenticationType != "oidc">
import [=PackageName].security.JWTAppService;
</#if>
</#if>
</#if>
import org.springframework.core.env.Environment;
import [=CommonModulePackage].logging.LoggingHelper;

@RestController
@RequestMapping("/[=ApiPath]/extended")
public class [=ClassName]ControllerExtended extends [=ClassName]Controller {

		public [=ClassName]ControllerExtended(I[=ClassName]AppServiceExtended [=ClassName?uncap_first]AppServiceExtended,<#assign aList = []/><#list Relationship as relationKey,relationValue><#if !(ClassName == AuthenticationTable && (relationValue.eName?lower_case == "dashboard" || relationValue.eName?lower_case == "dashboardversion" || relationValue.eName?lower_case == "report" || relationValue.eName?lower_case == "reportversion" || relationValue.eName?lower_case == "tokenverification" || relationValue.eName?lower_case == "jwtentity" || relationValue.eName == AuthenticationTable+"preference"))><#if !BackendExcludedEntityList?seq_contains(relationValue.eName)><#if !aList?seq_contains(relationValue.eName)><#if ClassName != relationValue.eName && relationValue.eName !="OneToMany"> I[=relationValue.eName]AppServiceExtended [=relationValue.eName?uncap_first]AppServiceExtended,</#if><#assign aList = aList + [relationValue.eName]/></#if></#if></#if></#list>
	    <#if AuthenticationType != "none" &&  (AuthenticationType == "database" || AuthenticationType == "ldap")><#if ClassName == AuthenticationTable><#if AuthenticationType == "database">PasswordEncoder pEncoder,</#if></#if><#if ClassName == AuthenticationTable || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+ "permission" ><#if !(AuthenticationType == "ldap" && (ClassName == AuthenticationTable || (!IsUsers && ClassName == AuthenticationTable+"role")))><#if AuthenticationType != "oidc">JWTAppService jwtAppService,</#if></#if></#if></#if> LoggingHelper helper, Environment env) {
		super(
		[=ClassName?uncap_first]AppServiceExtended,
		<#assign kList = []/>
		<#list Relationship as relationKey,relationValue>
		<#if !(ClassName == AuthenticationTable && (relationValue.eName?lower_case == "dashboard" || relationValue.eName?lower_case == "dashboardversion" || relationValue.eName?lower_case == "report" || relationValue.eName?lower_case == "reportversion" || relationValue.eName?lower_case == "tokenverification" || relationValue.eName?lower_case == "jwtentity" || relationValue.eName == AuthenticationTable+"preference"))>
		
		<#if !kList?seq_contains(relationValue.eName)>
		<#if !BackendExcludedEntityList?seq_contains(relationValue.eName)>
    	<#if ClassName != relationValue.eName && relationValue.eName !="OneToMany">
    	[=relationValue.eName?uncap_first]AppServiceExtended,
    	<#assign kList = kList + [relationValue.eName]/>
        </#if>
        </#if>
    	</#if>
    	</#if>
    	</#list>
		<#if AuthenticationType != "none" && (AuthenticationType == "database" || AuthenticationType == "ldap") >
		<#if ClassName == AuthenticationTable>
		<#if AuthenticationType == "database">
	    pEncoder,
	    </#if>
    	</#if>
    	<#if ClassName == AuthenticationTable || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+ "permission" >
		<#if !(AuthenticationType == "ldap" && (ClassName == AuthenticationTable || (!IsUsers && ClassName == AuthenticationTable+"role")))>
		<#if AuthenticationType != "oidc">
	    jwtAppService,
	    </#if>
		</#if>
	    </#if>
    	</#if>
		helper, env);
	}

	//Add your custom code here

}
