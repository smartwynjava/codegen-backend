package [=PackageName].application.core.authorization.tokenverification;

import java.util.Date;
import java.util.UUID;

import lombok.NonNull;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

<#if AuthenticationType!="none" && UserInput??>
<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=IdClass];
</#if>
</#if>
import [=PackageName].domain.core.authorization.tokenverification.ITokenverificationRepository;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]Repository;
import [=PackageName].domain.core.authorization.tokenverification.Tokenverification;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import javax.persistence.EntityNotFoundException;

@Service
@RequiredArgsConstructor
public class TokenVerificationAppService implements ITokenVerificationAppService {

	@NonNull private final ITokenverificationRepository _tokenRepository;

	@Qualifier("[=AuthenticationTable?uncap_first]Repository")
	@NonNull private final I[=AuthenticationTable]Repository _[=AuthenticationTable?lower_case]Repository;
	
	public static final long PASSWORD_TOKEN_EXPIRATION_TIME = 3_600_000; // 1 hour
	public static final long ACCOUNT_VERIFICATION_TOKEN_EXPIRATION_TIME = 86_400_000;


	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Tokenverification findByTokenAndType(String token, String type) {

		Tokenverification foundToken = _tokenRepository.findByTokenAndTokenType(token, type);

		return  foundToken;
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Tokenverification findBy[=AuthenticationTable]IdAndType(<#if (AuthenticationType!="none" && !UserInput??)> Long userId <#else><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=IdClass?uncap_first]</#if></#if>, String type) {

		Tokenverification foundToken = _tokenRepository.findBy<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?cap_first][=key?cap_first]And<#else>[=AuthenticationTable?cap_first][=key?cap_first]</#if></#list></#if>AndTokenType(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)><#list PrimaryKeys as key,value><#if key_has_next>[=IdClass?uncap_first].get[=key?cap_first](), <#else>[=IdClass?uncap_first].get[=key?cap_first]()</#if></#list><#else><#list PrimaryKeys as key,value>[=IdClass?uncap_first]</#list></#if></#if>, type);

		return  foundToken;
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Tokenverification generateToken(String type, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#else><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=IdClass?uncap_first]</#if></#if>)
	{
		[=AuthenticationTable] [=AuthenticationTable?lower_case] = _[=AuthenticationTable?lower_case]Repository.findById(<#if (AuthenticationType!="none" && !UserInput??)>userId<#else>[=IdClass?uncap_first]</#if>).orElseThrow(() -> new EntityNotFoundException("[=AuthenticationTable] not found"));
		Tokenverification entity = _tokenRepository.findBy<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?cap_first][=key?cap_first]And<#else>[=AuthenticationTable?cap_first][=key?cap_first]</#if></#list></#if>AndTokenType(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)><#list AuthPrimaryKeys as key,value><#if key_has_next>[=IdClass?uncap_first].get[=key?cap_first](),<#else>[=AuthenticationTable?uncap_first]Id.get[=key?cap_first]()</#if></#list><#else>[=IdClass?uncap_first]</#if></#if>, type);
		if(entity == null) {
			entity = new Tokenverification();	
		}
		entity.setTokenType(type); 
		entity.setToken(UUID.randomUUID().toString());
		if(type.equalsIgnoreCase("password")) {
		entity.setExpirationTime(new Date(System.currentTimeMillis() + PASSWORD_TOKEN_EXPIRATION_TIME));
		}
		else if (type.equalsIgnoreCase("registration")) {
			entity.setExpirationTime(new Date(System.currentTimeMillis() + ACCOUNT_VERIFICATION_TOKEN_EXPIRATION_TIME));
		}
		<#if (AuthenticationType!="none" && !UserInput??)>
		entity.setUserId(user.getId());
		<#elseif AuthenticationType!="none" && UserInput??>
  		<#if PrimaryKeys??>
  		<#list PrimaryKeys as key,value>
   		entity.set[=AuthenticationTable?cap_first][=key?cap_first]([=AuthenticationTable?lower_case].get[=key?cap_first]());
  		</#list>
  		</#if>
  		</#if>
		entity.set[=AuthenticationTable]([=AuthenticationTable?lower_case]);
		
		return _tokenRepository.save(entity);
		
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public void deleteToken(Tokenverification entity)
	{
         _tokenRepository.delete(entity);
	}
}
