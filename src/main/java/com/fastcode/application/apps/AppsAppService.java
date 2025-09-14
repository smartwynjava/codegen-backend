package com.fastcode.application.apps;

import java.io.File;
import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;

import javax.persistence.EntityNotFoundException;

import org.apache.commons.lang3.StringUtils;
import org.eclipse.jdt.core.compiler.InvalidInputException;
import org.gitlab.api.GitlabAPI;
import org.json.simple.JSONArray;
import org.json.simple.JSONObject;
import org.json.simple.parser.JSONParser;
import org.json.simple.parser.ParseException;
import org.kohsuke.github.GitHub;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.validation.annotation.Validated;

import com.fastcode.application.apps.dto.CreateAppsInput;
import com.fastcode.application.apps.dto.CreateAppsOutput;
import com.fastcode.application.apps.dto.FindAppsByIdOutput;
import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.application.apps.dto.GetWorkspaceOutput;
import com.fastcode.application.apps.dto.GitGenerationInfo;
import com.fastcode.application.apps.dto.UpdateAppsInput;
import com.fastcode.application.apps.dto.UpdateAppsOutput;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.authorization.user.dto.FindUserByIdOutput;
import com.fastcode.application.task.ITaskAppService;
import com.fastcode.application.task.dto.CreateTaskInput;
import com.fastcode.application.task.dto.CreateTaskOutput;
import com.fastcode.application.task.dto.UpdateTaskInput;
import com.fastcode.codegen.CodegenDependenciesIdentifier;
import com.fastcode.codegen.GitRepositoryManager;
import com.fastcode.codegen.ModulesGenerator;
import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchFields;
import com.fastcode.commons.search.SearchUtils;
import com.fastcode.domain.applicationuser.IApplicationuserManager;
import com.fastcode.domain.apps.IAppsManager;
import com.fastcode.domain.authorization.user.IUserManager;
import com.fastcode.domain.model.ApplicationuserEntity;
import com.fastcode.domain.model.ApplicationuserId;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.domain.model.GitAccountEntity;
import com.fastcode.domain.model.GitCompanyEntity;
import com.fastcode.domain.model.QAppsEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceEntity;
import com.fastcode.domain.organization.OrganizationManager;
import com.fastcode.domain.workspace.WorkspaceManager;
import com.fastcode.entitycodegen.AuthenticationInfo;
import com.fastcode.entitycodegen.AuthenticationType;
import com.fastcode.entitycodegen.EntityGenerator;
import com.fastcode.entitycodegen.EntityGeneratorUtils;
import com.fastcode.entitycodegen.FieldDetails;
import com.fastcode.entitycodegen.PrimaryKeysHandler;
import com.fastcode.entitycodegen.Validator;
import com.fastcode.git.service.GithubService;
import com.fastcode.git.service.GitlabService;
import com.fastcode.git.service.enums.GitProvider;
import com.fastcode.git.service.interfaces.IGitAccountRepository;
import com.fastcode.git.service.interfaces.IGitCompanyRepository;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.querydsl.core.BooleanBuilder;


@Service
@Validated
@SuppressWarnings({"unchecked", "rawtypes"})
public class AppsAppService implements IAppsAppService {

	@Autowired
	private IAppsManager _appsManager;

	@Autowired
	private IAppsMapper mapper;

	@Autowired
	private IUserManager _userManager;

	@Autowired
	private IApplicationuserManager _appUserManager;

	@Autowired
	@Lazy
	private IUserAppService _userAppService;

	@Autowired
	private ModulesGenerator modulesGenerator;

	@Autowired
	private EntityGenerator entityGenerator;

	@Autowired
	private EntityGeneratorUtils entityGeneratorUtils;

	@Autowired
	private ITaskAppService _taskAppService;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private Environment env;

	@Autowired
	private GitRepositoryManager gitRepositoryManager;

	@Autowired
	private IGitCompanyRepository gitCompanyRepository;

	@Autowired
	private IGitAccountRepository gitAccountRepository;

	@Autowired
	private GithubService githubService;

	@Autowired
	private GitlabService gitlabService;

	@Autowired
	private WorkspaceManager _workspaceManager;

	@Autowired 
	private OrganizationManager _organizationManager;

	@Autowired
	private CodegenDependenciesIdentifier dependenciesIdentifier;

	@Autowired
	private Validator validator;

	@Autowired
	private PrimaryKeysHandler primaryKeyHandler;

