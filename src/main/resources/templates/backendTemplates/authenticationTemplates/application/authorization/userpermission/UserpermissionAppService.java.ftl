package [=PackageName].application.authorization.[=AuthenticationTable?lower_case]permission;

import [=PackageName].application.authorization.[=AuthenticationTable?lower_case]permission.dto.*;
import [=PackageName].domain.authorization.[=AuthenticationTable?lower_case]permission.I[=AuthenticationTable]permissionManager;
import [=PackageName].domain.model.Q[=AuthenticationTable]permissionEntity;
import [=PackageName].domain.model.[=AuthenticationTable]permissionEntity;
import [=PackageName].domain.model.[=AuthenticationTable]permissionId;
import [=PackageName].domain.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]Manager;
import [=PackageName].domain.model.[=AuthenticationTable]Entity;
import [=PackageName].domain.authorization.permission.IPermissionManager;
import [=PackageName].domain.model.PermissionEntity;
import [=PackageName].domain.model.RolepermissionEntity;
<#if ProcessManagement>
import [=PackageName].application.processmanagement.FlowableIdentityService;
</#if>
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.model.[=AuthenticationTable]Id;
</#if>
import [=CommonModulePackage].search.*;
import [=CommonModulePackage].logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;

import java.util.Date;
import java.util.Map;
import java.util.Set;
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

@Service("[=AuthenticationTable?uncap_first]permissionAppService")
public class [=AuthenticationTable]permissionAppService implements I[=AuthenticationTable]permissionAppService {

    static final int case1=1;
	static final int case2=2;
	static final int case3=3;
	
	<#if ProcessManagement>
 	@Autowired
 	private FlowableIdentityService idmIdentityService;
 	
