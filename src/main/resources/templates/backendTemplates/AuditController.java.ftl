package [=PackageName].addons.entityaudit.restcontrollers;

<#if History>
<#list EntitiesMap as entityKey, entityMap>
<#if !AuthEntityHelperList?seq_contains(entityKey?lower_case) && !AuthEntityList?seq_contains(entityKey?lower_case)>
import [=entityMap.importPkg];
</#if>
</#list>
<#if (AuthenticationType =="database" || UserOnly) && !UserInput?? >
import [=PackageName].domain.core.authorization.user.User;
</#if>
<#if AuthenticationType != "none">
import [=PackageName].domain.core.authorization.role.Role;
import [=PackageName].domain.core.authorization.permission.Permission;
import [=PackageName].domain.core.authorization.rolepermission.Rolepermission;
import org.springframework.security.access.prepost.PreAuthorize;
<#if AuthenticationType =="database" || UserOnly>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]permission.[=AuthenticationTable]permission;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]role.[=AuthenticationTable]role;
</#if>
</#if>
import [=CommonModulePackage].search.SearchUtils;

import org.javers.core.Javers;
import org.javers.core.diff.Change;
import org.javers.repository.jql.JqlQuery;
import org.javers.repository.jql.QueryBuilder;
import java.time.LocalDateTime;
import java.time.Month;
import java.time.ZoneId;
import java.util.HashMap;
import java.util.Map;
import java.net.MalformedURLException;
</#if>
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.RequestMethod;
import java.util.List;
<#if AuditTrail>
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import [=PackageName].addons.audittrail.application.apihistory.ApiHistoryAppService;
import [=CommonModulePackage].search.OffsetBasedPageRequest;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import [=PackageName].addons.audittrail.domain.model.ApiHistoryEntity;

import java.util.ArrayList;
</#if>

<#if History>
<#if AuthenticationType != "none">
@PreAuthorize("hasAnyAuthority('ENTITYHISTORY')")
</#if>
</#if>
@RestController
@RequestMapping(value = "/audit")
public class AuditController {

    @Autowired
	private Environment env;
	
	<#if AuditTrail>
	@Autowired
    private ApiHistoryAppService _apiHistoryService;
    
	</#if>
    <#if History>
    private final Javers javers;
    
    @Autowired
    public AuditController(Javers javers) {
        this.javers = javers;
    }
    
