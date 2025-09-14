package com.fastcode.application.coder;

import com.fastcode.application.authorization.user.dto.CreateUserInput;
import com.fastcode.application.coder.dto.CoderImageInput;
import com.fastcode.application.coder.dto.CoderImageOutput;
import com.fastcode.application.coder.dto.CoderImageTag;
import com.fastcode.application.coder.dto.CoderOrganizationCreateInput;
import com.fastcode.application.coder.dto.CoderOrganizationCreateOutput;
import com.fastcode.application.coder.dto.CoderUserCreateInput;
import com.fastcode.application.coder.dto.CoderUserOutput;
import com.fastcode.application.coder.dto.CoderWorkspaceCreateInput;
import com.fastcode.application.coder.dto.CoderWorkspaceOutput;
import com.fastcode.application.coder.dto.Registry;
import com.fastcode.application.coder.dto.ResourcePool;
import com.fastcode.application.coder.dto.ResourcePoolRes;
import com.fastcode.domain.irepository.ICoderUserInfoRepository;
import com.fastcode.domain.irepository.ICoderWorkspaceConfigurationRepository;
import com.fastcode.domain.model.CoderUserInfoEntity;
import com.fastcode.domain.model.CoderWorkspaceConfigurationEntity;
import com.fastcode.domain.model.OrganizationEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.organization.IOrganizationManager;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.http.client.HttpComponentsClientHttpRequestFactory;
import org.springframework.stereotype.Service;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.client.RestTemplate;

@Service
@Validated
public class CoderService implements ICoderService {

	@Autowired
	RestTemplate restTemplate;

	@Value("${coder.adminToken}")
	private String adminToken;
	
	@Value("${coder.privateApiUrl}")
	private String privateApiUrl;

	@Value("${coder.publicApiUrl}")
	private String publicApiUrl;

	@Autowired
	private ICoderUserInfoRepository coderUserInfoRepository;

	@Autowired
	private ICoderWorkspaceConfigurationRepository coderWorkspaceConfigurationRepository;


	public CoderOrganizationCreateOutput createOrganization(String orgName) {
		CoderOrganizationCreateInput org = new CoderOrganizationCreateInput();
		org.setName(orgName);
		return createOrganization(org);
	}

	public CoderOrganizationCreateOutput createOrganization(CoderOrganizationCreateInput org) {
		HttpHeaders headers = new HttpHeaders();
		headers.setAccept(Arrays.asList(MediaType.APPLICATION_JSON));
		headers.add("Session-Token", adminToken);
		HttpEntity entity = new HttpEntity(org, headers);

		CoderOrganizationCreateOutput res = restTemplate.exchange(publicApiUrl + "orgs", HttpMethod.POST, entity, CoderOrganizationCreateOutput.class).getBody();
		System.out.print(res);
		return res;

	}

	public CoderUserOutput createUser(CoderUserCreateInput user) {
		HttpHeaders headers = new HttpHeaders();
		headers.setAccept(Arrays.asList(MediaType.APPLICATION_JSON));
		headers.add("Session-Token", adminToken);
		HttpEntity entity = new HttpEntity(user, headers);

		RestTemplate restTemplate = new RestTemplate();

		try {
			CoderUserOutput res = restTemplate.exchange(publicApiUrl + "users", HttpMethod.POST, entity, CoderUserOutput.class).getBody();
			System.out.print(res);
			return res;
		} catch(Exception e) {
			e.printStackTrace();
		}
		return null;

	}

	public String generateUserToken(String userId) {
		HttpHeaders headers = new HttpHeaders();
		headers.setAccept(Arrays.asList(MediaType.APPLICATION_JSON));
		headers.add("Session-Token", adminToken);
		Map<String, String> body = new HashMap<String, String> ();
		body.put("name", "my-token");
		HttpEntity entity = new HttpEntity(body, headers);

		RestTemplate restTemplate = new RestTemplate();

		try {
			Map<String,String> res = restTemplate.exchange(publicApiUrl + "api-keys/" + userId, HttpMethod.POST, entity, Map.class).getBody();
			System.out.print(res);
			return res.get("key");
		} catch(Exception e) {
			e.printStackTrace();
		}
		return null;
	} 

