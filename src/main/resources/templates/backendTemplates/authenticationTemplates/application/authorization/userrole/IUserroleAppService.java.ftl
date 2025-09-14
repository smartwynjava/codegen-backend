package [=PackageName].application.authorization.[=AuthenticationTable?lower_case]role;

import java.util.List;
import javax.validation.constraints.Positive;
import [=PackageName].domain.model.[=AuthenticationTable]roleId;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case]role.dto.*;
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.model.[=AuthenticationTable]Id;
</#if>
import [=PackageName].domain.model.RoleEntity;
import [=PackageName].domain.model.Q[=AuthenticationTable]roleEntity;
import [=PackageName].domain.model.[=AuthenticationTable]Entity;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import com.querydsl.core.BooleanBuilder;

import java.util.List;
import java.util.Map;

@Service("[=AuthenticationTable?uncap_first]roleAppService")
public interface I[=AuthenticationTable]roleAppService {

	public Create[=AuthenticationTable]roleOutput create(Create[=AuthenticationTable]roleInput [=AuthenticationTable?uncap_first]role);

    public boolean checkIfRoleAlreadyAssigned([=AuthenticationTable]Entity foundUser,RoleEntity foundRole);
    
    public void delete([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId);

    public Update[=AuthenticationTable]roleOutput update([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId, Update[=AuthenticationTable]roleInput input);

    public Find[=AuthenticationTable]roleByIdOutput findById([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId);

    public List<Find[=AuthenticationTable]roleByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception;

    public Get[=AuthenticationTable]Output get[=AuthenticationTable]([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId);
    
    //Role
    public GetRoleOutput getRole([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId);
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;
    
    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchKeyValuePair(Q[=AuthenticationTable]roleEntity [=AuthenticationTable?uncap_first]role, Map<String,SearchFields> map,Map<String,String> joinColumns);
    
    public [=AuthenticationTable]roleId parse[=AuthenticationTable]roleKey(String keysString);
}