    <#if (AuthenticationType =="database" || UserOnly) && !UserInput?? >
    @RequestMapping(value = "/user", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
    public String getUserChanges(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit) {
        QueryBuilder jqlQuery = addPaginationAndFilters(QueryBuilder.byClass(User.class),limit,offset,search);
        List<Change> changes = javers.findChanges(jqlQuery.withNewObjectChanges().build());
        return javers.getJsonConverter().toJson(changes);
    }
    </#if>
    <#if AuthenticationType != "none">
    @RequestMapping(value = "/role", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
    public String getRoleChanges(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit) {
        QueryBuilder jqlQuery = addPaginationAndFilters(QueryBuilder.byClass(Role.class),limit,offset,search);
        List<Change> changes = javers.findChanges(jqlQuery.withNewObjectChanges().build());
        return javers.getJsonConverter().toJson(changes);
    }

    @RequestMapping(value = "/permission", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
    public String getPermissionChanges(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit) {
        QueryBuilder jqlQuery = addPaginationAndFilters(QueryBuilder.byClass(Permission.class),limit,offset,search);
        List<Change> changes = javers.findChanges(jqlQuery.withNewObjectChanges().build());
        return javers.getJsonConverter().toJson(changes);
    }
    
    @RequestMapping(value = "/rolepermission", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
    public String getRolepermissionChanges(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit) {
        QueryBuilder jqlQuery = addPaginationAndFilters(QueryBuilder.byClass(Rolepermission.class),limit,offset,search);
        List<Change> changes = javers.findChanges(jqlQuery.withNewObjectChanges().build());
        return javers.getJsonConverter().toJson(changes);
    }
    </#if>
    
    <#if AuthenticationType =="database" || UserOnly>
    @RequestMapping(value = "/[=AuthenticationTable?lower_case]permission", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
    public String get[=AuthenticationTable]permissionChanges(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit) {
        QueryBuilder jqlQuery = addPaginationAndFilters(QueryBuilder.byClass([=AuthenticationTable]permission.class),limit,offset,search);
        List<Change> changes = javers.findChanges(jqlQuery.withNewObjectChanges().build());
        return javers.getJsonConverter().toJson(changes);
    }
    
    @RequestMapping(value = "/[=AuthenticationTable?lower_case]role", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
    public String get[=AuthenticationTable]roleChanges(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit) {
        QueryBuilder jqlQuery = addPaginationAndFilters(QueryBuilder.byClass([=AuthenticationTable]role.class),limit,offset,search);
        List<Change> changes = javers.findChanges(jqlQuery.withNewObjectChanges().build());
        return javers.getJsonConverter().toJson(changes);
    }
    </#if>

	<#list EntitiesMap as entityKey, entityMap>
	<#if !AuthEntityHelperList?seq_contains(entityKey?lower_case) && !AuthEntityList?seq_contains(entityKey?lower_case)>
    @RequestMapping(value = "[=entityMap.requestMapping]", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
    public String [=entityMap.method](@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit) {
        QueryBuilder jqlQuery = addPaginationAndFilters(QueryBuilder.byClass([=entityMap.entity].class),limit,offset,search);
        List<Change> changes = javers.findChanges(jqlQuery.withNewObjectChanges().build());
        return javers.getJsonConverter().toJson(changes);
    }
  </#if>
	</#list>
    
    @RequestMapping(value = "/changes", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
    public String getAllChanges(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit) {
        JqlQuery jqlQuery = addPaginationAndFilters(QueryBuilder.anyDomainObject().withNewObjectChanges(),limit,offset,search).build();
        List<Change> changes = javers.findChanges(jqlQuery);
        return javers.getJsonConverter().toJson(changes);
    }
    
    private QueryBuilder addPaginationAndFilters(QueryBuilder query, String limit, String offset,String search)
	{
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		query = query.limit(Integer.parseInt(limit)).skip(Integer.parseInt(offset));
		Map<String, Object> map=parseSearchString(search);
		if(map.containsKey("author") && map.get("author") != null)
		{
			query = query.byAuthor(map.get("author").toString()).from((LocalDateTime)map.get("from")).to((LocalDateTime)map.get("to"));
		}
		else
			query = query.from((LocalDateTime)map.get("from")).to((LocalDateTime)map.get("to"));

		return query;
	}

	private Map<String, Object> parseSearchString(String searchString)
	{
		Map<String, Object> searchMap = new HashMap<>();
		if(searchString != null && searchString.length() > 0) {
			String[] fields = searchString.split(";");

			for(String field: fields) {
				String fieldName = field.substring(0, field.indexOf('=')).toLowerCase();
				String searchValue = field.substring(field.indexOf('=') + 1);
				
				searchMap.put(fieldName,searchValue);
			}

		}
		if(searchMap.containsKey("from") )
		{
			LocalDateTime from=SearchUtils.stringToDate(searchMap.get("from").toString()).toInstant()
					.atZone(ZoneId.systemDefault())
					.toLocalDateTime();
			searchMap.put("from",from);
		}
		else
		{
			searchMap.put("from",LocalDateTime.of(1970, Month.JANUARY, 1, 10, 10, 30));
		}
		if(searchMap.containsKey("to") )
		{
			LocalDateTime to=SearchUtils.stringToDate(searchMap.get("to").toString()).toInstant()
					.atZone(ZoneId.systemDefault())
					.toLocalDateTime();
			searchMap.put("to",to);
		}
		else
		{
			searchMap.put("to",LocalDateTime.now());
		}

		return searchMap;
	}
	</#if>
	
	<#if AuditTrail>
	@RequestMapping("/apis")
	public List<ApiHistoryEntity> getAllApiHistories(@RequestParam(value = "search", required = false) String search, @RequestParam(value = "offset", required = false) String offset,
			@RequestParam(value = "limit", required = false) String limit, Sort sort) throws MalformedURLException {
		if (offset == null) {
			offset = env.getProperty("fastCode.offset.default");
		}
		if (limit == null) {
			limit = env.getProperty("fastCode.limit.default");
		}
		if(Sort.unsorted().equals(sort)) {
			sort = Sort.by("id").descending();
		}
		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = generateSearchCriteriaObjectForAPiHistory(search);

		return _apiHistoryService.find(searchCriteria, Pageable);
	}
    
    private  SearchCriteria generateSearchCriteriaObjectForAPiHistory(String searchString){
		SearchCriteria searchCriteria = new SearchCriteria();
		searchCriteria.setType(3);

		List<SearchFields> searchFields = new ArrayList<SearchFields>();


		if(searchString != null && searchString.length() > 0) {
			
			String[] fields = searchString.split(";");

			for(String field: fields) {
				SearchFields searchField = new SearchFields();

				String fieldName = field.substring(0, field.indexOf('='));
				String searchValue = field.substring(field.indexOf('=') + 1);

				searchField.setFieldName(fieldName);
				searchField.setSearchValue(searchValue);
				searchFields.add(searchField);

			}
		}

		searchCriteria.setFields(searchFields);
		return searchCriteria;
	}
	</#if>

}

