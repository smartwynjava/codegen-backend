package [=PackageName].domain.extended<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case];

import org.springframework.stereotype.Repository;
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].I[=ClassName]Repository;
<#if History>
import org.javers.spring.annotation.JaversSpringDataAuditable;

@JaversSpringDataAuditable
</#if>
@Repository("[=ClassName?uncap_first]RepositoryExtended")
public interface I[=ClassName]RepositoryExtended extends I[=ClassName]Repository {

	//Add your custom code here
}
