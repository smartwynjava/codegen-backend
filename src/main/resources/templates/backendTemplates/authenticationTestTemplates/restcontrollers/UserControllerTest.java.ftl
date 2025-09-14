package [=PackageName].restcontrollers;

import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;

import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.doNothing;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityExistsException;
import javax.persistence.EntityManager;
import javax.persistence.EntityManagerFactory;
import javax.persistence.EntityNotFoundException;
import javax.annotation.PostConstruct;

import org.junit.AfterClass;
import org.junit.Before;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.mockito.Mock;
import org.mockito.Mockito;
import org.mockito.MockitoAnnotations;
import org.slf4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.SpyBean;
import org.springframework.data.web.SortHandlerMethodArgumentResolver;

import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.junit4.SpringJUnit4ClassRunner;

import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.ObjectWriter;
import [=CommonModulePackage].logging.LoggingHelper;
<#if AuthenticationType != "oidc">
import [=PackageName].security.JWTAppService;
</#if>
<#if ProcessManagement>
import [=PackageName].domain.processmanagement.users.ActIdUserEntity;
import [=PackageName].application.processmanagement.ActIdUserMapper;
import [=PackageName].application.processmanagement.FlowableIdentityService;
import [=PackageName].domain.irepository.IActIdUserRepository;
</#if>
import [=PackageName].application.authorization.user.IUserAppService;
import [=PackageName].application.authorization.user.dto.CreateUserInput;
import [=PackageName].application.authorization.user.dto.FindUserByIdOutput;
import [=PackageName].application.authorization.user.dto.FindUserByNameOutput;
import [=PackageName].application.authorization.user.dto.FindUserWithAllFieldsByIdOutput;
import [=PackageName].application.authorization.user.dto.UpdateUserInput;
import [=PackageName].application.authorization.userpermission.IUserpermissionAppService;
import [=PackageName].application.authorization.userrole.IUserroleAppService;
import [=PackageName].domain.model.UserpreferenceEntity;
import [=PackageName].domain.authorization.userpreference.IUserpreferenceManager;

import [=PackageName].domain.irepository.IUserRepository;
import [=PackageName].domain.model.UserEntity;

@RunWith(SpringJUnit4ClassRunner.class)
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
				properties = "spring.profiles.active=test")
public class UserControllerTest {

	protected static final String DEFAULT_USER_NAME = "U1";
	
	@Autowired
    protected SortHandlerMethodArgumentResolver sortArgumentResolver;
	
	@Autowired 
	@Qualifier("userRepository")
	protected IUserRepository user_repository;
	
	@SpyBean
	protected IUserpreferenceManager userpreferenceManager;

	@SpyBean
	@Qualifier("userAppService")
	protected IUserAppService userAppService;
	
	@SpyBean
	@Qualifier("userpermissionAppService")
	protected IUserpermissionAppService userpermissionAppService;
	
	@SpyBean
	@Qualifier("userroleAppService")
	protected IUserroleAppService userroleAppService;
	
	@SpyBean
	protected LoggingHelper logHelper;
	<#if ProcessManagement>
	
 	@SpyBean
    protected FlowableIdentityService idmIdentityService;
 
    @SpyBean
    protected ActIdUserMapper actIdUserMapper;
     
    @Autowired
 	protected IActIdUserRepository actIdUserRepo;
	</#if>
	     
	<#if AuthenticationType == "database">
	@SpyBean
	protected PasswordEncoder pEncoder;
	</#if>
	<#if AuthenticationType != "oidc">
	 
	@SpyBean
	protected JWTAppService jwtAppService;
	</#if>
	
	@Mock
	protected Logger loggerMock;
	
	protected UserEntity user;
	
	protected MockMvc mvc;
	
	@Autowired
	protected EntityManagerFactory emf;
	
    protected static EntityManagerFactory emfs;
	
	@PostConstruct
	public void init() {
	this.emfs = emf;
	}

