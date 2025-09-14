package [=PackageName].application.authorization.rolepermission;

import [=PackageName].application.authorization.rolepermission.dto.*;
import [=PackageName].domain.authorization.rolepermission.IRolepermissionManager;
import [=PackageName].domain.model.QRolepermissionEntity;
import [=PackageName].domain.model.RolepermissionEntity;
import [=PackageName].domain.model.RolepermissionId;
import [=PackageName].domain.authorization.permission.IPermissionManager;
import [=PackageName].domain.model.PermissionEntity;
import [=PackageName].domain.authorization.role.IRoleManager;
import [=PackageName].domain.model.RoleEntity;
import [=CommonModulePackage].search.*;
import [=CommonModulePackage].logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;
<#if AuthenticationType == "database" || UserOnly>
import [=PackageName].domain.model.[=AuthenticationTable]roleEntity;
<#if AuthenticationType != "oidc">
import [=PackageName].security.JWTAppService;
</#if>
</#if>
import java.util.Set;
import java.util.Map;
import java.util.List;
import java.util.HashMap;
import java.util.Iterator;
import java.util.ArrayList;

import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.data.domain.Page; 
import org.springframework.data.domain.Pageable; 
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service("rolepermissionAppService")
public class RolepermissionAppService implements IRolepermissionAppService {

    static final int case1=1;
	static final int case2=2;
	static final int case3=3;
	
	@Autowired
	@Qualifier("rolepermissionManager")
	private IRolepermissionManager _rolepermissionManager;
  
    @Autowired
    @Qualifier("permissionManager")
	private IPermissionManager _permissionManager;
    
    @Autowired
    @Qualifier("roleManager")
	private IRoleManager _roleManager;
    
	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	@Qualifier("IRolepermissionMapperImpl")
	private IRolepermissionMapper mapper;
	
	<#if AuthenticationType == "database" || (UserOnly && AuthenticationType == "ldap")>
	@Autowired
 	private JWTAppService _jwtAppService;
    </#if>
    
