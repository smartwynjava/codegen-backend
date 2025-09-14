package [=PackageName].application.authorization.role;

import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import [=PackageName].application.authorization.role.dto.*;
import [=PackageName].domain.model.QRoleEntity;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import com.querydsl.core.BooleanBuilder;

import java.util.List;
import java.util.Map;

@Service("roleAppService")
public interface IRoleAppService {
    // CRUD Operations

    public CreateRoleOutput create(CreateRoleInput input);

    public void delete(Long rid);

    public UpdateRoleOutput update(Long roleId, UpdateRoleInput input);

    public FindRoleByIdOutput findById(Long rid);
    
    public FindRoleByNameOutput findByRoleName(String roleName);

    public List<FindRoleByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception;
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;
    
    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchKeyValuePair(QRoleEntity role, Map<String,SearchFields> map,Map<String,String> joinColumns);
    
    public Map<String,String> parseRolepermissionsJoinColumn(String keysString);
    
    public Map<String,String> parse[=AuthenticationTable]rolesJoinColumn(String keysString);

}
