package [=PackageName].application.authorization.[=AuthenticationTable?lower_case]role;

import [=PackageName].application.authorization.[=AuthenticationTable?lower_case]role.dto.*;
import [=PackageName].domain.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleManager;
import [=PackageName].domain.model.Q[=AuthenticationTable]roleEntity;
import [=PackageName].domain.model.[=AuthenticationTable]roleEntity;
import [=PackageName].domain.model.[=AuthenticationTable]roleId;
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.model.[=AuthenticationTable]Id;
</#if>
<#if ProcessManagement>
import [=PackageName].application.processmanagement.FlowableIdentityService;
</#if>
import [=PackageName].domain.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]Manager;
import [=PackageName].domain.model.[=AuthenticationTable]Entity;
import [=PackageName].domain.authorization.role.IRoleManager;
import [=PackageName].domain.model.RoleEntity;
import [=CommonModulePackage].search.*;
import [=CommonModulePackage].logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;

import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.data.domain.Page; 
import org.springframework.data.domain.Pageable; 
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.apache.commons.lang3.StringUtils;


@Service("[=AuthenticationTable?uncap_first]roleAppService")
public class [=AuthenticationTable]roleAppService implements I[=AuthenticationTable]roleAppService {

    static final int case1=1;
	static final int case2=2;
	static final int case3=3;
	<#if ProcessManagement>
 	