	public String getResourcePoolId(String userId) {
		HttpHeaders headers = new HttpHeaders();
		headers.setAccept(Arrays.asList(MediaType.APPLICATION_JSON));
		headers.add("Session-Token", adminToken);
		HttpEntity<String> entity = new HttpEntity<String>(headers);

		RestTemplate restTemplate = new RestTemplate();
		ResourcePoolRes resourcePools = restTemplate.exchange(privateApiUrl + "resource-pools", HttpMethod.GET, entity, ResourcePoolRes.class).getBody();
		try {			
			//			List<Registry> registries = (List<Registry>) res;
			if(resourcePools != null && !resourcePools.getKubernetes().isEmpty()) {			
				ResourcePool defaultResourcePool = resourcePools.getKubernetes().get(0);
				if(defaultResourcePool != null) {
					return defaultResourcePool.getId();
				}
			}
		} catch(Exception e) {
			e.printStackTrace();
		}

		return null;
	}

	public String getDefaultRegistryId() {
		HttpHeaders headers = new HttpHeaders();
		headers.setAccept(Arrays.asList(MediaType.APPLICATION_JSON));
		headers.add("Session-Token", adminToken);
		HttpEntity entity = new HttpEntity(headers);

		RestTemplate restTemplate = new RestTemplate();
		List<Map<String, Object>> registries = restTemplate.exchange(publicApiUrl + "registries?org=default", HttpMethod.GET, entity, List.class).getBody();
		try {			
			//			List<Registry> registries = (List<Registry>) res;
			if(!registries.isEmpty()) {			
				Map<String,Object> defaultRegistry = registries.get(0);
				if(defaultRegistry != null) {
					return (String) defaultRegistry.get("id");
				}
			}
		} catch(Exception e) {
			e.printStackTrace();
		}
		return null;
	}

	public CoderImageOutput getDefaultImage(String coderOrgId) {
		HttpHeaders headers = new HttpHeaders();
		headers.setAccept(Arrays.asList(MediaType.APPLICATION_JSON));
		headers.add("Session-Token", adminToken);
		HttpEntity entity = new HttpEntity(headers);

		RestTemplate restTemplate = new RestTemplate();

		List<Map<String, Object>> images = restTemplate.exchange(publicApiUrl + "images?org=" + coderOrgId, HttpMethod.GET, entity, List.class).getBody();
		try {			
			//			List<CoderImageOutput> images = (List<CoderImageOutput>) res;
			if(!images.isEmpty()) {			
				Map<String, Object> defaultImage = images.get(0);
				CoderImageOutput img = new CoderImageOutput();
				img.setId((String) defaultImage.get("id"));

				CoderImageTag tag = new CoderImageTag();
				Map<String, Object> tagMap = (Map<String, Object>) defaultImage.get("default_tag");
				tag.setTag((String) tagMap.get("tag"));

				img.setDefault_tag(tag);
				return img;
			}
		} catch(Exception e) {
			e.printStackTrace();
		}
		return null;
	}

	public CoderImageOutput createImage(CoderImageInput image) {
		HttpHeaders headers = new HttpHeaders();
		headers.setAccept(Arrays.asList(MediaType.APPLICATION_JSON));
		headers.add("Session-Token", adminToken);
		HttpEntity entity = new HttpEntity(image, headers);

		RestTemplate restTemplate = new RestTemplate();

		CoderImageOutput res = restTemplate.exchange(publicApiUrl + "images", HttpMethod.POST, entity, CoderImageOutput.class).getBody();
		return res;
	}

	public String createImage(String coderOrgId) {
		CoderImageInput image = new CoderImageInput();
		image.setDefault_cpu_cores(1);
		image.setDefault_disk_gb(10);
		image.setDefault_memory_gb(1);
		image.setDescription("default fc image");
		image.setOrg_id(coderOrgId);
		image.setRegistry_id(getDefaultRegistryId());
		image.setRepository("fastcodeinc/fcbaseimage");
		image.setTag("0.0.1");
		CoderImageOutput res = createImage(image);
		if(res != null) {
			return res.getId();
		}
		return null;
	}

	public CoderWorkspaceOutput createWorkspace(CoderWorkspaceCreateInput workspace, String userToken) {
		HttpHeaders headers = new HttpHeaders();
		headers.setAccept(Arrays.asList(MediaType.APPLICATION_JSON));
		headers.add("Session-Token", userToken);
		HttpEntity entity = new HttpEntity(workspace, headers);

		RestTemplate restTemplate = new RestTemplate();

		CoderWorkspaceOutput res = restTemplate.exchange(publicApiUrl + "workspaces", HttpMethod.POST, entity, CoderWorkspaceOutput.class).getBody();
		System.out.print(res);
		return res;
	}

