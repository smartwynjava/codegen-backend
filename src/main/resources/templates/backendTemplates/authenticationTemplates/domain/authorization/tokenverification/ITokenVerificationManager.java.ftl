package [=PackageName].domain.core.authorization.tokenverification;

import [=PackageName].domain.core.authorization.tokenverification.Tokenverification;
import java.math.BigDecimal;
import java.time.*;

public interface ITokenVerificationManager {

	Tokenverification save(Tokenverification entity);
	
	void delete(Tokenverification entity);
	 
	Tokenverification findByTokenAndType(String token, String tokenType);
	 
	Tokenverification findBy[=AuthenticationTable]IdAndType(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>[=value?cap_first] [=key?uncap_first],<#else>[=value?cap_first] [=key?uncap_first]</#if></#list></#if>, String tokenType);
}
