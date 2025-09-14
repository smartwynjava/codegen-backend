package [=PackageName].domain.core.authorization.tokenverification;

import org.springframework.stereotype.Component;
import java.math.BigDecimal;
import java.time.*;
import lombok.NonNull;
import lombok.RequiredArgsConstructor;
import [=PackageName].domain.core.authorization.tokenverification.Tokenverification;
import [=PackageName].domain.core.authorization.tokenverification.ITokenverificationRepository;

@Component
@RequiredArgsConstructor
public class TokenVerificationManager implements ITokenVerificationManager {

	@NonNull private final ITokenverificationRepository _tokenRepository;
	
	public Tokenverification findByTokenAndType(String token, String tokenType) {
		return  _tokenRepository.findByTokenAndTokenType(token, tokenType);
	}
	
	public Tokenverification save(Tokenverification entity) {
		return  _tokenRepository.save(entity);
	}
	
	public Tokenverification findBy[=AuthenticationTable]IdAndType(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>[=value?cap_first] [=key?uncap_first],<#else>[=value?cap_first] [=key?uncap_first]</#if></#list></#if>, String tokenType) {

		return  _tokenRepository.findBy<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable][=key?cap_first]<#sep>And</#list></#if>AndTokenType(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>[=key?uncap_first],<#else>[=key?uncap_first]</#if></#list></#if>, tokenType);
	}
	
	public void delete(Tokenverification entity) {
		 _tokenRepository.delete(entity);
	}
	
}