	@Transactional(propagation = Propagation.REQUIRED)
	public CreateAppsOutput create(CreateAppsInput input) {

		AppsEntity apps = mapper.createAppsInputToAppsEntity(input);
		apps.setUser(_userManager.findById(input.getCreatorId()));
		apps.setWorkspace(_workspaceManager.findById(input.getWorkspaceId()));
		apps.setOrganization(_organizationManager.findById(input.getTenantId()));
		//	apps.setTestDate(new Date());
		//	apps.setTestTime(new Date());
		AppsEntity createdApps = _appsManager.create(apps);
		return mapper.appsEntityToCreateAppsOutput(createdApps);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateAppsOutput update(FindAppsByIdOutput currentApps, UpdateAppsInput input) {

		if(!currentApps.getName().equals(input.getName())) {
			File sourceFile = new File(currentApps.getDestinationPath()+ "/" + currentApps.getName());
			File destFile = new File(currentApps.getDestinationPath()+ "/" + input.getName());

			if (sourceFile.renameTo(destFile)) {
				System.out.println("Directory renamed successfully");
			} else {
				System.out.println("Failed to rename directory");
			}
		}
		AppsEntity apps = mapper.updateAppsInputToAppsEntity(currentApps, input);
		apps.setOrganization(_organizationManager.findById(input.getTenantId()));
		apps.setUser(_userManager.findById(currentApps.getCreatorId()));
		apps.setWorkspace(_workspaceManager.findById(currentApps.getWorkspaceId()));

		AppsEntity updatedApps = _appsManager.update(apps);
		return mapper.appsEntityToUpdateAppsOutput(updatedApps);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(Long appsId, Long tenantId, Boolean isDeleteLocal) {

		AppsEntity existing = _appsManager.findByIdAndTenantId(appsId, tenantId); 
		Boolean isOnline = Boolean.valueOf(env.getProperty("fastCode.isOnline"));
		String destPath = existing.getDestinationPath() +"/" + existing.getName();
		if(!isOnline && isDeleteLocal) {
			entityGeneratorUtils.deleteDirectory(destPath);
		}
		else if(isOnline) {
			entityGeneratorUtils.deleteDirectory(destPath);
		}
		_appsManager.delete(existing);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindAppsByIdOutput findById(Long appsId) {

		AppsEntity foundApps = _appsManager.findById(appsId);
		if (foundApps == null)  
			return null ; 

		FindAppsByIdOutput output=mapper.appsEntityToFindAppsByIdOutput(foundApps); 
		return output;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindAppsByIdOutput findByIdAndTenantId(Long appsId, Long tenantId) {

		AppsEntity foundApps = _appsManager.findByIdAndTenantId(appsId, tenantId);
		if (foundApps == null)  
			return null ; 

		FindAppsByIdOutput output=mapper.appsEntityToFindAppsByIdOutput(foundApps); 
		return output;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindAppsByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception  {

		Page<AppsEntity> foundApps = _appsManager.findAll(search(search), pageable);
		List<AppsEntity> appsList = foundApps.getContent();
		Iterator<AppsEntity> appsIterator = appsList.iterator(); 
		List<FindAppsByIdOutput> output = new ArrayList<>();

		while (appsIterator.hasNext()) {
			output.add(mapper.appsEntityToFindAppsByIdOutput(appsIterator.next()));
		}

		output.sort(Comparator.comparing(FindAppsByIdOutput::getCreatedDate).reversed());
		return output;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Boolean checkAppExistsByAppNameInWorkspace(Long workspaceId, String appName) {
		UserEntity loggedInUser = _userAppService.getUser();
		AppsEntity apps = _appsManager.findAppByNameInWorkspace(workspaceId, appName, loggedInUser.getOrganization().getId());
		if(apps == null)
			return true;
		else
			return false;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Boolean checkDestinationPathIsEmpty(String destinationPath) {

		File file = new File(destinationPath);

		if(file.isDirectory()) {

			if(file.list().length>0) {
				return false;
			} else {
				return true;
			}

		} else {
			return true;
		}
	}

	public List<FindAppsByIdOutput> getApplicationByUser(UserEntity user)
	{
		Set<ApplicationuserEntity> appsSet = user.getApplicationuserSet();
		List<FindAppsByIdOutput> output = new ArrayList<FindAppsByIdOutput>();

		for(ApplicationuserEntity appUser : appsSet)
		{
			ApplicationuserEntity appUserEntity = _appUserManager.findById(new ApplicationuserId(appUser.getApplicationId(), user.getId()));
			if(appUserEntity!=null)
			{
				FindAppsByIdOutput obj = findById(appUser.getApplicationId());
				if(!output.stream().filter(o -> o.getId().equals(obj.getId())).findFirst().isPresent()) {
					output.add(obj);
				}
			}
		}
		return output;
	}

	//	public List<FindAppsByIdOutput> filterRevokedApps(List<FindAppsByIdOutput> list, Long userId, Boolean isWorkspaceAssigned)
	//	{
	//		Set set = new HashSet<>();
	//		list.removeIf(p -> !set.add(p.getId()));
	//		List<FindAppsByIdOutput> appsList = new ArrayList<>();
	//
	//		for(FindAppsByIdOutput app : list) {
	//
	//			ApplicationuserEntity appUser = _appUserManager.findById(new ApplicationuserId(app.getId(), userId));
	//
	//			if(isWorkspaceAssigned && appUser != null && appUser.getRevoked())
	//			{
	//				//				list.remove(app);
	//				appsList.add(app);
	//			}
	//			else if (!isWorkspaceAssigned && (appUser == null || appUser.getRevoked()))
	//			{
	//				//				list.remove(app);
	//				appsList.add(app);
	//			}
	//		}
	//		list.removeAll(appsList);
	//
	//		list.sort(Comparator.comparing(FindAppsByIdOutput::getCreatedDate).reversed());
	//		return list;
	//	}

	public List<FindAppsByIdOutput> filterRevokedApps(List<FindAppsByIdOutput> list, Long userId, Boolean isWorkspaceAssigned)
	{
		Set set = new HashSet<>();
		list.removeIf(p -> !set.add(p.getId()));
		List<FindAppsByIdOutput> appsList = new ArrayList<>();

		for(FindAppsByIdOutput app : list) {

			ApplicationuserEntity appUser = _appUserManager.findById(new ApplicationuserId(app.getId(), userId));

			if(appUser !=null && !appUser.getRevoked()) {
				appsList.add(app);
			}

			//			if(isWorkspaceAssigned && appUser != null && appUser.getRevoked())
			//			{
			//				//				list.remove(app);
			//				appsList.add(app);
			//			}
			//			else if (!isWorkspaceAssigned && (appUser == null || appUser.getRevoked()))
			//			{
			//				//				list.remove(app);
			//				appsList.add(app);
			//			}

		}
		//		list.removeAll(appsList);

		//		list.sort(Comparator.comparing(FindAppsByIdOutput::getCreatedDate).reversed());
		appsList.sort(Comparator.comparing(FindAppsByIdOutput::getCreatedDate).reversed());
		return appsList;
	}

	public List<FindAppsByIdOutput> fetchCreatedApps(List<FindAppsByIdOutput> list, Long userId)
	{
		List<FindAppsByIdOutput> appsList = new ArrayList<>();

		for(FindAppsByIdOutput app : list) {
			AppsEntity entity = _appsManager.findByIdAndCreatorId(app.getId(), userId);
			if(entity != null) {
				appsList.add(app);
			}
		}
		return appsList;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetWorkspaceOutput getWorkspace(Long appsId, Long tenantId) {

		AppsEntity foundApps = _appsManager.findByIdAndTenantId(appsId, tenantId);
		if (foundApps == null) {
			return null;
		}
		WorkspaceEntity re = _appsManager.getWorkspace(appsId, tenantId);
		return mapper.workspaceEntityToGetworkspaceOutput(re, foundApps);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindUserByIdOutput> getAvailableUserList(Long appId, Long creatorId,String search, Pageable pageable) throws Exception {
		UserEntity loggedInUser =  _userAppService.getUser();
		Page<UserEntity> foundUser = _appsManager.getAvailableUsersList(appId,loggedInUser.getOrganization().getId(),creatorId,search,pageable);
		List<UserEntity> userList = foundUser.getContent();
		Iterator<UserEntity> userIterator = userList.iterator();
		List<FindUserByIdOutput> output = new ArrayList<>();

		while (userIterator.hasNext()) {
			output.add(mapper.userEntityToGetAvailableUserOutput(userIterator.next()));
		}
		return output;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindUserByIdOutput> getUserList(Long appId, String search, Pageable pageable) throws Exception {
		UserEntity loggedInUser =  _userAppService.getUser();
		Page<UserEntity> foundUser = _appsManager.getUsersList(appId, loggedInUser.getOrganization().getId(),search,pageable);
		List<UserEntity> userList = foundUser.getContent();
		Iterator<UserEntity> userIterator = userList.iterator();
		List<FindUserByIdOutput> output = new ArrayList<>();

		while (userIterator.hasNext()) {
			output.add(mapper.userEntityToGetAvailableUserOutput(userIterator.next()));
		}
		return output;
	}

	public void checkUsersProperties(List<SearchFields> search) throws Exception {
		List<String> keysList = new ArrayList<String>();
		for (SearchFields obj : search) {
			keysList.add(obj.getFieldName());
		}
		_userAppService.checkProperties(keysList);
	}

	public BooleanBuilder search(SearchCriteria search) throws Exception {

		QAppsEntity apps= QAppsEntity.appsEntity;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}

			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			Map<String, String> joinColumn = search.getJoinColumns();
			if(joinColumn ==null) {
				joinColumn = new HashMap<String, String>();
			}

			UserEntity loggedInUser =  _userAppService.getUser();
			joinColumn.put("tenantId", loggedInUser.getOrganization().getId().toString());
			return searchKeyValuePair(apps, map,joinColumn);

		}
		return null;
	}

	public void checkProperties(List<String> list) throws Exception {
		for (int i = 0; i < list.size(); i++) {
			if(!(
					list.get(i).replace("%20","").trim().equals("authenticationType") ||
					list.get(i).replace("%20","").trim().equals("caching") ||
					list.get(i).replace("%20","").trim().equals("createdDate") ||
					list.get(i).replace("%20","").trim().equals("description") ||
					list.get(i).replace("%20","").trim().equals("emailTemplateBuilder") ||
					list.get(i).replace("%20","").trim().equals("entityHistory") ||
					list.get(i).replace("%20","").trim().equals("id") ||
					list.get(i).replace("%20","").trim().equals("scheduler") ||
					list.get(i).replace("%20","").trim().equals("name") ||
					list.get(i).replace("%20","").trim().equals("workspaceId") ||
					list.get(i).replace("%20","").trim().equals("creatorId") ||
					list.get(i).replace("%20","").trim().equals("tenantId") ||
					list.get(i).replace("%20","").trim().equals("processAdminApp") ||
					list.get(i).replace("%20","").trim().equals("processManagement") 

					)) 
			{
				throw new Exception("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}

	public BooleanBuilder searchKeyValuePair(QAppsEntity apps, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();

		for (Map.Entry<String, SearchFields> details : map.entrySet()) {

			if(details.getKey().replace("%20","").trim().equals("createdDate")) {
				if(details.getValue().getOperator().equals("equals") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and(apps.createdDate.eq(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and(apps.createdDate.ne(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
					Date startDate= SearchUtils.stringToDate(details.getValue().getStartingValue());
					Date endDate= SearchUtils.stringToDate(details.getValue().getEndingValue());
					if(startDate!=null && endDate!=null)	 
						builder.and(apps.createdDate.between(startDate,endDate));
					else if(endDate!=null)
						builder.and(apps.createdDate.loe(endDate));
					else if(startDate!=null)
						builder.and(apps.createdDate.goe(startDate));  
				}

			}
			if(details.getKey().replace("%20","").trim().equals("description")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(apps.description.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(apps.description.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(apps.description.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("emailTemplateBuilder")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(apps.emailTemplateBuilder.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(apps.emailTemplateBuilder.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			}
			if(details.getKey().replace("%20","").trim().equals("entityHistory")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(apps.entityHistory.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(apps.entityHistory.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			}
			if(details.getKey().replace("%20","").trim().equals("scheduler")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(apps.scheduler.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(apps.scheduler.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			}
			if(details.getKey().replace("%20","").trim().equals("name")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(apps.name.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(apps.name.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(apps.name.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("processAdminApp")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(apps.processAdminApp.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(apps.processAdminApp.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			}
			if(details.getKey().replace("%20","").trim().equals("processManagement")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(apps.processManagement.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(apps.processManagement.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			}

		}

		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
			if(joinCol != null && joinCol.getKey().equals("creatorId")) {
				builder.and(apps.user.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}

		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
			if(joinCol != null && joinCol.getKey().equals("tenantId")) {
				builder.and(apps.organization.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}

		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
			if(joinCol != null && joinCol.getKey().equals("workspaceId")) {
				builder.and(apps.workspace.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}

		return builder;
	}

	public Map<String,String> parseAppsJoinColumn(String keysString) {

		Map<String,String> joinColumnMap = new HashMap<String,String>();
		joinColumnMap.put("workspaceId", keysString);
		return joinColumnMap;
	}

	public String getValidSchema(Map<String, String> connectionInfo, String schema) throws InvalidInputException
	{
		if(connectionInfo.get("database").equalsIgnoreCase("mysql")) {
			return null;
		}
		else if (connectionInfo.get("database").equalsIgnoreCase("oracle")) {
			return connectionInfo.get("username").toString();
		}
		else if(StringUtils.isNotBlank(schema) && !schema.contains(",") &&
				(connectionInfo.get("database").equalsIgnoreCase("sqlserver")
						|| connectionInfo.get("database").equalsIgnoreCase("postgresql")
						|| connectionInfo.get("database").equalsIgnoreCase("h2")))
			return schema;
		else
			throw new InvalidInputException("Schema name is not valid");
	}

	public AppsEntity getAppEntity(GenerationInfo info, UserEntity user) {

		AppsEntity app = mapper.generationInfoToAppsEntity(info);
		if(info.getUpgrade()) {
			app.setId(info.getAppId());
			app.setVersion(_appsManager.findByIdAndTenantId(info.getAppId(), info.getTenantId()).getVersion());
		}

		app.setOrganization(_organizationManager.findById(info.getTenantId()));
		app.setWorkspace(_workspaceManager.findByIdAndTenantId(info.getWorkspaceId(), info.getTenantId()));
		app.setUser(user);

		ObjectMapper objectMapper = new ObjectMapper();
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);

		JSONObject jsonObj;
		String str= "";
		try {
			str = objectMapper.writeValueAsString(info.getAuthenticationInfo());
			JSONParser parser = new JSONParser();
			jsonObj = (JSONObject) parser.parse(str);
			app.setAuthenticationInfoObj(jsonObj);

			str = objectMapper.writeValueAsString(info.getEntitiesFieldsForFrontend());
			parser = new JSONParser();
			jsonObj = (JSONObject) parser.parse(str);
			app.setEntitiesFieldsForFrontendObj(jsonObj);

			str = objectMapper.writeValueAsString(info.getDescriptiveFieldMapping());
			parser = new JSONParser();
			jsonObj = (JSONObject) parser.parse(str);
			app.setDescriptiveFieldMappingObj(jsonObj);

			str = objectMapper.writeValueAsString(info.getSortFieldMapping());
			parser = new JSONParser();
			jsonObj = (JSONObject) parser.parse(str);
			app.setSortFieldMappingObj(jsonObj);

			str = objectMapper.writeValueAsString(info.getExcludeEntitiesForFrontendComponent());
			parser = new JSONParser();
			jsonObj = new JSONObject();
			jsonObj.put("excludeEntities", (JSONArray) parser.parse(str));
			app.setExcludeEntitiesObj(jsonObj);

			str = objectMapper.writeValueAsString(info.getExcludeEntitiesForBackend());
			parser = new JSONParser();
			jsonObj = new JSONObject();
			jsonObj.put("excludeEntitiesForBackend", (JSONArray) parser.parse(str));
			app.setExcludeEntitiesForBackendObj(jsonObj);
			
			str = objectMapper.writeValueAsString(info.getExcludeEntitiesAppServiceForBackend());
			parser = new JSONParser();
			jsonObj = new JSONObject();
			jsonObj.put("excludeEntitiesAppServiceForBackend", (JSONArray) parser.parse(str));
			app.setExcludeEntitiesAppServiceForBackendObj(jsonObj);

			str = objectMapper.writeValueAsString(info.getExistingEntities());
			parser = new JSONParser();
			jsonObj = (JSONObject) parser.parse(str);
			app.setExistingEntitiesList(jsonObj);

			str = objectMapper.writeValueAsString(info.getByteFieldsMapping());
			parser = new JSONParser();
			jsonObj = (JSONObject) parser.parse(str);
			app.setByteFieldsMappingObj(jsonObj);

			str = objectMapper.writeValueAsString(info.getCustomPrimaryKeyMap());
			parser = new JSONParser();
			jsonObj = (JSONObject) parser.parse(str);
			app.setCustomPrimaryKeyMapObj(jsonObj);

		} catch (JsonProcessingException | ParseException e) {
			e.printStackTrace();
		}
		//		AuthenticationInfo authInfo = info.getAuthenticationInfo();
		//		app.setAuthenticationType(authInfo.getAuthenticationType().toString());
		//		if(authInfo != null) {
		//			app.setIsDefaultAuthTable(true);
		//			if(authInfo.getUserOnly() != null) {
		//				app.setUserOnly(authInfo.getUserOnly());
		//			} else {
		//				app.setUserOnly(false);
		//			}
		//			String authTable = authInfo.getAuthenticationTable();
		//			if(!StringUtils.isEmpty(authTable)) {
		//				app.setIsDefaultAuthTable(false);
		//				app.setAuthTable( authTable.length() > 1 ? authTable.substring(0, 1).toUpperCase() + authTable.substring(1): authTable.toUpperCase());
		//				for(Map.Entry<String,String> item : authInfo.getAuthenticationFieldMapping().entrySet())
		//				{
		//					if(item.getKey().equals("UserName")) {
		//						app.setAuthUserName(item.getValue());
		//					}
		//					if(item.getKey().equals("Password")) {
		//						app.setAuthPassword(item.getValue());
		//					}
		//					if(item.getKey().equals("IsActive")) {
		//						app.setAuthIsactive(item.getValue());
		//					}
		//					if(item.getKey().equals("IsEmailConfirmed")) {
		//						app.setAuthIsEmailConfirmed(item.getValue());
		//					}
		//				}
		//			}
		//
		//			if(authInfo.getAuthenticationType().equals(AuthenticationType.LDAP)) {
		//				Map<String,String> prop = authInfo.getProperties();
		//
		//				for(Map.Entry<String, String> item : prop.entrySet()) {
		//					if(item.getKey().equals("fastCode.ldap.contextsourceurl")) {
		//						app.setLdapContextsourceurl(item.getValue());
		//					}
		//					else if(item.getKey().equals("fastCode.ldap.manager.dn")) {
		//						app.setLdapManagerdn(item.getValue());
		//					}
		//					else if(item.getKey().equals("fastCode.ldap.manager.password")) {
		//						app.setLdapManagerpassword(item.getValue());
		//					}
		//					else if(item.getKey().equals("fastCode.ldap.usersearchbase")) {
		//						app.setLdapUsersearchbase(item.getValue());
		//					}
		//					else if(item.getKey().equals("fastCode.ldap.usersearchfilter")) {
		//						app.setLdapUsersearchfilter(item.getValue());
		//					}
		//					else if(item.getKey().equals("fastCode.ldap.roleprefix")) {
		//						app.setLdapRoleprefix(item.getValue());
		//					}
		//					else if(item.getKey().equals("fastCode.ldap.groupsearchbase")) {
		//						app.setLdapGroupsearchbase(item.getValue());
		//					}
		//					else if(item.getKey().equals("fastCode.ldap.groupsearchfilter")) {
		//						app.setLdapGroupsearchfilter(item.getValue());
		//					}
		//					else if(item.getKey().equals("fastCode.ldap.logon.name")) {
		//						app.setLdapLogonname(item.getValue());
		//					}
		//
		//				}
		//			}
		//		}

		if(info.getScheduler()!=null)
			app.setScheduler(info.getScheduler());
		if(info.getEmailTemplateBuilder()!=null)
			app.setEmailTemplateBuilder(info.getEmailTemplateBuilder());
		if(info.getEntityHistory()!=null)
			app.setEntityHistory(info.getEntityHistory());
		if(info.getAuditTrail()!=null)
			app.setAuditTrail(info.getAuditTrail());
		if(info.getEncryption()!=null)
			app.setEncryption(info.getEncryption());
		if(info.getTestCases() !=null)
			app.setTestCases(info.getTestCases());
		if(info.getProcessManagement() !=null) {
			app.setProcessManagement(info.getProcessManagement());
			if(info.getProcessManagement())
				app.setProcessAdminApp(info.getProcessAdminApp());
			else
				app.setProcessAdminApp(false);
		}
		app.setCreatedDate(new Date());

		return app;
	}

	public GenerationInfo processGenerationInfo(GenerationInfo info) throws Exception {

		AppsEntity app = new AppsEntity();

		if(info.getUpgrade() != null) {
			if(info.getUpgrade()) {
				app = _appsManager.findByIdAndTenantId(info.getAppId(), info.getTenantId());

				ObjectMapper objectMapper = new ObjectMapper();
				objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);

				String str="";
				try {
					str = objectMapper.writeValueAsString(app.getExistingEntitiesList());
					Map<String,String> existingEntities = objectMapper.readValue(str, Map.class);

					info.setExistingEntities(existingEntities);

//					str = objectMapper.writeValueAsString(app.getCustomPrimaryKeyMapObj());
//					if(!str.isEmpty()) {
//						Map<String, List<FieldDetails>> existingPkMapping = objectMapper.readValue(str, Map.class);
//						info.setCustomPrimaryKeyMap(existingPkMapping);
//					}
//
//					str = objectMapper.writeValueAsString(app.getByteFieldsMappingObj());
//					if(!str.isEmpty()) {
//						Map<String, Map<String, ByteMappingEnum>> existingByteMapping = objectMapper.readValue(str, Map.class);
//						info.setByteFieldsMapping(existingByteMapping);
//					}

					str = objectMapper.writeValueAsString(app.getAuthenticationInfoObj());
					AuthenticationInfo authData = objectMapper.readValue(str, AuthenticationInfo.class);
					Map<String, String> authMapping = authData.getAuthenticationFieldMapping();
					if(app.getRegistration() && !info.getRegistration()) {
						authMapping.remove("IsEmailConfirmed");
					}
					if(!app.getRegistration() && info.getRegistration()) {
						Map<String,String> infoAuthMap = info.getAuthenticationInfo().getAuthenticationFieldMapping();
						if(infoAuthMap.containsKey("IsEmailConfirmed")) {
							authMapping.put("IsEmailConfirmed", infoAuthMap.get("IsEmailConfirmed"));
						}
						else {
							throw new InvalidInputException("IsEmailConfirmed field mapping is required");
						}
					}

					authData.setAuthenticationFieldMapping(authMapping);
					info.setAuthenticationInfo(authData);
				} catch (JsonProcessingException e) {
					e.printStackTrace();
				} catch (IOException e) {
					e.printStackTrace();
				}
			}

		} else {
			throw new Exception("Upgrade should not be null");
		}

		if(info.getGenerationType() != null) {
			if(!info.getGenerationType().equalsIgnoreCase("backend")){
				info.setGenerationType("all");
			}
		} else {
			throw new Exception("Generation type should not be null");
		}

		AuthenticationInfo authInfo = info.getAuthenticationInfo();

		if(authInfo != null) {
			if(authInfo.getAuthenticationType() !=null) {
				if(authInfo.getAuthenticationType().equals(AuthenticationType.NONE)) {
					info.setProcessManagement(false);
					info.setEntityHistory(false);
					info.setAuditTrail(false);
					info.setRegistration(false);
					info.setReporting(false);
					authInfo.setAuthenticationTable(null);
				}

				if(authInfo.getAuthenticationType().equals(AuthenticationType.LDAP)) {
					if(!info.getUpgrade()) {
						authInfo.setIsUsers(authInfo.getUserOnly());
						//	authInfo.setUserOnly(true);
					}
				}
			}
			else 
				throw new Exception("Authentication Type should not be null");

			if(authInfo.getUserOnly() == null) {
				authInfo.setUserOnly(false);
				info.setAuthenticationInfo(authInfo);
			}
			String authTable = authInfo.getAuthenticationTable();
			if(StringUtils.isEmpty(authTable)) {
				authInfo.setAuthenticationTable(null);
				info.setAuthenticationInfo(authInfo);
			}
		}

		return info;
	}

	@Async
	public void generateBaseAppAndRunReverseMapping(CreateAppsInput apps, Long taskId) {

		UpdateTaskInput input = new UpdateTaskInput();
		input.setId(taskId);
		input.setType("REVERSE_MAPPING");
		input.setVersion(Long.valueOf(0));
		input.setStepName("inputAndDependencies");
		input.setTenantId(apps.getTenantId());
		apps.setIsOnline(Boolean.valueOf(env.getProperty("fastCode.isOnline")));

		gitRepositoryManager.setDestinationPath(apps.getDestinationPath() + "/" + apps.getName());
		String branchName = apps.getUpgrade()? gitRepositoryManager.getCurrentBranch() : "";

		try {
			//apps.setDestinationPath(validateDestinationPath(apps.getDestinationPath(), apps.getIsOnline()));
			hasUncommittedChanges(apps.getUpgrade(),apps.getIsOnline(), apps.getDestinationPath().concat("/" +apps.getName()));

			if(!StringUtils.isBlank(apps.getGitProvider()) && !StringUtils.isBlank(apps.getGitCompany()))
			{
				GitProvider provider = isValidProvider(apps.getGitProvider());
				if(!StringUtils.isBlank(apps.getRepositoryName()) ) {

					checkIfRepositoryExists(apps.getGitCompany(),apps.getRepositoryName(), apps.getUpgrade(), provider, apps.getTenantId());
					if(apps.getUpgrade() && !StringUtils.isBlank(apps.getGitProvider()) && !StringUtils.isBlank(apps.getGitCompany())) {
						if(!gitRepositoryManager.getLatestFromOrigin(branchName)) {
							logHelper.getLogger().info("Unable to get latest code from remote.");
							throw new InvalidInputException("Unable to get latest code from remote.");
						}
					}
				}
				else {
					if(apps.getIsOnline() && apps.getUpgrade())
					{
						logHelper.getLogger().info("Repository name should not be null");
						throw new InvalidInputException("Repository name should not be null");
					}
				}
			}
		}
		catch(Exception e)
		{
			input.setDescription(e.getMessage());
			input.setStatus("FAILED");
			_taskAppService.update(taskId, input);
			return;
		}

		WorkspaceEntity workspace = _workspaceManager.findByIdAndTenantId(apps.getWorkspaceId(), apps.getTenantId());
		if(workspace == null)
		{
			input.setDescription("Provided workspaceId is not valid");
			input.setStatus("FAILED");
			_taskAppService.update(taskId, input);
			return;
		}

		//		if(!apps.getUpgrade()) {
		//			Boolean isAppExists = checkAppExistsByAppNameInWorkspace(apps.getWorkspaceId(),apps.getName());
		//			if(!isAppExists)
		//			{
		//				input.setDescription("Provided appName already exists in this workspace");
		//				input.setStatus("FAILED");
		//				_taskAppService.update(taskId, input);
		//				return;
		//			}
		//		}

		apps.setArtifactId(apps.getArtifactId().toLowerCase());
		apps.setGroupId(apps.getGroupId().toLowerCase());
		apps.setDestinationPath(apps.getDestinationPath());

		Map<String,String> connectionProps = entityGeneratorUtils.parseConnectionString(apps);
		try {
			getValidSchema(connectionProps,apps.getSchema());
		} catch (InvalidInputException e1) {
			input.setDescription("Schema name is not valid");
			input.setStatus("FAILED");
			_taskAppService.update(taskId, input);
			return;
		}

		//		if(!dependenciesIdentifier.testConnection(connectionProps)) {
		//			input.setDescription("Database info is not valid");
		//			input.setStatus("FAILED");
		//			_taskAppService.update(taskId, input);
		//			return;
		//		}

		branchName = modulesGenerator.getSourceBranch(apps.getUpgrade());

		if(apps.getUpgrade()) {
			AppsEntity appEntity = _appsManager.findByIdAndTenantId(apps.getAppId(), apps.getTenantId());
			appEntity.setSourceBranch(branchName);
			_appsManager.update(appEntity);
		}

		Boolean isGenerated = modulesGenerator.generateBaseApp(apps.getDestinationPath().concat("/"+ apps.getName()), apps.getGroupId(), apps.getArtifactId().toLowerCase(), apps.getDescription(), taskId, apps.getTenantId(), apps.getUpgrade());
		if(!isGenerated) {
			return;
		}

		input.setStepName("reverseMapping");
		input.setDescription("Running reverse mapping tool.");
		input.setStatus("RUNNING");
		_taskAppService.update(taskId, input);

		try {
			apps.setSchema(getValidSchema(connectionProps,apps.getSchema()));
			isGenerated = entityGenerator.generateOpenJpaEntities(connectionProps, apps.getSchema(), apps.getGroupId().concat("." +apps.getArtifactId()), apps.getDestinationPath().concat("/"+ apps.getName()).concat("/" + apps.getArtifactId()), apps.getCustomPrimaryKeyMap());
		} catch (Exception e) {
			input.setDescription(e.getMessage());
			input.setStatus("FAILED");
			_taskAppService.update(taskId, input);
			return;
		}

		if(!isGenerated) {
			input.setDescription("Unable to generate Code");
			input.setStatus("FAILED");
			_taskAppService.update(taskId, input);
			return;
		}

		input.setDescription("Reverse mapping tool has run and all the schema information has been fetched.");
		input.setStatus("COMPLETED");
		_taskAppService.update(taskId, input);

	}

	public String validateDestinationPath(String destPath, Boolean isOnline) throws InvalidInputException
	{

		if(isOnline == null) {
			isOnline = false;
		}

		if(isOnline)
		{
			return env.getProperty("fastCode.onlineGenerator.destinationPath") ; 	
		}
		else if(!isOnline && StringUtils.isBlank(destPath))
		{
			logHelper.getLogger().info("\n  Destination path is not valid ");
			throw new InvalidInputException("Destination path is not valid");
		}	
		else
			return destPath;

	}

	public void hasUncommittedChanges(Boolean upgrade, Boolean isOnline, String destPath) throws InvalidInputException
	{
		//		if(!isOnline && upgrade)
		if(upgrade)
		{
			gitRepositoryManager.setDestinationPath(destPath);
			if(gitRepositoryManager.hasUncommittedChanges()) {
				logHelper.getLogger().info("\nGit has uncommitted changes. ");
				throw new InvalidInputException("\nGit has uncommitted changes. ");
			}
		}
	}

	public GitProvider isValidProvider(String gitProvider) throws Exception
	{
		try {
			GitProvider provider = GitProvider.getGitProviderByValue(gitProvider).
					orElseThrow(() -> new InvalidInputException("No git provider"));
			return provider;
		} catch (InvalidInputException e) {
			throw new InvalidInputException("Git provider is not valid");
		}
	}

	public Boolean checkIfRepositoryExists(String gitCompany,String repoName, Boolean upgrade, GitProvider provider, Long tenantId) throws InvalidInputException
	{

		//GitCompanyEntity company = gitCompanyRepository.findByCompanyNameAndTenantId(gitCompany, tenantId);
		GitAccountEntity gitAccount= gitAccountRepository.findByProviderNameAndCompanyAccountAndTenantId(provider.getValue(), true, tenantId);
		if(gitAccount == null)
		{
			logHelper.getLogger().info("Git Account not found. ");
			throw new InvalidInputException("Git Account not found.");
		}
		else
		{
			GitCompanyEntity company = gitCompanyRepository.findByCompanyNameAndGitAccountAndTenantId(gitCompany, gitAccount.getId(), tenantId);
			if(company == null)
				throw new EntityNotFoundException("No git account found against company " + gitCompany);

		}

		if(provider.equals(GitProvider.GITHUB))
		{
			try {
				GitHub gitHub = githubService.getConnection(gitAccount);
				gitHub.getRepository(gitCompany + "/" + repoName);

				if(!upgrade) {
					logHelper.getLogger().info("Repository exists ! Upgrade should be true ");
					throw new InvalidInputException("Repository exists ! Upgrade should be true");

				}

				logHelper.getLogger().info("Repository exists ");
			} catch(IOException e) {

				logHelper.getLogger().info("Repository does not exists ");
				if(upgrade) {

					logHelper.getLogger().info("Repository does not exists ! Upgrade should be false ");
					throw new InvalidInputException("Repository does not exists ! Upgrade should be false");
				}

			}

			catch (Exception e) {
				logHelper.getLogger().info(" Error during generation: " + e.getMessage());
				throw new InvalidInputException (" Error during generation: " + e.getMessage());
			}
		}
		else if(provider.equals(GitProvider.GITLAB))
		{
			try {
				GitlabAPI gitlab = gitlabService.getConnection(gitAccount);
				gitlab.getProject(gitCompany,repoName);
				if(!upgrade) {
					logHelper.getLogger().info("Repository exists ! Upgrade should be true ");
					throw new InvalidInputException("Repository exists ! Upgrade should be true");

				}

				logHelper.getLogger().info("Repository exists ");

			} catch(IOException e) {
				logHelper.getLogger().info("Repository does not exists ");
				if(upgrade) {

					logHelper.getLogger().info("Repository does not exists ! Upgrade should be false ");
					throw new InvalidInputException("Repository does not exists ! Upgrade should be false");
				}

			}
			catch (Exception e) {
				logHelper.getLogger().info(" Error during generation: " + e.getMessage());
				throw new InvalidInputException (" Error during generation: " + e.getMessage());
			}

		}
		return true;
	}

	public CreateTaskOutput createReverseMappingTask(Long tenantId)
	{
		CreateTaskInput taskInput = new CreateTaskInput();
		taskInput.setDescription("Running reverse mapping tool to fetch schema information");
		taskInput.setType("REVERSE_MAPPING");
		taskInput.setStatus("RUNNING");
		taskInput.setStepName("inputAndDependencies");
		taskInput.setTenantId(tenantId);

		CreateTaskOutput taskOutput = _taskAppService.create(taskInput);
		return taskOutput;
	}

	public CreateTaskOutput createDbValidationTask(Long tenantId)
	{
		CreateTaskInput taskInput = new CreateTaskInput();
		taskInput.setDescription("Database validation");
		taskInput.setType("DB_VALIDATION");
		taskInput.setStatus("RUNNING");
		taskInput.setStepName("dbValidation");
		taskInput.setTenantId(tenantId);

		CreateTaskOutput taskOutput = _taskAppService.create(taskInput);
		return taskOutput;
	}

	@Async
	public void validateDatabaseInfo(Long taskId,GenerationInfo info, Long tenantId)  {

		HashMap<String, Object> resp = new HashMap<String, Object>();
		Map<String, String> connectionProps = entityGeneratorUtils.parseConnectionString(info);
		try {
			getValidSchema(connectionProps,info.getSchema());
		} catch (InvalidInputException e1) {
			resp.put("invalidDbInfo", true);
			//	return new ResponseEntity(resp, HttpStatus.OK);
		}

		UpdateTaskInput input = new UpdateTaskInput();
		input.setAppId(info.getAppId());
		input.setId(taskId);
		input.setStatus("RUNNING");
		input.setType("DB_VALIDATION");
		input.setTenantId(tenantId);

		if(!dependenciesIdentifier.testConnection(connectionProps)) {
			resp.put("invalidDbInfo", true);
			//	return new ResponseEntity(resp, HttpStatus.OK);
		}

		try {
			if(info.getDatasourceType().equalsIgnoreCase("postgresql") 
					|| info.getDatasourceType().equalsIgnoreCase("mysql")) {
				//				List<String> tablesWithoutPrimaryKey = validator.doAllTablesHavePrimaryKeys(connectionProps.get("url"), info.getJdbcUsername(), info.getJdbcPassword(), info.getDatabaseName(), info.getSchema(), info.getDatasourceType());
				//
				//				if(!tablesWithoutPrimaryKey.isEmpty()) {
				//					resp.put("tablesWithoutPrimaryKeys",  tablesWithoutPrimaryKey);
				//				}

				List<String> tablesList = validator.getAllTablesFromSchema(connectionProps.get("url"), info.getJdbcUsername(), info.getJdbcPassword(), info.getDatabaseName(), info.getSchema(), info.getDatasourceType());
				List<String> invalidPkTablesList = new ArrayList<String>();
				List<String> invalidRelation = new ArrayList<String>();
				List<String> tablesHavingVersionCol = new ArrayList<String>();

				Map<String, List<String>> invalidTypes = new HashMap<String, List<String>>();

				for(String tableName : tablesList) {
					Boolean isDatepk = validator.areDateTimeTypesAPartOfPrimaryKey(connectionProps.get("url"), info.getJdbcUsername(), info.getJdbcPassword(), tableName, info.getDatabaseName(), info.getSchema(), info.getDatasourceType());
					if(isDatepk) {
						invalidPkTablesList.add(tableName);
					}

					String allfkarepks = validator.areAllForeignKeysPrimaryKeys(connectionProps.get("url"), info.getJdbcUsername(), info.getJdbcPassword(), tableName, info.getDatabaseName(), info.getSchema(), info.getDatasourceType());
					if(allfkarepks != null) {
						invalidRelation.add(allfkarepks +"-"+ tableName);
					}

					List<String> notsupportedTypes = validator.areAllColumnsOfSupportedTypes(connectionProps.get("url"), info.getJdbcUsername(), info.getJdbcPassword(), tableName, info.getDatabaseName(), info.getSchema(), info.getDatasourceType());
					if(!notsupportedTypes.isEmpty()) {
						invalidTypes.put(tableName,notsupportedTypes);
					}	

					if(!info.getUpgrade()) {
						Boolean isVerisonColExists = validator.isVersionColumnExists(connectionProps.get("url"), info.getJdbcUsername(), info.getJdbcPassword(), tableName,info.getDatabaseName(), info.getSchema(), info.getDatasourceType());
						if(isVerisonColExists) {
							tablesHavingVersionCol.add(tableName);
						}
					}

					if(info.getUpgrade()) {
						//	UserEntity loggedInUser = userService.getUser();
						FindAppsByIdOutput output = findByIdAndTenantId(Long.valueOf(info.getAppId()), tenantId);
						Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", info.getAppId())));

						ObjectMapper objectMapper = new ObjectMapper();
						objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);

						String str = objectMapper.writeValueAsString(output.getExistingEntitiesList());
						Map<String,String> existingEntities = objectMapper.readValue(str, Map.class);

						info.setExistingEntities(existingEntities);

						str = objectMapper.writeValueAsString(output.getAuthenticationInfoObj());
						AuthenticationInfo authData = objectMapper.readValue(str, AuthenticationInfo.class);

						List<String> excludeTables = new ArrayList<String>();
						if(authData.getAuthenticationTable() !=null ) {
							String authTable = info.getExistingEntities().get(authData.getAuthenticationTable());
							excludeTables=validator.excludeTablesList(authTable, authData.getAuthenticationType());
						}
						else {
							excludeTables=validator.excludeTablesList(authData.getAuthenticationTable(),authData.getAuthenticationType());
						}
						if(!info.getExistingEntities().containsValue(tableName) && !excludeTables.contains(tableName)) {
							Boolean isVerisonColExists = validator.isVersionColumnExists(connectionProps.get("url"), info.getJdbcUsername(), info.getJdbcPassword(), tableName,info.getDatabaseName(), info.getSchema(), info.getDatasourceType());

							if(isVerisonColExists) {
								tablesHavingVersionCol.add(tableName);
							}
						}
					}
				}

				if(!invalidPkTablesList.isEmpty()) {
					resp.put("invalidPrimaryKeys", invalidPkTablesList);
				}
				if(!invalidRelation.isEmpty()) {
					resp.put("invalidRelation", invalidRelation);
				}
				if(!invalidTypes.isEmpty()) {
					resp.put("unSupportedTypes", invalidTypes);
				}
				if(!tablesHavingVersionCol.isEmpty()) {
					resp.put("tablesHavingVersionColumn", tablesHavingVersionCol);
				}

				//Map<String, List<String>>
				if(info.getDatasourceType().equalsIgnoreCase("postgresql")) {
					Map<String,List<String>> invalidEnums =  validator.isInvalidEnum(connectionProps.get("url"), info.getJdbcUsername(), info.getJdbcPassword(),info.getSchema());
					if(!invalidEnums.isEmpty()) {
						resp.put("tablesHavingEnumsFromOtherSchemas", invalidEnums); 
					}
				}

				if(resp.isEmpty()) {
					System.out.println("empty response ");
					List<String> noPktablesList = primaryKeyHandler.getTablesWithNoPrimaryKey(connectionProps.get("url"), info.getJdbcUsername(), info.getJdbcPassword(),info.getDatabaseName(), info.getSchema(), info.getDatasourceType());
					if(!noPktablesList.isEmpty()) {
						Map<String, List<FieldDetails>> fieldDetailsMap = primaryKeyHandler.getFieldDetailsOfSchemaList(noPktablesList, connectionProps.get("url"), info.getJdbcUsername(), info.getJdbcPassword(),info.getDatabaseName(), info.getSchema(), info.getDatasourceType());
						if(fieldDetailsMap == null) {
							resp.put("noPrimaryKeyTablesDetailsError", "Unable to connect to database");	
						} else {
							resp.put("noPrimaryKeyTablesDetails", fieldDetailsMap);		
						}
					}
				}
			}
		} catch (IOException | InvalidInputException | SQLException e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
			input.setDescription(e.getMessage());
			input.setStatus("FAILED");
			_taskAppService.update(taskId, input);
			return;
		} 

		input.setDescription("Database validated successfully.");
		input.setStatus("COMPLETED");
		input.setResponse(resp);
		_taskAppService.update(taskId, input);

	}

	public CreateTaskOutput createGenerateCodeTask(Long tenantId)
	{
		CreateTaskInput taskInput = new CreateTaskInput();
		taskInput.setDescription("Generating code.");
		taskInput.setType("CODE_GENERATION");
		taskInput.setStatus("RUNNING");
		taskInput.setTenantId(tenantId);
		//		taskInput.setAppId(appId);
		CreateTaskOutput taskOutput = _taskAppService.create(taskInput);
		return taskOutput;
	}

	@Async
	public void generateCode(Long taskId, GenerationInfo info, UserEntity user) throws Throwable {
		info.setTenantId(user.getOrganization().getId());
		info = processGenerationInfo(info);

		UpdateTaskInput input = new UpdateTaskInput();
		input.setAppId(info.getAppId());
		input.setId(taskId);
		input.setStatus("RUNNING");
		input.setType("CODE_GENERATION");
		input.setTenantId(user.getOrganization().getId());

		Boolean isGenerated = null;

		//	gitRepositoryManager.setDestinationPath(info.getDestinationPath() + "/" + info.getName());
		//	String branchName = modulesGenerator.getSourceBranch(info.getUpgrade());

		try {
			if(info.getUpgrade()) {
				AppsEntity appEntity = _appsManager.findByIdAndTenantId(info.getAppId(), info.getTenantId());
				isGenerated = modulesGenerator.generateAllCode(info, taskId, appEntity.getSourceBranch(), appEntity);
			}
			else {
				isGenerated = modulesGenerator.generateAllCode(info, taskId, "", null);
			}

		} catch (Exception e) {
			e.printStackTrace();
			input.setDescription(e.getMessage());
			input.setStatus("FAILED");
			_taskAppService.update(taskId, input);
			return;
		}

		AppsEntity app = getAppEntity(info, user);
		app=_appsManager.create(app);

		input.setAppId(app.getId());
		input.setDescription("Code is generated successfully.");
		input.setStatus("COMPLETED");
		_taskAppService.update(taskId, input);
	}

	@Async
	public void generateCodeOnGit(Long taskId, GitGenerationInfo gitInfo, UserEntity user) throws Throwable {
		gitInfo.getGenerationInfo().setTenantId(user.getOrganization().getId());
		gitInfo.setGenerationInfo(processGenerationInfo(gitInfo.getGenerationInfo()));

		//	GitCompanyEntity gitCompany = gitCompanyRepository.findByCompanyNameAndTenantId(gitInfo.getGitCompany(), user.getOrganization().getId());
		GitAccountEntity gitAccount = gitAccountRepository.findByProviderNameAndCompanyAccountAndTenantId(gitInfo.getGitProvider().toLowerCase(), true, user.getOrganization().getId());
		if(gitAccount == null)
		{
			throw new EntityNotFoundException("No git account found.");
		}
		else {
			GitCompanyEntity gitCompany = gitCompanyRepository.findByCompanyNameAndGitAccountAndTenantId(gitInfo.getGitCompany(), gitAccount.getId(), user.getOrganization().getId());
			if(gitCompany == null)
				throw new EntityNotFoundException("No git account found against company " + gitInfo.getGitCompany());
		}

		UpdateTaskInput input = new UpdateTaskInput();
		input.setId(taskId);
		input.setStatus("RUNNING");
		input.setType("CODE_GENERATION");
		input.setTenantId(user.getOrganization().getId());

		//		if(gitInfo.getRepositoryName() !=null && !gitInfo.getRepositoryName().isEmpty()) {
		//			contentReader.copyFileFromJar("templates/.gitpod.Dockerfile", gitInfo.getGenerationInfo().getDestinationPath() + "/" + gitInfo.getGenerationInfo().getName() + "/.gitpod.Dockerfile");
		//			contentReader.copyFileFromJar("templates/.gitpod.yml", gitInfo.getGenerationInfo().getDestinationPath() + "/" + gitInfo.getGenerationInfo().getName() + "/.gitpod.yml");
		//		}

		Boolean isGenerated = null;
		try {
			if(gitInfo.getGenerationInfo().getUpgrade()) {
				AppsEntity appEntity = _appsManager.findById(gitInfo.getGenerationInfo().getAppId());
				isGenerated = modulesGenerator.generateAllCode(gitInfo.getGenerationInfo(), taskId, appEntity.getSourceBranch(), appEntity);
			}
			else {
				isGenerated = modulesGenerator.generateAllCode(gitInfo.getGenerationInfo(), taskId, "", null);
			}	

			//			if(gitInfo.getGenerationInfo().getUpgrade()) {
			//				String command = "git diff --name-only --diff-filter=U";
			//				String result = commandUtils.runProcess(command, gitInfo.getGenerationInfo().getDestinationPath() + "/" + gitInfo.getGenerationInfo().getName());
			//				if(result != null && !result.isEmpty()) {
			//					input.setSubType("Conflicts");
			//					input.setDescription("Upgraded Application has conflicts. ");
			//					input.setStatus("FAILED");
			//					_taskAppService.update(taskId, input);
			//					return;
			//				}
			//			}
		} catch (Exception e) {
			input.setDescription("An internal error has occurred. " + e.getMessage());
			input.setStatus("FAILED");
			_taskAppService.update(taskId, input);
			return;
		}

		if(!isGenerated) {
			input.setDescription("Unable to update git.");
			input.setStatus("FAILED");
			_taskAppService.update(taskId, input);
			return;
		}

		AppsEntity app = getAppEntity(gitInfo.getGenerationInfo(), user);
		app.setGitCompany(gitInfo.getGitCompany());
		app.setGitProvider(gitInfo.getGitProvider());
		app.setRepositoryName(gitInfo.getRepositoryName());
		app = _appsManager.create(app);

		input.setDescription("Committing and Uploading the generated application to github/gitlab");
		_taskAppService.update(taskId, input);

		try {

			modulesGenerator.checkGitProviderAndCreateRepository(gitAccount, gitInfo);

		} catch (Exception e) {
			input.setDescription(e.getMessage());
			input.setStatus("FAILED");
			_taskAppService.update(taskId, input);
			return;
		}

		input.setDescription("Code is generated successfully.");
		input.setStatus("COMPLETED");

		input.setAppId(app.getId());
		_taskAppService.update(taskId, input);
	}

}