	@AfterClass
	public static void cleanup() {
		EntityManager em = emfs.createEntityManager();
		em.getTransaction().begin();
		em.createNativeQuery("SET REFERENTIAL_INTEGRITY FALSE").executeUpdate();
		em.createNativeQuery("truncate table <#if SchemaName?? && Schema?has_content>[=SchemaName?lower_case].</#if>f_user").executeUpdate();
		em.createNativeQuery("SET REFERENTIAL_INTEGRITY TRUE").executeUpdate();
		em.getTransaction().commit();
	}
	
	public static UserEntity createEntity() {
		UserEntity user = new UserEntity();
		user.setUserName(DEFAULT_USER_NAME);
		user.setId(1L);
		<#if AuthenticationType == "database">
		user.setIsActive(true);
		user.setPassword("secret");
		user.setFirstName("U1");
		user.setLastName("11");
		user.setEmailAddress("u11@g.com");
		</#if>
		
		return user;
	}

	public static CreateUserInput createUserInput() {
		CreateUserInput user = new CreateUserInput();
		
		user.setUserName("newUser");
		<#if AuthenticationType == "database">
		user.setIsActive(true);
		user.setPassword("secret");
		user.setFirstName("U22");
		user.setLastName("122");
		user.setEmailAddress("u122@g.com");
		</#if>
		return user;
	}
	
	public static UserEntity createNewEntity() {
		UserEntity user = new UserEntity();
		user.setId(2L);
		user.setUserName("U25");
		<#if AuthenticationType == "database">
		user.setIsActive(false);
		user.setPassword("secret");
		user.setFirstName("U25");
		user.setLastName("125");
		user.setEmailAddress("u125@g.com");
		</#if>
		
		return user;
	}
	
	public static UserEntity createUpdateEntity() {
		UserEntity user = new UserEntity();
		user.setId(2L);
		
		user.setUserName("U26");
		<#if AuthenticationType == "database">
		user.setIsActive(false);
		user.setPassword("secret");
		user.setFirstName("U26");
		user.setLastName("126");
		user.setEmailAddress("u126@g.com");
		</#if>

		return user;
	}

