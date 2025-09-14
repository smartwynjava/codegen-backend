package [=PackageName].application.authorization.rolepermission;

import java.util.List;

import [=PackageName].domain.model.RolepermissionId;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import [=PackageName].application.authorization.rolepermission.dto.*;
import [=PackageName].domain.model.QRolepermissionEntity;
import [=PackageName].domain.model.PermissionEntity;
import [=PackageName].domain.model.RoleEntity;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import com.querydsl.core.BooleanBuilder;

import java.util.List;
import java.util.Map;

@Service("rolepermissionAppService")
public interface IRolepermissionAppService {

	public CreateRolepermissionOutput create(CreateRolepermissionInput rolepermission);

	public boolean checkIfPermissionAlreadyAssigned(RoleEntity foundRole,PermissionEntity foundPermission);
	
    public void delete(RolepermissionId rolepermissionId);

    public UpdateRolepermissionOutput update(RolepermissionId rolepermissionId , UpdateRolepermissionInput input);
    
    <#if AuthenticationType == "database" || AuthenticationType == "ldap">
	public void deleteUserTokens(Long roleId);
	</#if>

    public FindRolepermissionByIdOutput findById(RolepermissionId rolepermissionId);

    public List<FindRolepermissionByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception;

    public GetPermissionOutput getPermission(RolepermissionId rolepermissionId);
    
    //Role
    public GetRoleOutput getRole(RolepermissionId rolepermissionId);
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;
    
    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchKeyValuePair(QRolepermissionEntity rolepermission, Map<String,SearchFields> map,Map<String,String> joinColumns);
    
    public RolepermissionId parseRolepermissionKey(String keysString);
}