	</#if>
	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]permissionManager")
	private I[=AuthenticationTable]permissionManager _[=AuthenticationTable?uncap_first]permissionManager;
  
    @Autowired
    @Qualifier("[=AuthenticationTable?uncap_first]Manager")
	private I[=AuthenticationTable]Manager _[=AuthenticationTable?uncap_first]Manager;
    
    @Autowired
    @Qualifier("permissionManager")
	private IPermissionManager _permissionManager;
    
	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	@Qualifier("I[=AuthenticationTable]permissionMapperImpl")
	private I[=AuthenticationTable]permissionMapper mapper;

    @Transactional(propagation = Propagation.REQUIRED)
	public Create[=AuthenticationTable]permissionOutput create(Create[=AuthenticationTable]permissionInput input) {

		[=AuthenticationTable]permissionEntity [=AuthenticationTable?uncap_first]permission = mapper.create[=AuthenticationTable]permissionInputTo[=AuthenticationTable]permissionEntity(input);
	  	
    	if(<#if (AuthenticationType!="none" && !UserInput??)>input.get[=AuthenticationTable]Id()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>input.get[=AuthenticationTable][=key?cap_first]()!=null && <#else>input.get[=AuthenticationTable][=key?cap_first]()!=null</#if></#list></#if> || input.getPermissionId()!=null)
		{
		[=AuthenticationTable]Entity found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Manager.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.get[=AuthenticationTable]Id()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.get[=AuthenticationTable][=key?cap_first](),<#else>input.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>);
		PermissionEntity foundPermission = _permissionManager.findById(input.getPermissionId());
		
		if(found[=AuthenticationTable]!=null || foundPermission!=null)
		{			
				if(!checkIfPermissionAlreadyAssigned(found[=AuthenticationTable], foundPermission))
				{
					found[=AuthenticationTable].add[=AuthenticationTable]permissions([=AuthenticationTable?uncap_first]permission);
					foundPermission.add[=AuthenticationTable]permissions([=AuthenticationTable?uncap_first]permission);
					
					<#if ProcessManagement>
 					<#if AuthenticationType!="none" && UserInput??>
 					idmIdentityService.addUserPrivilegeMapping(found[=AuthenticationTable].get[=AuthenticationFields.UserName.fieldName?cap_first](), foundPermission.getName());
 					<#else>
 					idmIdentityService.addUserPrivilegeMapping(found[=AuthenticationTable].getUserName(), foundPermission.getName());
 					</#if>
	 				</#if>
					Create[=AuthenticationTable]permissionOutput output = mapper.[=AuthenticationTable?uncap_first]AndPermissionEntityToCreate[=AuthenticationTable]permissionOutput(found[=AuthenticationTable], foundPermission);
					output.setRevoked(input.getRevoked());
					return output;
				}		
		}
		}
		
		return null;
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public Update[=AuthenticationTable]permissionOutput update([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId , Update[=AuthenticationTable]permissionInput input) {

		[=AuthenticationTable]permissionEntity [=AuthenticationTable?uncap_first]permission = mapper.update[=AuthenticationTable]permissionInputTo[=AuthenticationTable]permissionEntity(input);
	  	
		if(<#if (AuthenticationType!="none" && !UserInput??) >input.get[=AuthenticationTable]Id()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>input.get[=AuthenticationTable][=key?cap_first]()!=null && <#else>input.get[=AuthenticationTable][=key?cap_first]()!=null</#if></#list></#if> || input.getPermissionId()!=null)
		{
			[=AuthenticationTable]Entity found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Manager.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.get[=AuthenticationTable]Id()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.get[=AuthenticationTable][=key?cap_first](),<#else>input.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>);
			PermissionEntity foundPermission = _permissionManager.findById(input.getPermissionId());
		
			if(found[=AuthenticationTable]!=null || foundPermission!=null)
			{			
				if(checkIfPermissionAlreadyAssigned(found[=AuthenticationTable], foundPermission))
				{
					[=AuthenticationTable?uncap_first]permission.setPermission(foundPermission);
					[=AuthenticationTable?uncap_first]permission.set[=AuthenticationTable](found[=AuthenticationTable]);
					[=AuthenticationTable?uncap_first]permission.setRevoked(input.getRevoked());
					
					[=AuthenticationTable]permissionEntity updated[=AuthenticationTable]permission = _[=AuthenticationTable?uncap_first]permissionManager.update([=AuthenticationTable?uncap_first]permission);
					
					<#if ProcessManagement>
 					<#if AuthenticationType!="none" && UserInput??>
 					idmIdentityService.updateUserPrivilegeMapping(updated[=AuthenticationTable]permission.get[=AuthenticationTable]().get[=AuthenticationFields.UserName.fieldName?cap_first](), updated[=AuthenticationTable]permission.getPermission().getName());
 					<#else>
 					idmIdentityService.updateUserPrivilegeMapping(updated[=AuthenticationTable]permission.get[=AuthenticationTable]().getUserName(), updated[=AuthenticationTable]permission.getPermission().getName());
 					</#if>
	 				</#if>
					return mapper.[=AuthenticationTable?uncap_first]permissionEntityToUpdate[=AuthenticationTable]permissionOutput(updated[=AuthenticationTable]permission);
				}
			}
		}
		
		return null;
	}
	
	public boolean checkIfPermissionAlreadyAssigned([=AuthenticationTable]Entity found[=AuthenticationTable],PermissionEntity foundPermission)
	{
		
		Set<[=AuthenticationTable]permissionEntity> [=AuthenticationTable?uncap_first]Permission = found[=AuthenticationTable].get[=AuthenticationTable]permissionsSet();
		 
		Iterator pIterator = [=AuthenticationTable?uncap_first]Permission.iterator();
			while (pIterator.hasNext()) { 
				[=AuthenticationTable]permissionEntity pe = ([=AuthenticationTable]permissionEntity) pIterator.next();
				if (pe.getPermission() == foundPermission ) {
					return true;
				}
			}
			
		return false;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void delete([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId) {

		[=AuthenticationTable]permissionEntity existing = _[=AuthenticationTable?uncap_first]permissionManager.findById([=AuthenticationTable?uncap_first]permissionId) ; 
		[=AuthenticationTable]Entity [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Manager.findById(<#if (AuthenticationType!="none" && !UserInput??)>userpermissionId.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?uncap_first]permissionId.get[=AuthenticationTable][=key?cap_first](),<#else>[=AuthenticationTable?uncap_first]permissionId.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>);
		PermissionEntity permission = _permissionManager.findById([=AuthenticationTable?uncap_first]permissionId.getPermissionId());
		
		[=AuthenticationTable?uncap_first].remove[=AuthenticationTable]permissions(existing);
		permission.remove[=AuthenticationTable]permissions(existing);
		
		<#if ProcessManagement>
 		<#if AuthenticationType!="none" && UserInput??>
 		idmIdentityService.deleteUserPrivilegeMapping([=AuthenticationTable?uncap_first].get[=AuthenticationFields.UserName.fieldName?cap_first](), permission.getName());
 		<#else>
 		idmIdentityService.deleteUserPrivilegeMapping([=AuthenticationTable?uncap_first].getUserName(), permission.getName());
 		</#if>
	 	</#if>
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Find[=AuthenticationTable]permissionByIdOutput findById([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId ) {

		[=AuthenticationTable]permissionEntity found[=AuthenticationTable]permission = _[=AuthenticationTable?uncap_first]permissionManager.findById([=AuthenticationTable?uncap_first]permissionId);
		if (found[=AuthenticationTable]permission == null)  
			return null ; 
 	   
 	   Find[=AuthenticationTable]permissionByIdOutput output=mapper.[=AuthenticationTable?uncap_first]permissionEntityToFind[=AuthenticationTable]permissionByIdOutput(found[=AuthenticationTable]permission); 
		return output;
	}
	
    //[=AuthenticationTable]
	// ReST API Call - GET /[=AuthenticationTable?uncap_first]permission/1/[=AuthenticationTable?uncap_first]
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Get[=AuthenticationTable]Output get[=AuthenticationTable]([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId ) {

		[=AuthenticationTable]permissionEntity found[=AuthenticationTable]permission = _[=AuthenticationTable?uncap_first]permissionManager.findById([=AuthenticationTable?uncap_first]permissionId);
		if (found[=AuthenticationTable]permission == null) {
			logHelper.getLogger().error("There does not exist a [=AuthenticationTable?uncap_first]permission wth a id=%s", [=AuthenticationTable?uncap_first]permissionId);
			return null;
		}
		[=AuthenticationTable]Entity re = _[=AuthenticationTable?uncap_first]permissionManager.get[=AuthenticationTable]([=AuthenticationTable?uncap_first]permissionId);
		return mapper.[=AuthenticationTable?uncap_first]EntityToGet[=AuthenticationTable]Output(re, found[=AuthenticationTable]permission);
	}
    
    //Permission
	// ReST API Call - GET /[=AuthenticationTable?uncap_first]permission/1/permission
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetPermissionOutput getPermission([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId ) {

		[=AuthenticationTable]permissionEntity found[=AuthenticationTable]permission = _[=AuthenticationTable?uncap_first]permissionManager.findById([=AuthenticationTable?uncap_first]permissionId);
		if (found[=AuthenticationTable]permission == null) {
			logHelper.getLogger().error("There does not exist a [=AuthenticationTable?uncap_first]permission wth a id=%s", [=AuthenticationTable?uncap_first]permissionId);
			return null;
		}
		
		PermissionEntity re = _[=AuthenticationTable?uncap_first]permissionManager.getPermission([=AuthenticationTable?uncap_first]permissionId);
		return mapper.permissionEntityToGetPermissionOutput(re, found[=AuthenticationTable]permission);
	}
    
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<Find[=AuthenticationTable]permissionByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception  {

		Page<[=AuthenticationTable]permissionEntity> found[=AuthenticationTable]permission = _[=AuthenticationTable?uncap_first]permissionManager.findAll(search(search), pageable);
		List<[=AuthenticationTable]permissionEntity> [=AuthenticationTable?uncap_first]permissionList = found[=AuthenticationTable]permission.getContent();
		Iterator<[=AuthenticationTable]permissionEntity> [=AuthenticationTable?uncap_first]permissionIterator = [=AuthenticationTable?uncap_first]permissionList.iterator(); 
		List<Find[=AuthenticationTable]permissionByIdOutput> output = new ArrayList<>();

		while ([=AuthenticationTable?uncap_first]permissionIterator.hasNext()) {
			output.add(mapper.[=AuthenticationTable?uncap_first]permissionEntityToFind[=AuthenticationTable]permissionByIdOutput([=AuthenticationTable?uncap_first]permissionIterator.next()));
		}
		return output;
	}
	
	public BooleanBuilder search(SearchCriteria search) throws Exception {

		Q[=AuthenticationTable]permissionEntity [=AuthenticationTable?uncap_first]permission= Q[=AuthenticationTable]permissionEntity.[=AuthenticationTable?uncap_first]permissionEntity;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			return searchKeyValuePair([=AuthenticationTable?uncap_first]permission, map,search.getJoinColumns());
		}
		return null;
	}

	public void checkProperties(List<String> list) throws Exception  {
		for (int i = 0; i < list.size(); i++) {
		if(!(
		<#if (AuthenticationType!="none" && !UserInput??)>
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
		 list.get(i).replace("%20","").trim().equals("permission") ||
		 list.get(i).replace("%20","").trim().equals("permissionId") ||
		 list.get(i).replace("%20","").trim().equals("[=AuthenticationTable?uncap_first]")
		)) 
		{
		 throw new Exception("Wrong URL Format: Property " + list.get(i) + " not found!" );
		}
		}
	}
	
	public BooleanBuilder searchKeyValuePair(Q[=AuthenticationTable]permissionEntity [=AuthenticationTable?uncap_first]permission, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();
		
		
		for (Map.Entry<String, SearchFields> details : map.entrySet()) {
			if(details.getKey().replace("%20","").trim().equals("revoked")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and([=AuthenticationTable?uncap_first]permission.revoked.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and([=AuthenticationTable?uncap_first]permission.revoked.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			}
	     <#if (AuthenticationType!="none" && !UserInput??)>
		    if(details.getKey().replace("%20","").trim().equals("user")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(userpermission.user.userName.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(userpermission.user.userName.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(userpermission.user.userName.ne(details.getValue().getSearchValue()));
			}
		<#elseif AuthenticationType!="none" && UserInput??>
		 if(details.getKey().replace("%20","").trim().equals("[=AuthenticationTable?uncap_first]")) {
		<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
    		<#if DescriptiveField[AuthenticationTable].fieldType == "String">
    		if(details.getValue().getOperator().equals("contains"))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(details.getValue().getSearchValue()));
    		
    		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "long">
				if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Long.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(Long.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(Long.valueOf(details.getValue().getStartingValue()), Long.valueOf(details.getValue().getEndingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(Long.valueOf(details.getValue().getStartingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(Long.valueOf(details.getValue().getEndingValue())));
				}
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "integer">
		    if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Integer.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(Integer.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(Integer.valueOf(details.getValue().getStartingValue()), Integer.valueOf(details.getValue().getEndingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(Integer.valueOf(details.getValue().getStartingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(Integer.valueOf(details.getValue().getEndingValue())));
				}
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "double">
		   if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Double.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(Double.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(Double.valueOf(details.getValue().getStartingValue()), Double.valueOf(details.getValue().getEndingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(Double.valueOf(details.getValue().getStartingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(Double.valueOf(details.getValue().getEndingValue())));
				}
			
        <#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "short">
		   if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Short.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(Short.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(Short.valueOf(details.getValue().getStartingValue()), Short.valueOf(details.getValue().getEndingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(Short.valueOf(details.getValue().getStartingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(Short.valueOf(details.getValue().getEndingValue())));
				}
			
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "float">
			if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Float.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(Float.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(Float.valueOf(details.getValue().getStartingValue()), Float.valueOf(details.getValue().getEndingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(Float.valueOf(details.getValue().getStartingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(Float.valueOf(details.getValue().getEndingValue())));
				}
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "boolean">
			if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "date">
			if(details.getValue().getOperator().equals("equals") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   Date startDate= SearchUtils.stringToDate(details.getValue().getStartingValue());
				   Date endDate= SearchUtils.stringToDate(details.getValue().getEndingValue());
				   if(startDate!=null && endDate!=null)	 
					   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(startDate,endDate));
				   else if(endDate!=null)
					   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(endDate));
                   else if(startDate!=null)
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(startDate));  
                 }
                   
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "java.sql.time">
			if(details.getValue().getOperator().equals("equals") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(SearchUtils.stringToTime(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].ne(SearchUtils.stringToTime(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   java.sql.Time startTime = SearchUtils.stringToTime(details.getValue().getStartingValue());
				   java.sql.Time endTime= SearchUtils.stringToTime(details.getValue().getEndingValue());
				   if(startTime!=null && endTime!=null)	 
					   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].between(startTime,endTime));
				   else if(endTime!=null)
					   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].loe(endTime));
                   else if(startTime!=null)
                	   builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].goe(startTime));  
                 }
    
        </#if>
    		<#else>
    		<#if AuthenticationFields??>
  			<#list AuthenticationFields as authKey,authValue>
  			<#if authKey== "UserName">
  			if(details.getValue().getOperator().equals("contains"))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=authValue.fieldName?uncap_first].likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=authValue.fieldName?uncap_first].eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=authValue.fieldName?uncap_first].ne(details.getValue().getSearchValue()));
    		</#if>
    		</#list>
    		</#if>
    		</#if>
			}
		</#if>
		    if(details.getKey().replace("%20","").trim().equals("permission")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and([=AuthenticationTable?uncap_first]permission.permission.name.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and([=AuthenticationTable?uncap_first]permission.permission.name.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and([=AuthenticationTable?uncap_first]permission.permission.name.ne(details.getValue().getSearchValue()));
			}
		}
		

		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
        
		<#if (AuthenticationType!="none" && !UserInput??)>
        if(joinCol != null && joinCol.getKey().equals("userId")) {
		    builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].id.eq(Long.parseLong(joinCol.getValue())));
		}
		
		 if(joinCol != null && joinCol.getKey().equals("userName")) {
		    builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].userName.eq(joinCol.getValue()));
		}
  		<#elseif AuthenticationType!="none" && UserInput??>
  		<#if PrimaryKeys??>
  		<#list PrimaryKeys as key,value>
  		<#if value?lower_case == "string" >
  		if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(joinCol.getValue()));
		}
		<#elseif value?lower_case == "integer">
		if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(Integer.parseInt(joinCol.getValue())));
		}
        <#elseif value?lower_case == "boolean" || value?lower_case == "short" || value?lower_case == "long" || value?lower_case == "float" || value?lower_case == "double">
        if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq([=value?cap_first].parse[=value?cap_first](joinCol.getValue())));
		}
		<#elseif value?lower_case == "date">
		if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringToDate(joinCol.getValue())));
		}
		<#elseif value?lower_case == "java.sql.time">
		if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringToTime(joinCol.getValue())));
		}
		</#if>
  		</#list>
  		</#if>
  		
  		<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].fieldName??>
        <#if DescriptiveField[AuthenticationTable].fieldType?lower_case == "string" >
  		if(joinCol != null && joinCol.getKey().equals("[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(joinCol.getValue()));
		}
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "integer">
		if(joinCol != null && joinCol.getKey().equals("[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(Integer.parseInt(joinCol.getValue())));
		}
        <#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "short" || DescriptiveField[AuthenticationTable].fieldType?lower_case == "double" || DescriptiveField[AuthenticationTable].fieldType?lower_case == "float" || DescriptiveField[AuthenticationTable].fieldType?lower_case == "long" || DescriptiveField[AuthenticationTable].fieldType?lower_case == "boolean">
        if(joinCol != null && joinCol.getKey().equals("[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq([=DescriptiveField[AuthenticationTable].fieldType?cap_first].parse[=DescriptiveField[AuthenticationTable].fieldType?cap_first](joinCol.getValue())));
		}
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "date">
		if(joinCol != null && joinCol.getKey().equals("[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(SearchUtils.stringToDate(joinCol.getValue())));
		}
		<#elseif DescriptiveField[AuthenticationTable].fieldType?lower_case == "java.sql.time">
		if(joinCol != null && joinCol.getKey().equals("[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]")) {
		    builder.and([=AuthenticationTable?uncap_first]permission.[=AuthenticationTable?uncap_first].[=DescriptiveField[AuthenticationTable].fieldName?uncap_first].eq(SearchUtils.stringToTime(joinCol.getValue())));
		}
		</#if>
        </#if>
  		</#if>
        }
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
        if(joinCol != null && joinCol.getKey().equals("permissionId")) {
		    builder.and([=AuthenticationTable?uncap_first]permission.permission.id.eq(Long.parseLong(joinCol.getValue())));
		}
        }
		return builder;
	}
	
	public [=AuthenticationTable]permissionId parse[=AuthenticationTable]permissionKey(String keysString) {
		
		String[] keyEntries = keysString.split(",");
		[=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId = new [=AuthenticationTable]permissionId();
		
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
		
		[=AuthenticationTable?uncap_first]permissionId.setPermissionId(Long.valueOf(keyMap.get("permissionId")));
		<#if (AuthenticationType!="none" && !UserInput??)>
        [=AuthenticationTable?uncap_first]permissionId.set[=AuthenticationTable]Id(Long.valueOf(keyMap.get("[=AuthenticationTable?uncap_first]Id")));
  		<#elseif AuthenticationType!="none" && UserInput??>
  		<#if PrimaryKeys??>
  		<#list PrimaryKeys as key,value>
  		<#if value?lower_case == "string" >
		[=AuthenticationTable?uncap_first]permissionId.set[=AuthenticationTable?cap_first][=key?cap_first](keyMap.get("[=AuthenticationTable?uncap_first][=key?cap_first]"));
		<#elseif value?lower_case == "long" || value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "double" || value?lower_case == "float" || value?lower_case == "boolean" >
		[=AuthenticationTable?uncap_first]permissionId.set[=AuthenticationTable?cap_first][=key?cap_first]([=value?cap_first].valueOf(keyMap.get("[=AuthenticationTable?uncap_first][=key?cap_first]")));
		<#elseif value?lower_case == "date">
		[=AuthenticationTable?uncap_first]permissionId.set[=AuthenticationTable?cap_first][=key?cap_first](SearchUtils.stringToDate(keyMap.get("[=AuthenticationTable?uncap_first][=key?cap_first]")));
        <#elseif value?lower_case == "java.sql.time">
        [=AuthenticationTable?uncap_first]permissionId.set[=AuthenticationTable?cap_first][=key?cap_first](SearchUtils.stringToTime(keyMap.get("[=AuthenticationTable?uncap_first][=key?cap_first]")));
		</#if>
  		</#list>
  		</#if>
  		</#if>
		return [=AuthenticationTable?uncap_first]permissionId;
	}	
	
	
}


