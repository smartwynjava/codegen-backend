package [=PackageName].application.authorization.[=AuthenticationTable?lower_case]permission;

import java.util.List;

import javax.validation.constraints.Positive;
import [=PackageName].domain.model.[=AuthenticationTable]permissionId;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case]permission.dto.*;
import [=PackageName].domain.model.Q[=AuthenticationTable]permissionEntity;
import [=PackageName].domain.model.[=AuthenticationTable]Entity;
import [=PackageName].domain.model.PermissionEntity;
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.model.[=AuthenticationTable]Id;
</#if>
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import com.querydsl.core.BooleanBuilder;

import java.util.List;
import java.util.Map;

@Service("[=AuthenticationTable?uncap_first]permissionAppService")
public interface I[=AuthenticationTable]permissionAppService {

	public Create[=AuthenticationTable]permissionOutput create(Create[=AuthenticationTable]permissionInput [=AuthenticationTable?uncap_first]permission);
    
    public boolean checkIfPermissionAlreadyAssigned([=AuthenticationTable]Entity found[=AuthenticationTable],PermissionEntity foundPermission);
    
    public void delete([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId);

    public Update[=AuthenticationTable]permissionOutput update([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId , Update[=AuthenticationTable]permissionInput input);

    public Find[=AuthenticationTable]permissionByIdOutput findById([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId);

    public List<Find[=AuthenticationTable]permissionByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception;
	
    public Get[=AuthenticationTable]Output get[=AuthenticationTable]([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId);
    
    //Permission
    public GetPermissionOutput getPermission([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId);

    public BooleanBuilder search(SearchCriteria search) throws Exception;
    
    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchKeyValuePair(Q[=AuthenticationTable]permissionEntity [=AuthenticationTable?uncap_first]permission, Map<String,SearchFields> map,Map<String,String> joinColumns);
    
    public [=AuthenticationTable]permissionId parse[=AuthenticationTable]permissionKey(String keysString);
}