 	@Autowired
 	private FlowableIdentityService idmIdentityService;
	</#if>
	
	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]roleManager")
	private I[=AuthenticationTable]roleManager _[=AuthenticationTable?uncap_first]roleManager;
	
    @Autowired
    @Qualifier("[=AuthenticationTable?uncap_first]Manager")
	private I[=AuthenticationTable]Manager _[=AuthenticationTable?uncap_first]Manager;
    
    @Autowired
    @Qualifier("roleManager")
	private IRoleManager _roleManager;
    
	@Autowired
	@Qualifier("I[=AuthenticationTable]roleMapperImpl")
	private I[=AuthenticationTable]roleMapper mapper;

	@Autowired
	private LoggingHelper logHelper;

    @Transactional(propagation = Propagation.REQUIRED)
	public Create[=AuthenticationTable]roleOutput create(Create[=AuthenticationTable]roleInput input) {

		[=AuthenticationTable]roleEntity [=AuthenticationTable?uncap_first]role = mapper.create[=AuthenticationTable]roleInputTo[=AuthenticationTable]roleEntity(input);
	  	if(<#if (AuthenticationType!="none" && !UserInput??)>input.get[=AuthenticationTable]Id()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>input.get[=AuthenticationTable][=key?cap_first]()!=null && <#else>input.get[=AuthenticationTable][=key?cap_first]()!=null</#if></#list></#if> || input.getRoleId()!=null)
	  	{
			[=AuthenticationTable]Entity found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Manager.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.get[=AuthenticationTable]Id()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.get[=AuthenticationTable][=key?cap_first](),<#else>input.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>);
	        RoleEntity foundRole = _roleManager.findById(input.getRoleId());
		
		    if(found[=AuthenticationTable]!=null || foundRole!=null)
		    {			
				if(!checkIfRoleAlreadyAssigned(found[=AuthenticationTable], foundRole))
				{
				    found[=AuthenticationTable].add[=AuthenticationTable]roles([=AuthenticationTable?uncap_first]role);
					foundRole.add[=AuthenticationTable]roles([=AuthenticationTable?uncap_first]role);
					
					<#if ProcessManagement>
 		            <#if AuthenticationType!="none" && UserInput??>
 		            idmIdentityService.addUserGroupMapping(found[=AuthenticationTable].get[=AuthenticationFields.UserName.fieldName?cap_first](), foundRole.getName());
 		            <#else>
 		            idmIdentityService.addUserGroupMapping(found[=AuthenticationTable].getUserName(), foundRole.getName());
 		            </#if>
	 		        </#if>
					
					return mapper.[=AuthenticationTable?uncap_first]AndRoleEntityToCreate[=AuthenticationTable]roleOutput(found[=AuthenticationTable], foundRole);
				}
		     }
		}
		
		return null;
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public Update[=AuthenticationTable]roleOutput update([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId , Update[=AuthenticationTable]roleInput input) {

		[=AuthenticationTable]roleEntity [=AuthenticationTable?uncap_first]role = mapper.update[=AuthenticationTable]roleInputTo[=AuthenticationTable]roleEntity(input);
	  	if(<#if (AuthenticationType!="none" && !UserInput??)>input.get[=AuthenticationTable]Id()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>input.get[=AuthenticationTable][=key?cap_first]()!=null && <#else>input.get[=AuthenticationTable][=key?cap_first]()!=null</#if></#list></#if> || input.getRoleId()!=null)
	  	{
			[=AuthenticationTable]Entity found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Manager.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.get[=AuthenticationTable]Id()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.get[=AuthenticationTable][=key?cap_first](),<#else>input.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>);
	        RoleEntity foundRole = _roleManager.findById(input.getRoleId());
		
		    if(found[=AuthenticationTable]!=null || foundRole!=null)
		    {			
				if(checkIfRoleAlreadyAssigned(found[=AuthenticationTable], foundRole))
				{
					[=AuthenticationTable?uncap_first]role.setRole(foundRole);
					[=AuthenticationTable?uncap_first]role.set[=AuthenticationTable](found[=AuthenticationTable]);
					
					[=AuthenticationTable]roleEntity updated[=AuthenticationTable]role = _[=AuthenticationTable?uncap_first]roleManager.update([=AuthenticationTable?uncap_first]role);
					<#if ProcessManagement>
 					<#if AuthenticationType!="none" && UserInput??>
 					idmIdentityService.updateUserGroupMapping(updated[=AuthenticationTable]role.get[=AuthenticationTable?cap_first]().get[=AuthenticationFields.UserName.fieldName?cap_first](), updated[=AuthenticationTable]role.getRole().getName());
 					<#else>
 					idmIdentityService.updateUserGroupMapping(updated[=AuthenticationTable]role.get[=AuthenticationTable]().getUserName(), updated[=AuthenticationTable]role.getRole().getName());
 					</#if>
	 				</#if>
					return mapper.[=AuthenticationTable?uncap_first]roleEntityToUpdate[=AuthenticationTable]roleOutput(updated[=AuthenticationTable]role);
				}
		     }
		}
		
		return null;
    }
	
	public boolean checkIfRoleAlreadyAssigned([=AuthenticationTable]Entity foundUser,RoleEntity foundRole)
	{
		Set<[=AuthenticationTable]roleEntity> userRole = foundUser.get[=AuthenticationTable]rolesSet();
		 
		Iterator rIterator = userRole.iterator();
			while (rIterator.hasNext()) { 
				[=AuthenticationTable]roleEntity ur = ([=AuthenticationTable]roleEntity) rIterator.next();
				if (ur.getRole() == foundRole) {
					return true;
				}
			}
			
		return false;
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public void delete([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId) {

		[=AuthenticationTable]roleEntity existing = _[=AuthenticationTable?uncap_first]roleManager.findById([=AuthenticationTable?uncap_first]roleId) ; 
		[=AuthenticationTable]Entity [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Manager.findById(<#if (AuthenticationType!="none" && !UserInput??)>userroleId.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?uncap_first]roleId.get[=AuthenticationTable][=key?cap_first](),<#else>[=AuthenticationTable?uncap_first]roleId.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>);
		RoleEntity role = _roleManager.findById([=AuthenticationTable?uncap_first]roleId.getRoleId());
		
		[=AuthenticationTable?uncap_first].remove[=AuthenticationTable]roles(existing);
		role.remove[=AuthenticationTable]roles(existing);
		
		<#if ProcessManagement>
         <#if AuthenticationType!="none" && UserInput??>
 		idmIdentityService.deleteUserGroupMapping([=AuthenticationTable?uncap_first].get[=AuthenticationFields.UserName.fieldName?cap_first](), role.getName());
 		<#else>
 		idmIdentityService.deleteUserGroupMapping([=AuthenticationTable?uncap_first].getUserName(), role.getName());
 		</#if>
	 	</#if>
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Find[=AuthenticationTable]roleByIdOutput findById([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId) {

		[=AuthenticationTable]roleEntity found[=AuthenticationTable]role = _[=AuthenticationTable?uncap_first]roleManager.findById([=AuthenticationTable?uncap_first]roleId);
		if (found[=AuthenticationTable]role == null)  
			return null ; 
 	   
 	    Find[=AuthenticationTable]roleByIdOutput output=mapper.[=AuthenticationTable?uncap_first]roleEntityToFind[=AuthenticationTable]roleByIdOutput(found[=AuthenticationTable]role); 
		return output;
	}
	
    //[=AuthenticationTable]
	// ReST API Call - GET /[=AuthenticationTable?uncap_first]role/1/[=AuthenticationTable?uncap_first]
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Get[=AuthenticationTable]Output get[=AuthenticationTable]([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId) {

		[=AuthenticationTable]roleEntity found[=AuthenticationTable]role = _[=AuthenticationTable?uncap_first]roleManager.findById([=AuthenticationTable?uncap_first]roleId);
		if (found[=AuthenticationTable]role == null) {
			logHelper.getLogger().error("There does not exist a [=AuthenticationTable?uncap_first]role wth a id=%s", [=AuthenticationTable?uncap_first]roleId);
			return null;
		}
		[=AuthenticationTable]Entity re = _[=AuthenticationTable?uncap_first]roleManager.get[=AuthenticationTable]([=AuthenticationTable?uncap_first]roleId);
		return mapper.[=AuthenticationTable?uncap_first]EntityToGet[=AuthenticationTable]Output(re, found[=AuthenticationTable]role);
	}
	
    //Role
	// ReST API Call - GET /[=AuthenticationTable?uncap_first]role/1/role
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetRoleOutput getRole([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId) {

		[=AuthenticationTable]roleEntity found[=AuthenticationTable]role = _[=AuthenticationTable?uncap_first]roleManager.findById([=AuthenticationTable?uncap_first]roleId);
		if (found[=AuthenticationTable]role == null) {
			logHelper.getLogger().error("There does not exist a [=AuthenticationTable?uncap_first]role wth a id=%s", [=AuthenticationTable?uncap_first]roleId);
			return null;
		}
		RoleEntity re = _[=AuthenticationTable?uncap_first]roleManager.getRole([=AuthenticationTable?uncap_first]roleId);
		return mapper.roleEntityToGetRoleOutput(re, found[=AuthenticationTable]role);
	}
	
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<Find[=AuthenticationTable]roleByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception  {

		Page<[=AuthenticationTable]roleEntity> found[=AuthenticationTable]role = _[=AuthenticationTable?uncap_first]roleManager.findAll(search(search), pageable);
		List<[=AuthenticationTable]roleEntity> [=AuthenticationTable?uncap_first]roleList = found[=AuthenticationTable]role.getContent();
		Iterator<[=AuthenticationTable]roleEntity> [=AuthenticationTable?uncap_first]roleIterator = [=AuthenticationTable?uncap_first]roleList.iterator(); 
		List<Find[=AuthenticationTable]roleByIdOutput> output = new ArrayList<>();

		while ([=AuthenticationTable?uncap_first]roleIterator.hasNext()) {
			output.add(mapper.[=AuthenticationTable?uncap_first]roleEntityToFind[=AuthenticationTable]roleByIdOutput([=AuthenticationTable?uncap_first]roleIterator.next()));
		}
		return output;
	}
	
	public BooleanBuilder search(SearchCriteria search) throws Exception {

		Q[=AuthenticationTable]roleEntity [=AuthenticationTable?uncap_first]role= Q[=AuthenticationTable]roleEntity.[=AuthenticationTable?uncap_first]roleEntity;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			return searchKeyValuePair([=AuthenticationTable?uncap_first]role, map,search.getJoinColumns());
		}
		return null;
	}

	public void checkProperties(List<String> list) throws Exception  {
		for (int i = 0; i < list.size(); i++) {
		if(!(<#if (AuthenticationType!="none" && !UserInput??)>
    	list.get(i).replace("%20","").trim().equals("userId")||
    	list.get(i).replace("%20","").trim().equals("userName")||
  		<#elseif AuthenticationType!="none" && UserInput??>
  		<#if PrimaryKeys??>
  		<#list PrimaryKeys as key,value>
   		<#if value?lower_case == "long" || value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "double" || value?lower_case == "boolean" || value?lower_case == "date" || value?lower_case == "string">
   	 	list.get(i).replace("%20","").trim().equals("[=key?uncap_first]")||
  		</#if> 
  		</#list>
  		</#if>
  		<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].fieldName??>
        list.get(i).replace("%20","").trim().equals("[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]")||
        </#if>
  		</#if>
		list.get(i).replace("%20","").trim().equals("role") ||
		list.get(i).replace("%20","").trim().equals("roleId") ||
		list.get(i).replace("%20","").trim().equals("[=AuthenticationTable?uncap_first]"))) 
		{
		 throw new Exception("Wrong URL Format: Property " + list.get(i) + " not found!" );
		}
		}
	}
	
	public BooleanBuilder searchKeyValuePair(Q[=AuthenticationTable]roleEntity [=AuthenticationTable?uncap_first]role, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();
		
		for (Map.Entry<String, SearchFields> details : map.entrySet()) {
          <#if (AuthenticationType!="none" && !UserInput??)>
		     if(details.getKey().replace("%20","").trim().equals("user")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(userrole.user.userName.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(userrole.user.userName.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(userrole.user.userName.ne(details.getValue().getSearchValue()));
			}
		  <#elseif AuthenticationType!="none" && UserInput??>
		  if(details.getKey().replace("%20","").trim().equals("[=AuthenticationTable?uncap_first]")) {
		<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
    		<#if DescriptiveField[AuthenticationTable].fieldType == "String">
    		if(details.getValue().getOperator().equals("contains"))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(details.getValue().getSearchValue()));
    		
    		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "long">
				if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Long.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(Long.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(Long.valueOf(details.getValue().getStartingValue()), Long.valueOf(details.getValue().getEndingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(Long.valueOf(details.getValue().getStartingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(Long.valueOf(details.getValue().getEndingValue())));
				}
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "integer">
		    if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Integer.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(Integer.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(Integer.valueOf(details.getValue().getStartingValue()), Integer.valueOf(details.getValue().getEndingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(Integer.valueOf(details.getValue().getStartingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(Integer.valueOf(details.getValue().getEndingValue())));
				}
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "double">
		   if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Double.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(Double.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(Double.valueOf(details.getValue().getStartingValue()), Double.valueOf(details.getValue().getEndingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(Double.valueOf(details.getValue().getStartingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(Double.valueOf(details.getValue().getEndingValue())));
				}
			
        <#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "short">
		   if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Short.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(Short.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(Short.valueOf(details.getValue().getStartingValue()), Short.valueOf(details.getValue().getEndingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(Short.valueOf(details.getValue().getStartingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(Short.valueOf(details.getValue().getEndingValue())));
				}
			
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "float">
			if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Float.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(Float.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(Float.valueOf(details.getValue().getStartingValue()), Float.valueOf(details.getValue().getEndingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(Float.valueOf(details.getValue().getStartingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(Float.valueOf(details.getValue().getEndingValue())));
				}
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "boolean">
			if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "date">
			if(details.getValue().getOperator().equals("equals") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   Date startDate= SearchUtils.stringToDate(details.getValue().getStartingValue());
				   Date endDate= SearchUtils.stringToDate(details.getValue().getEndingValue());
				   if(startDate!=null && endDate!=null)	 
					   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(startDate,endDate));
				   else if(endDate!=null)
					   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(endDate));
                   else if(startDate!=null)
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(startDate));  
                 }
                   
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "java.sql.time">
			if(details.getValue().getOperator().equals("equals") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(SearchUtils.stringToTime(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(SearchUtils.stringToTime(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   java.sql.Time startTime = SearchUtils.stringToTime(details.getValue().getStartingValue());
				   java.sql.Time endTime= SearchUtils.stringToTime(details.getValue().getEndingValue());
				   if(startTime!=null && endTime!=null)	 
					   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(startTime,endTime));
				   else if(endTime!=null)
					   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(endTime));
                   else if(startTime!=null)
                	   builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(startTime));  
                 }
    
        </#if>
    		<#else>
    		<#if AuthenticationFields??>
  			<#list AuthenticationFields as authKey,authValue>
  			<#if authKey== "UserName">
  			if(details.getValue().getOperator().equals("contains"))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=authValue.fieldName?uncap_first].likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=authValue.fieldName?uncap_first].eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=authValue.fieldName?uncap_first].ne(details.getValue().getSearchValue()));
    		</#if>
    		</#list>
    		</#if>
    		</#if>
    		}
		  </#if>
		  
		    if(details.getKey().replace("%20","").trim().equals("role")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and([=AuthenticationTable?uncap_first]role.role.name.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and([=AuthenticationTable?uncap_first]role.role.name.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and([=AuthenticationTable?uncap_first]role.role.name.ne(details.getValue().getSearchValue()));
			}
		   
		}
        
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
		<#if (AuthenticationType!="none" && !UserInput??)>
        if(joinCol != null && joinCol.getKey().equals("userId")) {
		    builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].id.eq(Long.parseLong(joinCol.getValue())));
		}
		
		if(joinCol != null && joinCol.getKey().equals("userName")) {
		    builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].userName.eq(joinCol.getValue()));
		}
  		<#elseif AuthenticationType!="none" && UserInput??>
  		<#if PrimaryKeys??>
  		<#list PrimaryKeys as key,value>
  		<#if value?lower_case == "string" >
  		if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(joinCol.getValue()));
		}
		<#elseif value?lower_case == "integer">
		if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(Integer.parseInt(joinCol.getValue())));
		}
        <#elseif value?lower_case == "boolean" || value?lower_case == "short" || value?lower_case == "long" || value?lower_case == "float" || value?lower_case == "double">
        if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq([=value?cap_first].parse[=value?cap_first](joinCol.getValue())));
		}
		<#elseif value?lower_case == "date">
		if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringToDate(joinCol.getValue())));
		}
		<#elseif value?lower_case == "java.sql.time">
		if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringToTime(joinCol.getValue())));
		}
		</#if>
  		</#list>
  		</#if>
  		
  		<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].fieldName??>
        <#if DescriptiveField[AuthenticationTable].fieldType?lower_case == "string" >
  		if(joinCol != null && joinCol.getKey().equals("[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(joinCol.getValue()));
		}
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "integer">
		if(joinCol != null && joinCol.getKey().equals("[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Integer.parseInt(joinCol.getValue())));
		}
        <#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "short" || DescriptiveField[AuthenticationTable].fieldType?lower_case == "double" || DescriptiveField[AuthenticationTable].fieldType?lower_case == "long" || DescriptiveField[AuthenticationTable].fieldType?lower_case == "float" || DescriptiveField[AuthenticationTable].fieldType?lower_case == "boolean">
        if(joinCol != null && joinCol.getKey().equals("[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq([=DescriptiveField[AuthenticationTable].fieldType?cap_first].parse[=DescriptiveField[AuthenticationTable].fieldType?cap_first](joinCol.getValue())));
		}
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "date">
		if(joinCol != null && joinCol.getKey().equals("[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(SearchUtils.stringToDate(joinCol.getValue())));
		}
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "java.sql.time">
		if(joinCol != null && joinCol.getKey().equals("[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]role.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(SearchUtils.stringToTime(joinCol.getValue())));
		}
		</#if>
        </#if>
  		</#if>
        }
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
        if(joinCol != null && joinCol.getKey().equals("roleId")) {
		    builder.and([=AuthenticationTable?uncap_first]role.role.id.eq(Long.parseLong(joinCol.getValue())));
		}
        }
		return builder;
	}
	
	public [=AuthenticationTable]roleId parse[=AuthenticationTable]roleKey(String keysString) {
		
		String[] keyEntries = keysString.split(",");
		[=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId = new [=AuthenticationTable]roleId();
		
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
		
		[=AuthenticationTable?uncap_first]roleId.setRoleId(Long.valueOf(keyMap.get("roleId")));
		<#if (AuthenticationType!="none" && !UserInput??)>
        [=AuthenticationTable?uncap_first]roleId.set[=AuthenticationTable]Id(Long.valueOf(keyMap.get("[=AuthenticationTable?uncap_first]Id")));
  		<#elseif AuthenticationType!="none" && UserInput??>
  		<#if PrimaryKeys??>
  		<#list PrimaryKeys as key,value>
  		<#if value?lower_case == "string" >
		[=AuthenticationTable?uncap_first]roleId.set[=AuthenticationTable?cap_first][=key?cap_first](keyMap.get("[=AuthenticationTable?uncap_first][=key?cap_first]"));
		<#elseif value?lower_case == "long" || value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "double" || value?lower_case == "float" || value?lower_case == "boolean" >
		[=AuthenticationTable?uncap_first]roleId.set[=AuthenticationTable?cap_first][=key?cap_first]([=value?cap_first].valueOf(keyMap.get("[=AuthenticationTable?uncap_first][=key?cap_first]")));
		<#elseif value?lower_case == "date">
		[=AuthenticationTable?uncap_first]roleId.set[=AuthenticationTable?cap_first][=key?cap_first](SearchUtils.stringToDate(keyMap.get("[=AuthenticationTable?uncap_first][=key?cap_first]")));
        <#elseif value?lower_case == "java.sql.time">
        [=AuthenticationTable?uncap_first]roleId.set[=AuthenticationTable?cap_first][=key?cap_first](SearchUtils.stringToTime(keyMap.get("[=AuthenticationTable?uncap_first][=key?cap_first]")));
		</#if>
  		</#list>
  		</#if>
  		</#if>
		return [=AuthenticationTable?uncap_first]roleId;
	}	
	
}


