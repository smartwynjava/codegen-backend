package [=PackageName].application.authorization.permission;

import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import [=PackageName].application.authorization.permission.dto.*;
import [=PackageName].domain.model.QPermissionEntity;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import com.querydsl.core.BooleanBuilder;

import java.util.List;
import java.util.Map;

@Service("permissionAppService")
public interface IPermissionAppService {
    // CRUD Operations
    public CreatePermissionOutput create(CreatePermissionInput input);

    public void delete(Long pid);

    public UpdatePermissionOutput update(Long permissionId, UpdatePermissionInput input);

    public FindPermissionByIdOutput findById(Long pid);
    
    public FindPermissionByNameOutput findByPermissionName(String permissionName);

    public List<FindPermissionByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception;
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;
    
    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchKeyValuePair(QPermissionEntity permission, Map<String,SearchFields> map,Map<String,String> joinColumns);
    
    public Map<String,String> parseRolepermissionsJoinColumn(String keysString);
    
    public Map<String,String> parse[=AuthenticationTable]permissionsJoinColumn(String keysString);

}
