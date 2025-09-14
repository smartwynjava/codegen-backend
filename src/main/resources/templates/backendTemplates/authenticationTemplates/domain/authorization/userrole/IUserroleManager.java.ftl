package [=PackageName].domain.authorization.[=AuthenticationTable?lower_case]role;

import com.querydsl.core.types.Predicate;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;
import javax.validation.constraints.Positive;
import [=PackageName].domain.model.[=AuthenticationTable]roleEntity;
import [=PackageName].domain.model.[=AuthenticationTable]roleId;
import [=PackageName].domain.model.[=AuthenticationTable]Entity;
import [=PackageName].domain.model.RoleEntity;
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.model.[=AuthenticationTable]Id;
</#if>
import java.util.List;

@Component("[=AuthenticationTable?uncap_first]roleManager")
public interface I[=AuthenticationTable]roleManager {

    public [=AuthenticationTable]roleEntity create([=AuthenticationTable]roleEntity [=AuthenticationTable?uncap_first]role);

    public void delete([=AuthenticationTable]roleEntity [=AuthenticationTable?uncap_first]role);

    public [=AuthenticationTable]roleEntity update([=AuthenticationTable]roleEntity [=AuthenticationTable?uncap_first]role);

    public List<[=AuthenticationTable]roleEntity> findByRoleId(Long roleId);
    
    <#if (AuthenticationType!="none" && !UserInput??)>
	public List<[=AuthenticationTable]roleEntity> findBy[=AuthenticationTable]Id(Long [=AuthenticationTable?uncap_first]Id);
	
	<#elseif AuthenticationType!="none" && UserInput??>
	public List<[=AuthenticationTable]roleEntity> findBy[=AuthenticationTable]Id(<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)>[=AuthenticationTable]Id [=AuthenticationTable?uncap_first]Id<#else><#list PrimaryKeys as key,value><#if key_has_next>[=value?cap_first] [=key?uncap_first],<#else>[=value?cap_first] [=key?uncap_first]</#if></#list></#if>);
	
	</#if>
    public [=AuthenticationTable]roleEntity findById([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId);
	
    public Page<[=AuthenticationTable]roleEntity> findAll(Predicate predicate, Pageable pageable);
   
    public [=AuthenticationTable]Entity get[=AuthenticationTable]([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId);
 
    public RoleEntity getRole([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId);
}