    @Before
    public void setup() {
        MockitoAnnotations.initMocks(this);

        final UserController userController = new UserController(userAppService,<#if AuthenticationType == "database"> pEncoder, userpermissionAppService, userroleAppService,</#if><#if AuthenticationType != "oidc"> jwtAppService,</#if> logHelper);
        
        when(logHelper.getLogger()).thenReturn(loggerMock);
		doNothing().when(loggerMock).error(anyString());
		
		
        this.mvc = MockMvcBuilders.standaloneSetup(userController)
        		.setCustomArgumentResolvers(sortArgumentResolver)
        		.setControllerAdvice()
                .build();
        	
    }

	@Before
	public void initTest() {
	
		user= createEntity();
	
		List<UserEntity> list= user_repository.findAll();
	    if(!list.contains(user)) {
		   user=user_repository.save(user);
		   <#if ProcessManagement>
 		   ActIdUserEntity actIdUser = actIdUserMapper.createUsersEntityToActIdUserEntity(user);
 		   if(!actIdUserRepo.findAll().contains(actIdUser)) {
 			 idmIdentityService.createUser(user, actIdUser);
 			}
	 		   </#if>
	    }
	
	}
	
	@Test
	public void FindById_IdIsValid_ReturnStatusOk() throws Exception {
		 mvc.perform(get("/user/" + user.getId())
				 .contentType(MediaType.APPLICATION_JSON))
	    		  .andExpect(status().isOk());
	}  

	@Test
	public void FindById_IdIsNotValid_ReturnStatusNotFound() throws Exception {

//	      mvc.perform(get("/user/21")
//	    		  .contentType(MediaType.APPLICATION_JSON))
//	    		  .andExpect(status().isNotFound());
	    		  
	    org.assertj.core.api.Assertions.assertThatThrownBy(() -> mvc.perform(get("/user/21")
	    		  .contentType(MediaType.APPLICATION_JSON))
						.andExpect(status().isOk())).hasCause(new EntityNotFoundException("Not found"));
	
	}    
	<#if AuthenticationType == "database">
	@Test
	public void CreateUser_UserDoesNotExist_ReturnStatusOk() throws Exception {
	
	    Mockito.doReturn(null).when(userAppService).findByUserName(anyString());
        
		CreateUserInput user = createUserInput();
		ObjectWriter ow = new ObjectMapper().writer().withDefaultPrettyPrinter();
		String json = ow.writeValueAsString(user);
      
		 mvc.perform(post("/user").contentType(MediaType.APPLICATION_JSON).content(json))
		  .andExpect(status().isOk());
		 
		 user_repository.delete(createNewEntity());
		 <#if ProcessManagement>
 		 idmIdentityService.deleteUser(createNewEntity().getUserName());
	 		 </#if>

	}  

	@Test
	public void CreateUser_UserAlreadyExists_ThrowEntityExistsException() throws Exception {

		FindUserByNameOutput output= new FindUserByNameOutput();
	    output.setId(3L);
	    output.setUserName("U23");
	    <#if AuthenticationType == "database">
	    output.setFirstName("U23");
	    output.setLastName("123");
	    output.setEmailAddress("u123@g.com");
	    output.setIsActive(true);
	    </#if>

	    Mockito.when(userAppService.findByUserName(anyString())).thenReturn(output);
        
	    CreateUserInput user = createUserInput();
		ObjectWriter ow = new ObjectMapper().writer().withDefaultPrettyPrinter();
		String json = ow.writeValueAsString(user);
       
        org.assertj.core.api.Assertions.assertThatThrownBy(() -> mvc.perform(post("/user")
        		.contentType(MediaType.APPLICATION_JSON).content(json))
         .andExpect(status().isOk())).hasCause(new EntityExistsException("There already exists a user with a name=" + user.getUserName()));
      
	}    
	
	@Test
	public void DeleteUser_IdIsNotValid_ThrowEntityNotFoundException() throws Exception {
	   
	    Mockito.doReturn(null).when(userAppService).findById(anyLong());
     	 org.assertj.core.api.Assertions.assertThatThrownBy(() ->  mvc.perform(delete("/user/21")
     			 .contentType(MediaType.APPLICATION_JSON))
		  .andExpect(status().isOk())).hasCause(new EntityNotFoundException("There does not exist a user with a id=21"));

	}  

	@Test
	public void Delete_IdIsValid_ReturnStatusNoContent() throws Exception {
		
		UserEntity  user = user_repository.save(createNewEntity());
		Long id = user.getId();
		UserpreferenceEntity userpreference = new UserpreferenceEntity();
		userpreference.setUserId(id);
		userpreference.setUser(user);
		userpreference.setTheme("Abc");
		userpreference.setLanguage("abc");
	 	userpreference=userpreferenceManager.create(userpreference);
		
		FindUserByIdOutput output= new FindUserByIdOutput();
	    output.setId(id.longValue());
	    output.setUserName("U33");
	    output.setFirstName("U33");
	    output.setLastName("133");
	    output.setEmailAddress("u133@g.com");
	    output.setVersiono(user.getVersiono());
	    <#if AuthenticationType == "database">
	    output.setIsActive(true);
	    </#if>
	    
	    Mockito.doReturn(output).when(userAppService).findById(anyLong());
	//    Mockito.when(userAppService.findById(anyLong())).thenReturn(output);
	    <#if ProcessManagement>
 	    ActIdUserEntity actIdUser = actIdUserMapper.createUsersEntityToActIdUserEntity(createNewEntity());
 		idmIdentityService.createUser(createNewEntity(), actIdUser);
	 	</#if>
     	mvc.perform(delete("/user/"+id.toString())
     			 .contentType(MediaType.APPLICATION_JSON))
		  .andExpect(status().isNoContent());
	}  
	
	
	@Test
	public void UpdateUser_UserDoesNotExist_ReturnStatusNotFound() throws Exception {
		
        Mockito.doReturn(null).when(userAppService).findWithAllFieldsById(anyLong());
        UpdateUserInput user = new UpdateUserInput();
        user.setId(81L);
        user.setUserName("U116");
		<#if AuthenticationType == "database">
		user.setIsActive(false);
		user.setFirstName("U116");
		user.setLastName("116");
		user.setEmailAddress("u116@g.com");
		</#if>
		
 		ObjectWriter ow = new ObjectMapper().writer().withDefaultPrettyPrinter();
		String json = ow.writeValueAsString(user);
      
 //       mvc.perform(put("/user/81").contentType(MediaType.APPLICATION_JSON).content(json))
//		  .andExpect(status().isNotFound());
		  
	org.assertj.core.api.Assertions.assertThatThrownBy(() ->  mvc.perform(put("/user/81").contentType(MediaType.APPLICATION_JSON).content(json))
		.andExpect(status().isOk())).hasCause(new EntityNotFoundException("Unable to update. User with id=81 not found."));
     
	}    
	
	@Test
	public void UpdateUser_UserExists_ReturnStatusOk() throws Exception {
		
		UserEntity ue=user_repository.save(createUpdateEntity());
		Long id = ue.getId();
		FindUserWithAllFieldsByIdOutput output= new FindUserWithAllFieldsByIdOutput();
	    output.setId(id.longValue());
	    output.setUserName(ue.getUserName());
	    <#if AuthenticationType == "database">
	    output.setIsActive(ue.getIsActive());
	    output.setPassword(ue.getPassword());
	    output.setFirstName(ue.getFirstName());
	    output.setLastName(ue.getLastName());
	    output.setEmailAddress(ue.getEmailAddress());
	    output.setVersiono(ue.getVersiono());
	    </#if>
	    
		Mockito.doReturn(output).when(userAppService).findWithAllFieldsById(anyLong());
		<#if ProcessManagement>
 		ActIdUserEntity actIdUser = actIdUserMapper.createUsersEntityToActIdUserEntity(ue);
 		idmIdentityService.createUser(ue, actIdUser);
	 	</#if>
	    doNothing().when(jwtAppService).deleteAllUserTokens(anyString());  
	    
        UpdateUserInput user = new UpdateUserInput();
        user.setId(id.longValue());
		user.setUserName(ue.getUserName());
		<#if AuthenticationType == "database">
		user.setIsActive(true);
		user.setFirstName("U1");
		user.setLastName("16");
		user.setEmailAddress("u16@g.com");
		</#if>
		ObjectWriter ow = new ObjectMapper().writer().withDefaultPrettyPrinter();
		String json = ow.writeValueAsString(user);
      
        mvc.perform(put("/user/"+id).contentType(MediaType.APPLICATION_JSON).content(json))
	    .andExpect(status().isOk());

        UserEntity de= createEntity();
        de.setId(id);
        user_repository.delete(de);
        <#if ProcessManagement>
 		idmIdentityService.deleteUser(de.getUserName());
	 		</#if>
     
	}    
</#if>	
	@Test
	public void FindAll_SearchIsNotNullAndPropertyIsValid_ReturnStatusOk() throws Exception {
		
		 mvc.perform(get("/user?search=id[equals]=1&limit=10&offset=1")
				 .contentType(MediaType.APPLICATION_JSON))
	    		  .andExpect(status().isOk());
	}    
	
	@Test
	public void FindAll_SearchIsNotNullAndPropertyIsNotValid_ThrowException() throws Exception {
		 
		 org.assertj.core.api.Assertions.assertThatThrownBy(() ->  mvc.perform(get("/user?search=roleid[equals]=1&limit=10&offset=1"))
	    		  .andExpect(status().isOk())).hasCause(new Exception("Wrong URL Format: Property roleid not found!"));
	
	}   
	
	@Test
	public void GetUserroles_searchIsNotEmptyAndPropertyIsNotValid_ThrowException() throws Exception {
	
		Map<String,String> joinCol = new HashMap<String,String>();
		joinCol.put("roleid", "1");
		Mockito.when(userAppService.parseUserrolesJoinColumn(anyString())).thenReturn(joinCol);
		org.assertj.core.api.Assertions.assertThatThrownBy(() ->  mvc.perform(get("/user/2/userroles?search=roleid[equals]=1&limit=10&offset=1")
				.contentType(MediaType.APPLICATION_JSON))
	    		  .andExpect(status().isOk())).hasCause(new Exception("Wrong URL Format: Property roleid not found!"));
	
	}    
	
	@Test
	public void GetUserroles_searchIsNotEmptyAndPropertyIsValid_ReturnList() throws Exception {
	
		Map<String,String> joinCol = new HashMap<String,String>();
		joinCol.put("userId", "1");
		Mockito.when(userAppService.parseUserrolesJoinColumn(anyString())).thenReturn(joinCol);

		mvc.perform(get("/user/2/userroles?search=userId[equals]=1&limit=10&offset=1")
				.contentType(MediaType.APPLICATION_JSON))
	    		  .andExpect(status().isOk());
	}  
	
	@Test
	public void GetUserroles_searchIsNotEmpty() throws Exception {
	
		Mockito.when(userAppService.parseUserrolesJoinColumn(anyString())).thenReturn(null);
	//	mvc.perform(get("/user/2/userroles?search=roleid[equals]=1&limit=10&offset=1")
	//			.contentType(MediaType.APPLICATION_JSON))
	 //   		  .andExpect(status().isNotFound());
	    		  
	    org.assertj.core.api.Assertions.assertThatThrownBy(() -> mvc.perform(get("/user/2/userroles?search=roleid[equals]=1&limit=10&offset=1")
				.contentType(MediaType.APPLICATION_JSON))
						.andExpect(status().isOk())).hasCause(new EntityNotFoundException("Invalid join column"));
	}    
	
	@Test
	public void GetUserpermissions_searchIsNotEmptyAndPropertyIsNotValid_ThrowException() throws Exception {
	
		Map<String,String> joinCol = new HashMap<String,String>();
		joinCol.put("userid", "1");
		Mockito.when(userAppService.parseUserpermissionsJoinColumn(anyString())).thenReturn(joinCol);
		org.assertj.core.api.Assertions.assertThatThrownBy(() ->  mvc.perform(get("/user/2/userpermissions?search=userid[equals]=1&limit=10&offset=1")
				.contentType(MediaType.APPLICATION_JSON))
	    		  .andExpect(status().isOk())).hasCause(new Exception("Wrong URL Format: Property userid not found!"));
	}    
	
	@Test
	public void GetUserpermissions_searchIsNotEmptyAndPropertyIsValid_ReturnList() throws Exception {
	
		Map<String,String> joinCol = new HashMap<String,String>();
		joinCol.put("userId", "1");
		Mockito.when(userAppService.parseUserpermissionsJoinColumn(anyString())).thenReturn(joinCol);

		mvc.perform(get("/user/2/userpermissions?search=userId[equals]=1&limit=10&offset=1")
				.contentType(MediaType.APPLICATION_JSON))
	    		  .andExpect(status().isOk());
	}  
	
	@Test
	public void GetUserpermissions_searchIsNotEmpty() throws Exception {
	
		Mockito.when(userAppService.parseUserpermissionsJoinColumn(anyString())).thenReturn(null);
	//	mvc.perform(get("/user/2/userpermission?search=userid[equals]=1&limit=10&offset=1")
	//			.contentType(MediaType.APPLICATION_JSON))
	 //   		  .andExpect(status().isNotFound());
	    
	     org.assertj.core.api.Assertions.assertThatThrownBy(() -> 	mvc.perform(get("/user/2/userpermissions?search=userid[equals]=1&limit=10&offset=1")
				.contentType(MediaType.APPLICATION_JSON))
						.andExpect(status().isOk())).hasCause(new EntityNotFoundException("Invalid join column"));
	
	}    
	
	
}
