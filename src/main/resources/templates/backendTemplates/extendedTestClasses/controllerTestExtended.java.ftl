package [=PackageName].restcontrollers.extended;

import [=PackageName].restcontrollers.core.[=ClassName]ControllerTest;
import [=PackageName].DatabaseContainerConfig;
import [=CommonModulePackage].logging.LoggingHelper;
import [=CommonModulePackage].search.SearchUtils;
import [=PackageName].application.extended<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" )>.authorization</#if>.[=ClassName?lower_case].[=ClassName]AppServiceExtended;
import [=PackageName].domain.extended<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].I[=ClassName]RepositoryExtended;
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].[=ClassName];
<#if AuthenticationType != "none" && AuthenticationTable == ClassName>
import [=PackageName].domain.core.authorization.userpreference.IUserpreferenceManager;
</#if>
<#assign ablist = []/>
<#list Relationship as relationKey,relationValue>
<#if !ablist?seq_contains(relationValue.eName)>
<#if !BackendExcludedEntityList?seq_contains(relationValue.eName)>
<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))>
<#if relationValue.isParent==false>
import [=PackageName].domain.extended<#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == AuthenticationTable+"preference" || relationValue.eName == "Tokenverification")>.authorization</#if>.[=relationValue.eName?lower_case].I[=relationValue.eName?cap_first]RepositoryExtended;
import [=PackageName].domain.core<#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == AuthenticationTable+"preference" || relationValue.eName == "Tokenverification")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName?cap_first];
<#assign ablist = ablist + [relationValue.eName]/>
</#if> 
</#if>
</#if> 
</#if>
</#if>
</#list>
<#list DetailsMap as dkey, dvalue>
<#if !(dkey == AuthenticationTable && (dkey == "Tokenverification" || dkey == "JwtEntity" || dkey == AuthenticationTable+"preference"))> 
<#if !ablist?seq_contains(dkey)>
import [=PackageName].domain.extended<#if AuthenticationType != "none"  && (dkey == AuthenticationTable || dkey == "Role" || dkey == "Permission" || dkey == "Rolepermission" || dkey == AuthenticationTable+"permission" || dkey == AuthenticationTable+"role" || dkey == AuthenticationTable+"preference" || dkey == "Tokenverification")>.authorization</#if>.[=dkey?lower_case].I[=dkey?cap_first]RepositoryExtended;
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (dkey == AuthenticationTable || dkey == "Role" || dkey == "Permission" || dkey == "Rolepermission" || dkey == AuthenticationTable+"permission" || dkey == AuthenticationTable+"role" || dkey == AuthenticationTable+"preference" || dkey == "Tokenverification")>.authorization</#if>.[=dkey?lower_case].[=dkey?cap_first];
</#if>
</#if>
</#list>
<#list Relationship as relationKey,relationValue>
<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))> 
<#if !BackendExcludedEntityList?seq_contains(relationValue.eName)>
<#if ClassName != relationValue.eName && relationValue.eName !="OneToMany">
import [=PackageName].application.extended<#if AuthenticationType != "none"  && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == AuthenticationTable+"preference" || relationValue.eName == "Tokenverification")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName]AppServiceExtended;    
</#if>
</#if>
</#if>
</#list>
<#if AuthenticationType != "none" && (AuthenticationType == "database" || AuthenticationType == "ldap") && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>
<#if !((AuthenticationType == "ldap" || AuthenticationType == "oidc") && (ClassName == AuthenticationTable || (!IsUsers && (ClassName == AuthenticationTable+"role" || ClassName == "Role"))))>
import [=PackageName].security.JWTAppService;
</#if>
</#if>
<#if (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
<#if AuthenticationType == "database">
import org.springframework.security.crypto.password.PasswordEncoder;
</#if>
</#if>
<#if AuthenticationType != "none" && ClassName == AuthenticationTable>
import [=PackageName].domain.core.authorization.[=ClassName?lower_case]preference.I[=ClassName]preferenceManager;
</#if>

import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.when;

import javax.annotation.PostConstruct;
import javax.persistence.EntityManager;
import javax.persistence.EntityManagerFactory;

import org.junit.AfterClass;
import org.junit.Before;
import org.junit.runner.RunWith;
import org.mockito.Mock;
import org.mockito.MockitoAnnotations;
import org.slf4j.Logger;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.SpyBean;
import org.springframework.core.env.Environment;
import org.springframework.data.web.SortHandlerMethodArgumentResolver;
import org.springframework.test.context.junit4.SpringJUnit4ClassRunner;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;


/*Uncomment below annotations before running tests*/
//@RunWith(SpringJUnit4ClassRunner.class)
//@SpringBootTest(properties = "spring.profiles.active=test")
public class [=ClassName]ControllerTestExtended extends DatabaseContainerConfig {
	
	@Autowired
	protected SortHandlerMethodArgumentResolver sortArgumentResolver;

	@Autowired
	@Qualifier("[=ClassName?uncap_first]RepositoryExtended") 
	protected I[=ClassName]RepositoryExtended [=ClassName?uncap_first]_repositoryExtended;
	
