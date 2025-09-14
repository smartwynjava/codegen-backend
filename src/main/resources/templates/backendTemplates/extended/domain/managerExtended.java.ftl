package [=PackageName].domain.extended<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case];

import org.springframework.stereotype.Component;
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].[=ClassName]Manager;
<#assign aList = []/>
<#list Relationship as relationKey,relationValue>
<#if !(ClassName == AuthenticationTable && (relationValue.eName?lower_case == "dashboard" || relationValue.eName ?lower_case== "dashboardversion" || relationValue.eName?lower_case == "report" || relationValue.eName?lower_case == "reportversion" || relationValue.eName?lower_case == "tokenverification" || relationValue.eName == AuthenticationTable + "preference"))>
<#if ClassName != relationValue.eName>
<#if !aList?seq_contains(relationValue.eName)>
import [=PackageName].domain.extended<#if AuthenticationType != "none"  && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role")>.authorization</#if>.[=relationValue.eName?lower_case].I[=relationValue.eName]RepositoryExtended;
<#assign aList = aList + [relationValue.eName]/>
</#if>
</#if>
</#if>
</#list>

@Component("[=ClassName?uncap_first]ManagerExtended")
public class [=ClassName]ManagerExtended extends [=ClassName]Manager implements I[=ClassName]ManagerExtended {

	public [=ClassName]ManagerExtended(I[=ClassName]RepositoryExtended [=ClassName?uncap_first]RepositoryExtended<#assign fList = []/><#list Relationship as relationKey,relationValue><#if !(ClassName == AuthenticationTable && (relationValue.eName?lower_case == "dashboard" || relationValue.eName?lower_case == "dashboardversion" || relationValue.eName?lower_case == "report" || relationValue.eName?lower_case == "reportversion" || relationValue.eName?lower_case == "tokenverification" || relationValue.eName == AuthenticationTable + "preference"))><#if !fList?seq_contains(relationValue.eName)><#if ClassName != relationValue.eName>, I[=relationValue.eName]RepositoryExtended  [=relationValue.eName?uncap_first]RepositoryExtended<#assign fList = fList + [relationValue.eName]/></#if></#if></#if></#list>) {
		super([=ClassName?uncap_first]RepositoryExtended<#assign gList = []/><#list Relationship as relationKey,relationValue><#if !(ClassName == AuthenticationTable && (relationValue.eName?lower_case == "dashboard" || relationValue.eName?lower_case == "dashboardversion" || relationValue.eName?lower_case == "report" || relationValue.eName?lower_case == "reportversion" || relationValue.eName?lower_case == "tokenverification" || relationValue.eName == AuthenticationTable + "preference"))><#if !gList?seq_contains(relationValue.eName)><#if ClassName != relationValue.eName>, [=relationValue.eName?uncap_first]RepositoryExtended<#assign gList = gList + [relationValue.eName]/></#if></#if></#if></#list>);
	}

	//Add your custom code here
}