	public String getWorkspaceId(UserEntity user) {
		return null;
//		OrganizationEntity org = user.getOrganization();
//		CoderUserInfoEntity cui = user.getCoderUserInfo();
//
//		if(cui != null && cui.getCoderWorkspaceId() != null) {
//			return cui.getCoderWorkspaceId();
//		} else {
//
//			CoderWorkspaceCreateInput workspace = new CoderWorkspaceCreateInput();
//			CoderWorkspaceConfigurationEntity cwc = coderWorkspaceConfigurationRepository.findById(org.getId()).orElse(null);
//			if(cwc != null) {
//				workspace.setAutostart_enabled(cwc.getAutostartEnabled());
//				workspace.setCpu_cores(cwc.getCpuCores());
//				workspace.setDisk_gb(cwc.getDiskGb());
//				workspace.setGpus(cwc.getGpus());
//				workspace.setMemory_gb(cwc.getMemoryGb());
//				workspace.setUse_container_vm(cwc.getUseContainerVm());
//			}
//			workspace.setName("ws" + user.getId().toString());
//			workspace.setOrg_id(org.getCoderOrganizationId());
//			CoderImageOutput image = getDefaultImage(org.getCoderOrganizationId());
//			workspace.setImage_id(image != null ? image.getId() : null);
//			workspace.setImage_tag(image.getDefault_tag().getTag());
//			workspace.setResource_pool_id(getResourcePoolId(cui.getCoderUserId()));
//			CoderWorkspaceOutput ws = createWorkspace(workspace, cui.getCoderUserToken());
//
//			cui.setCoderWorkspaceId(ws.getId());
//			coderUserInfoRepository.save(cui);
//
//			return ws.getId();
//		}

	}

	public CoderWorkspaceOutput getWorkspace(String workspaceId) {
		HttpHeaders headers = new HttpHeaders();
		headers.setAccept(Arrays.asList(MediaType.APPLICATION_JSON));
		headers.add("Session-Token", adminToken);
		HttpEntity<String> entity = new HttpEntity<String>(headers);

		RestTemplate restTemplate = new RestTemplate();

		CoderWorkspaceOutput res = restTemplate.exchange(publicApiUrl + "workspaces/" + workspaceId, HttpMethod.GET, entity, CoderWorkspaceOutput.class).getBody();
		System.out.print(res);
		return res;
	} 

	public CoderUserOutput createUser(CreateUserInput user) {
		CoderUserCreateInput cuser = new CoderUserCreateInput();
		cuser.setEmail(user.getEmailAddress());
		cuser.setUsername(user.getUserName());
		cuser.setName(user.getFirstName().concat(" ").concat(user.getLastName()));
		cuser.setPassword(user.getPassword());
		cuser.setTemporary_password(false);
		cuser.setLogin_type("built-in");

		List<String> orgs = new ArrayList<String>();
		orgs.add(user.getCoderOrgId());

		cuser.setOrganizations(orgs);
		return createUser(cuser);
	}

	public void getUsers() {
		HttpHeaders headers = new HttpHeaders();
		headers.setAccept(Arrays.asList(MediaType.APPLICATION_JSON));
		headers.add("Session-Token", adminToken);
		HttpEntity <String> entity = new HttpEntity<String>(headers);

		RestTemplate restTemplate = new RestTemplate();

		ResponseEntity<String> res = restTemplate.exchange(publicApiUrl + "users", HttpMethod.GET, entity, String.class);
		System.out.print(res);
		System.out.print(res);

	}

	public void updateWorkspace(CoderWorkspaceCreateInput workspace, String userToken, String workspaceId) {
		HttpHeaders headers = new HttpHeaders();
		headers.setAccept(Arrays.asList(MediaType.APPLICATION_JSON));
		headers.add("Session-Token", userToken);
		HttpEntity entity = new HttpEntity(workspace != null ? workspace : "{}", headers);

		RestTemplate restTemplate = new RestTemplate();

		HttpComponentsClientHttpRequestFactory requestFactory = new HttpComponentsClientHttpRequestFactory();
		requestFactory.setConnectTimeout(300000);
		requestFactory.setReadTimeout(300000);

		restTemplate.setRequestFactory(requestFactory);
		
		String res = restTemplate.exchange(publicApiUrl + "workspaces/" + workspaceId, HttpMethod.PATCH, entity, String.class).getBody();
		System.out.print(res);
	}


}