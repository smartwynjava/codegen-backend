package [=PackageName].application.core.authorization.tokenverification;

import [=PackageName].domain.core.authorization.tokenverification.Tokenverification;
<#if AuthenticationType!="none" && UserInput??>
<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=IdClass];
</#if>
</#if>

public interface ITokenVerificationAppService {
	
	Tokenverification findByTokenAndType(String token, String type);

	Tokenverification generateToken(String type,<#if (AuthenticationType!="none" && !UserInput??)> Long userId <#else><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=IdClass?uncap_first]</#if></#if>);

	Tokenverification findBy[=AuthenticationTable]IdAndType(<#if (AuthenticationType!="none" && !UserInput??)> Long userId <#else><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=IdClass?uncap_first]</#if></#if>, String type);

	void deleteToken(Tokenverification entity);

}