    @Transactional(propagation = Propagation.REQUIRED)
	public CreateRolepermissionOutput create(CreateRolepermissionInput input) {

		RolepermissionEntity rolepermission = mapper.createRolepermissionInputToRolepermissionEntity(input);
		if(input.getPermissionId()!=null && input.getRoleId()!=null){
			PermissionEntity foundPermission = _permissionManager.findById(input.getPermissionId());
			RoleEntity foundRole = _roleManager.findById(input.getRoleId());
			
			if(foundPermission!=null && foundRole!=null) {
				if(!checkIfPermissionAlreadyAssigned(foundRole, foundPermission))
				{
					foundRole.addRolepermissions(rolepermission);
				    foundPermission.addRolepermissions(rolepermission);
					
					return mapper.roleAndPermissionEntityToCreateRolepermissionOutput(foundRole, foundPermission);
				}
			}
		}
		
		return null;
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateRolepermissionOutput update(RolepermissionId rolepermissionId , UpdateRolepermissionInput input) {

		RolepermissionEntity rolepermission = mapper.updateRolepermissionInputToRolepermissionEntity(input);
		
		if(input.getPermissionId()!=null && input.getRoleId()!=null) {
			PermissionEntity foundPermission = _permissionManager.findById(input.getPermissionId());
			RoleEntity foundRole = _roleManager.findById(input.getRoleId());

			if(foundPermission!=null && foundRole!=null) {
				if(checkIfPermissionAlreadyAssigned(foundRole, foundPermission))
				{
					rolepermission.setPermission(foundPermission);
					rolepermission.setRole(foundRole);
					
					RolepermissionEntity updatedRolepermission = _rolepermissionManager.update(rolepermission);
					return mapper.rolepermissionEntityToUpdateRolepermissionOutput(updatedRolepermission);
				}
			}
		}
		
		return null;
	}
	
	public boolean checkIfPermissionAlreadyAssigned(RoleEntity foundRole,PermissionEntity foundPermission)
	{
		Set<RolepermissionEntity> rolePermission = foundRole.getRolepermissionsSet();
		 
		Iterator pIterator = rolePermission.iterator();
			while (pIterator.hasNext()) { 
				RolepermissionEntity pe = (RolepermissionEntity) pIterator.next();
				if (pe.getPermission() == foundPermission ) {
					return true;
				}
			}
			
		return false;
	}
	
	<#if AuthenticationType == "database" || AuthenticationType == "ldap">
	public void deleteUserTokens(Long roleId)
    {
    	RoleEntity role =  _roleManager.findById(roleId);
		Set<[=AuthenticationTable]roleEntity> userRole = role.get[=AuthenticationTable]rolesSet();
		for ([=AuthenticationTable]roleEntity ur : userRole)
		{
			if(ur.get[=AuthenticationTable]() != null)
				_jwtAppService.deleteAllUserTokens(ur.get[=AuthenticationTable]().get<#if AuthenticationFields??>[=AuthenticationFields.UserName.fieldName?cap_first]<#else>UserName</#if>()); 
		}
    }
    
	</#if>
	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(RolepermissionId rolepermissionId ) {

		RolepermissionEntity existing = _rolepermissionManager.findById(rolepermissionId) ; 
		RoleEntity foundRole = _roleManager.findById(rolepermissionId.getRoleId());
		PermissionEntity foundPermission = _permissionManager.findById(rolepermissionId.getPermissionId());
		
		foundRole.removeRolepermissions(existing);
		foundPermission.removeRolepermissions(existing);
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindRolepermissionByIdOutput findById(RolepermissionId rolepermissionId) {

		RolepermissionEntity foundRolepermission = _rolepermissionManager.findById(rolepermissionId);
		if (foundRolepermission == null)  
			return null ; 
 	   
 	   FindRolepermissionByIdOutput output=mapper.rolepermissionEntityToFindRolepermissionByIdOutput(foundRolepermission); 
		return output;
	}
	
    //Permission
	// ReST API Call - GET /rolepermission/1/permission
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetPermissionOutput getPermission(RolepermissionId rolepermissionId ) {

		RolepermissionEntity foundRolepermission = _rolepermissionManager.findById(rolepermissionId);
		if (foundRolepermission == null) {
			logHelper.getLogger().error("There does not exist a rolepermission wth a id=%s", rolepermissionId);
			return null;
		}
		PermissionEntity re = _rolepermissionManager.getPermission(rolepermissionId);
		return mapper.permissionEntityToGetPermissionOutput(re, foundRolepermission);
	}
    
    //Role
	// ReST API Call - GET /rolepermission/1/role
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetRoleOutput getRole(RolepermissionId rolepermissionId ) {

		RolepermissionEntity foundRolepermission = _rolepermissionManager.findById(rolepermissionId);
		if (foundRolepermission == null) {
			logHelper.getLogger().error("There does not exist a rolepermission wth a id=%s", rolepermissionId);
			return null;
		}
		RoleEntity re = _rolepermissionManager.getRole(rolepermissionId);
		return mapper.roleEntityToGetRoleOutput(re, foundRolepermission);
	}
    

    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindRolepermissionByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception  {

		Page<RolepermissionEntity> foundRolepermission = _rolepermissionManager.findAll(search(search), pageable);
		List<RolepermissionEntity> rolepermissionList = foundRolepermission.getContent();
		Iterator<RolepermissionEntity> rolepermissionIterator = rolepermissionList.iterator(); 
		List<FindRolepermissionByIdOutput> output = new ArrayList<>();

		while (rolepermissionIterator.hasNext()) {
			output.add(mapper.rolepermissionEntityToFindRolepermissionByIdOutput(rolepermissionIterator.next()));
		}
		return output;
	}
	
	public BooleanBuilder search(SearchCriteria search) throws Exception {

		QRolepermissionEntity rolepermission= QRolepermissionEntity.rolepermissionEntity;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			return searchKeyValuePair(rolepermission, map,search.getJoinColumns());
		}
		return null;
	}

	public void checkProperties(List<String> list) throws Exception  {
		for (int i = 0; i < list.size(); i++) {
		if(!(
		
		 list.get(i).replace("%20","").trim().equals("permission") ||
		 list.get(i).replace("%20","").trim().equals("permissionId") ||
		 list.get(i).replace("%20","").trim().equals("role") ||
		 list.get(i).replace("%20","").trim().equals("name") ||
		 list.get(i).replace("%20","").trim().equals("roleId")
		)) 
		{
		 throw new Exception("Wrong URL Format: Property " + list.get(i) + " not found!" );
		}
		}
	}
	
	public BooleanBuilder searchKeyValuePair(QRolepermissionEntity rolepermission, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();
		
		for (Map.Entry<String, SearchFields> details : map.entrySet()) {
	    
		    if(details.getKey().replace("%20","").trim().equals("permission")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(rolepermission.permission.name.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(rolepermission.permission.name.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(rolepermission.permission.name.ne(details.getValue().getSearchValue()));
			}
		    if(details.getKey().replace("%20","").trim().equals("role")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(rolepermission.role.name.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(rolepermission.role.name.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(rolepermission.role.name.ne(details.getValue().getSearchValue()));
			}
		}

		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
        	if(joinCol != null && joinCol.getKey().equals("permissionId")) {
		    builder.and(rolepermission.permission.id.eq(Long.parseLong(joinCol.getValue())));
			}
			if(joinCol != null && joinCol.getKey().equals("displayName")) {
		    builder.and(rolepermission.permission.displayName.eq(joinCol.getValue()));
			}
        }
        
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
        	if(joinCol != null && joinCol.getKey().equals("roleId")) {
		    builder.and(rolepermission.role.id.eq(Long.parseLong(joinCol.getValue())));
			}
			if(joinCol != null && joinCol.getKey().equals("displayName")) {
		    builder.and(rolepermission.role.displayName.eq(joinCol.getValue()));
			}
        }
		return builder;
	}
	
	public RolepermissionId parseRolepermissionKey(String keysString) {
		
		String[] keyEntries = keysString.split(",");
		RolepermissionId rolepermissionId = new RolepermissionId();
		
		Map<String,String> keyMap = new HashMap<String,String>();
		if(keyEntries.length > 1) {
			for(String keyEntry: keyEntries)
			{
				String[] keyEntryArr = keyEntry.split("=");
				if(keyEntryArr.length > 1) {
					keyMap.put(keyEntryArr[0], keyEntryArr[1]);					
				}
				else {
					return null;
				}
			}
		}
		else {
			return null;
		}
		
		rolepermissionId.setPermissionId(Long.valueOf(keyMap.get("permissionId")));
		rolepermissionId.setRoleId(Long.valueOf(keyMap.get("roleId")));
		return rolepermissionId;
	}	
	
}


