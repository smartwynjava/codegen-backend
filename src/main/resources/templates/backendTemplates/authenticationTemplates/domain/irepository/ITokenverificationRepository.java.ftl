package [=PackageName].domain.core.authorization.tokenverification;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;
import java.math.BigDecimal;
import java.time.*;
import [=PackageName].domain.core.authorization.tokenverification.Tokenverification;
import [=PackageName].domain.core.authorization.tokenverification.TokenverificationId;


@Repository
public interface ITokenverificationRepository extends JpaRepository<Tokenverification, TokenverificationId>,QuerydslPredicateExecutor<Tokenverification> {

	Tokenverification findByTokenAndTokenType(String token, String tokenType);
	 
	Tokenverification findBy<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable][=key?cap_first]<#sep>And</#list></#if>AndTokenType(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value?cap_first] [=key?uncap_first] <#sep>,</#list></#if>,String tokenType);
}
