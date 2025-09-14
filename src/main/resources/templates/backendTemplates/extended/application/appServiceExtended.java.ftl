package [=PackageName].application.extended<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case];

import org.springframework.stereotype.Service;
import [=PackageName].application.core<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].[=ClassName]AppService;

import [=PackageName].domain.extended<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+"preference" || ClassName == "Tokenverification")>.authorization</#if>.[=ClassName?lower_case].I[=ClassName]RepositoryExtended;
<#assign vList = []/>
<#list Relationship as relationKey,relationValue>
<#if relationValue.relation == "OneToOne" || relationValue.relation == "ManyToOne">
<#if !vList?seq_contains(relationValue.eName)>
import [=PackageName].domain.<#if ClassName == AuthenticationTable && relationValue.eName== AuthenticationTable+"preference">core<#else>extended</#if><#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == AuthenticationTable+"preference" || relationValue.eName == "Tokenverification")>.authorization</#if>.[=relationValue.eName?lower_case].<#if ClassName == AuthenticationTable && relationValue.eName== AuthenticationTable+"preference">I[=relationValue.eName]Repository<#else>I[=relationValue.eName]RepositoryExtended</#if>;
<#assign vList = vList + [relationValue.eName]/>
</#if>
</#if>
</#list>
<#if ProcessManagement && (ClassName == AuthenticationTable || ClassName == AuthenticationTable + "permission" || ClassName == AuthenticationTable + "role")>
import [=PackageName].application.processmanagement.ActIdUserMapper;
import [=PackageName].application.processmanagement.FlowableIdentityService;
</#if>
<#if ClassName == "Rolepermission" && (AuthenticationType == "database" || UserOnly)>
import [=PackageName].domain.extended.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleRepositoryExtended;
<#if AuthenticationType != "oidc">
import [=PackageName].security.JWTAppService;
</#if>
</#if>
<#if AuthenticationType != "none" && ClassName == AuthenticationTable>
<#if ReportingModule>
<#if IncludeSharing>
import [=PackageName].addons.reporting.domain.dashboarduser.IDashboarduserRepository;
import [=PackageName].addons.reporting.domain.reportuser.IReportuserRepository;
</#if>
import [=PackageName].addons.reporting.domain.dashboardversion.*;
import [=PackageName].addons.reporting.domain.dashboardversionreport.*;
import [=PackageName].addons.reporting.domain.reportversion.*;
</#if>
</#if>
import [=CommonModulePackage].logging.LoggingHelper;

@Service("[=ClassName?uncap_first]AppServiceExtended")
public class [=ClassName]AppServiceExtended extends [=ClassName]AppService implements I[=ClassName]AppServiceExtended {

	public [=ClassName]AppServiceExtended(<#if ClassName == "Rolepermission" && (AuthenticationType == "database" || (UserOnly && AuthenticationType == "ldap"))>JWTAppService jwtAppService,I[=AuthenticationTable]roleRepositoryExtended [=AuthenticationTable?uncap_first]roleRepositoryExtended,</#if><#if AuthenticationType != "none" && ClassName == AuthenticationTable><#if ReportingModule><#if IncludeSharing>IDashboarduserRepository dashboarduserRepository,IReportuserRepository reportuserRepository,</#if>IDashboardversionRepository dashboardversionRepository,IReportversionRepository reportversionRepository,IDashboardversionreportRepository reportDashboardRepository,</#if></#if>I[=ClassName]RepositoryExtended [=ClassName?uncap_first]RepositoryExtended,<#if AuthenticationType != "none"  && ClassName == AuthenticationTable><#if ProcessManagement>ActIdUserMapper actIdUserMapper,FlowableIdentityService idmIdentityService,</#if></#if>
				<#assign mList = []/><#list Relationship as relationKey,relationValue><#if !mList?seq_contains(relationValue.eName)><#if ClassName != relationValue.eName && relationValue.relation !="OneToMany"><#if ClassName == AuthenticationTable && relationValue.eName== AuthenticationTable+"preference">I[=relationValue.eName]Repository [=relationValue.eName?uncap_first]Repository,<#else>I[=relationValue.eName]RepositoryExtended [=relationValue.eName?uncap_first]RepositoryExtended,</#if><#assign mList = mList + [relationValue.eName]/></#if></#if></#list>I[=ClassName]MapperExtended mapper,LoggingHelper logHelper) {

		super(<#if ClassName == "Rolepermission" && (AuthenticationType == "database" || (UserOnly && AuthenticationType == "ldap"))>jwtAppService, [=AuthenticationTable?uncap_first]roleRepositoryExtended,</#if><#if AuthenticationType != "none" && ClassName == AuthenticationTable><#if ReportingModule><#if IncludeSharing>dashboarduserRepository,reportuserRepository,</#if>dashboardversionRepository,reportversionRepository,reportDashboardRepository,</#if></#if>[=ClassName?uncap_first]RepositoryExtended,<#if AuthenticationType != "none"  && ClassName == AuthenticationTable><#if ProcessManagement>actIdUserMapper,idmIdentityService,</#if></#if>
		<#assign mList = []/><#list Relationship as relationKey,relationValue><#if !mList?seq_contains(relationValue.eName)><#if ClassName != relationValue.eName && relationValue.relation !="OneToMany"><#if ClassName == AuthenticationTable && relationValue.eName== AuthenticationTable+"preference">[=relationValue.eName?uncap_first]Repository,<#else>[=relationValue.eName?uncap_first]RepositoryExtended,</#if><#assign mList = mList + [relationValue.eName]/></#if></#if></#list>mapper,logHelper);

	}

 	//Add your custom code here
 
}