	<#assign gList = []/>
	<#list Relationship as relationKey,relationValue>
	<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))> 
	<#if !gList?seq_contains(relationValue.eName)>
	<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
	<#if relationValue.isParent==false>
	@Autowired
	@Qualifier("[=relationValue.eName?uncap_first]RepositoryExtended") 
	protected I[=relationValue.eName?cap_first]RepositoryExtended [=relationValue.eName?uncap_first]RepositoryExtended;
	
	<#assign gList = gList + [relationValue.eName]/>
	</#if>
	</#if> 
	</#if> 
	</#if>
	</#list>
	<#list DetailsMap as dkey, dvalue>
	<#if !(dkey == AuthenticationTable && (dkey == "Tokenverification" || dkey == "JwtEntity" || dkey == AuthenticationTable+"preference"))> 
	<#if !gList?seq_contains(dkey)>
	@Autowired
	@Qualifier("[=dkey?uncap_first]RepositoryExtended") 
	protected I[=dkey?cap_first]RepositoryExtended [=dkey?uncap_first]RepositoryExtended;
	
	</#if>
	</#if>
	</#list>

	@SpyBean
	@Qualifier("[=ClassName?uncap_first]AppServiceExtended")
	protected [=ClassName]AppServiceExtended [=ClassName?uncap_first]AppServiceExtended;
	
    <#assign mList = []/>
	<#list Relationship as relationKey,relationValue>
	<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))> 
	<#if !BackendExcludedEntityList?seq_contains(relationValue.eName)>
	<#if !mList?seq_contains(relationValue.eName)>
    <#if ClassName != relationValue.eName && relationValue.eName !="OneToMany">
    @SpyBean
    @Qualifier("[=relationValue.eName?uncap_first]AppServiceExtended")
	protected [=relationValue.eName]AppServiceExtended  [=relationValue.eName?uncap_first]AppServiceExtended;
	
	<#assign mList = mList + [relationValue.eName]/>
	</#if>
    </#if>
    </#if>
    </#if>
    </#list>
    <#if AuthenticationType != "none" && ClassName == AuthenticationTable>
    @SpyBean
	protected I[=AuthenticationTable]preferenceManager [=AuthenticationTable?uncap_first]preferenceManager;
	
	</#if>
    <#if AuthenticationType != "none" && (AuthenticationType == "database" || AuthenticationType == "ldap") && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>
	<#if !((AuthenticationType == "ldap" || AuthenticationType == "oidc") && (ClassName == AuthenticationTable || (!IsUsers && (ClassName == AuthenticationTable+"role" || ClassName == "Role"))))>
	@SpyBean
	protected JWTAppService jwtAppService;
	
    </#if>
	</#if>
    <#if (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
    <#if ProcessManagement>
 	@Autowired
    protected FlowableIdentityService idmIdentityService;
 
    @Autowired
    protected ActIdUserMapper actIdUserMapper;
     
    @Autowired 
 	protected IActIdUserRepository actIdUserRepo;
 	
    </#if>
    <#if AuthenticationType == "database">
	@SpyBean
    protected PasswordEncoder pEncoder;
    
    </#if>
    </#if>
	@SpyBean
	protected LoggingHelper logHelper;

	@SpyBean
	protected Environment env;

	@Mock
	protected Logger loggerMock;

	protected [=ClassName] [=ClassName?uncap_first];

	protected MockMvc mvc;
	
	@Autowired
	EntityManagerFactory emf;
	
    static EntityManagerFactory emfs;
    
 	@PostConstruct
	public void init() {
	emfs = emf;
	}

	@AfterClass
	public static void cleanup() {
		EntityManager em = emfs.createEntityManager();
		//add your code you want to execute after class  
	}
	
	@Before
	public void setup() {
		MockitoAnnotations.initMocks(this);
    
		final [=ClassName]ControllerExtended [=ClassName?uncap_first]Controller = new [=ClassName]ControllerExtended([=ClassName?uncap_first]AppServiceExtended,<#assign aList = []/><#list Relationship as relationKey,relationValue><#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))><#if !BackendExcludedEntityList?seq_contains(relationValue.eName)> <#if !aList?seq_contains(relationValue.eName)><#if ClassName != relationValue.eName && relationValue.eName !="OneToMany">[=relationValue.eName?uncap_first]AppServiceExtended,<#assign aList = aList + [relationValue.eName]/></#if></#if></#if></#if></#list>
	<#if (AuthenticationType == "database" || UserOnly)><#if ClassName == AuthenticationTable><#if AuthenticationType == "database">pEncoder,</#if></#if><#if ClassName == AuthenticationTable || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+ "permission" ><#if !(AuthenticationType == "ldap" && (ClassName == AuthenticationTable || (!IsUsers && (ClassName == AuthenticationTable+"role"))))><#if AuthenticationType != "oidc">jwtAppService,</#if></#if></#if></#if>logHelper,env);
		when(logHelper.getLogger()).thenReturn(loggerMock);
		doNothing().when(loggerMock).error(anyString());

		this.mvc = MockMvcBuilders.standaloneSetup([=ClassName?uncap_first]Controller)
				.setCustomArgumentResolvers(sortArgumentResolver)
				.setControllerAdvice()
				.build();
	}
	
	@Before
	public void initTest() {
     //add code required for initialization 
	}
		
	//Add your custom code here	
}