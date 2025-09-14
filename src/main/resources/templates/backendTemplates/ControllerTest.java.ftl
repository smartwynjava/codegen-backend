package [=PackageName].restcontrollers.core;

<#if ProcessManagement>
import [=PackageName].domain.processmanagement.users.ActIdUserEntity;
import [=PackageName].application.processmanagement.ActIdUserMapper;
import [=PackageName].application.processmanagement.FlowableIdentityService;
import [=PackageName].domain.irepository.IActIdUserRepository;
</#if>
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.doReturn;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.text.SimpleDateFormat;
import java.util.*;
import java.time.*;
import java.math.BigDecimal;
import java.math.BigInteger;
import javax.persistence.EntityManagerFactory;
import javax.persistence.EntityNotFoundException;
import javax.annotation.PostConstruct;
import javax.persistence.EntityManager;
import java.net.MalformedURLException;
<#if (AuthenticationType == "database" || AuthenticationType == "ldap") && ClassName == AuthenticationTable>
import javax.persistence.EntityExistsException;
</#if>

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
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;

import org.springframework.core.env.Environment;
import org.springframework.data.web.SortHandlerMethodArgumentResolver;
import org.springframework.http.MediaType;
import org.springframework.test.context.junit4.SpringJUnit4ClassRunner;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.test.web.servlet.request.MockMultipartHttpServletRequestBuilder;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.ObjectWriter;
import com.fasterxml.jackson.databind.SerializationFeature;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import [=CommonModulePackage].logging.LoggingHelper;
import [=CommonModulePackage].search.SearchUtils;
import [=PackageName].application.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" )>.authorization</#if>.[=ClassName?lower_case].[=ClassName]AppService;
import [=PackageName].application.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].dto.*;
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].I[=ClassName]Repository;
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].[=ClassName];

<#assign ablist = []/>
<#list Relationship as relationKey,relationValue>
<#if !ablist?seq_contains(relationValue.eName)>
<#if !BackendExcludedEntityList?seq_contains(relationValue.eName)>
<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))>
<#if relationValue.isParent==false>
import [=PackageName].domain.core<#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == AuthenticationTable+"preference" || relationValue.eName == "Tokenverification")>.authorization</#if>.[=relationValue.eName?lower_case].I[=relationValue.eName?cap_first]Repository;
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
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (dkey == AuthenticationTable || dkey == "Role" || dkey == "Permission" || dkey == "Rolepermission" || dkey == AuthenticationTable+"permission" || dkey == AuthenticationTable+"role" || dkey == AuthenticationTable+"preference" || dkey == "Tokenverification")>.authorization</#if>.[=dkey?lower_case].I[=dkey?cap_first]Repository;
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (dkey == AuthenticationTable || dkey == "Role" || dkey == "Permission" || dkey == "Rolepermission" || dkey == AuthenticationTable+"permission" || dkey == AuthenticationTable+"role" || dkey == AuthenticationTable+"preference" || dkey == "Tokenverification")>.authorization</#if>.[=dkey?lower_case].[=dkey?cap_first];
</#if>
</#if>
</#list>
<#list Relationship as relationKey,relationValue>
<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))> 
<#if !BackendExcludedEntityList?seq_contains(relationValue.eName)>
<#if ClassName != relationValue.eName && relationValue.eName !="OneToMany">
import [=PackageName].application.core<#if AuthenticationType != "none"  && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == AuthenticationTable+"preference" || relationValue.eName == "Tokenverification")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName]AppService;    
</#if>
</#if>
</#if>
</#list>
<#if AuthenticationType != "none" && (AuthenticationType == "database" || AuthenticationType == "ldap") && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>
<#if !((AuthenticationType == "ldap" || AuthenticationType == "oidc") && (ClassName == AuthenticationTable || (!IsUsers && (ClassName == AuthenticationTable+"role" || ClassName == "Role"))))>
import [=PackageName].security.JWTAppService;
</#if>
</#if>
<#if (AuthenticationType == "database" || AuthenticationType == "ldap") && ClassName == AuthenticationTable>
<#if AuthenticationType == "database">
import org.springframework.security.crypto.password.PasswordEncoder;
</#if>
import [=PackageName].application.core.authorization.[=AuthenticationTable?lower_case]role.[=AuthenticationTable]roleAppService;
import [=PackageName].application.core.authorization.[=AuthenticationTable?lower_case]role.dto.Find[=AuthenticationTable]roleByIdOutput;
import [=PackageName].application.core.authorization.[=AuthenticationTable?lower_case]permission.[=AuthenticationTable]permissionAppService;
import [=PackageName].application.core.authorization.[=AuthenticationTable?lower_case]permission.dto.Find[=AuthenticationTable]permissionByIdOutput;
</#if>
<#if AuthenticationType != "none" && ClassName == AuthenticationTable>
import [=PackageName].domain.core.authorization.[=ClassName?lower_case]preference.[=ClassName]preference;
import [=PackageName].domain.core.authorization.[=ClassName?lower_case]preference.I[=ClassName]preferenceManager;
</#if>
<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" )>.authorization</#if>.[=IdClassName?lower_case].[=IdClass];
</#if>
import [=PackageName].DatabaseContainerConfig;
import [=PackageName].TestConstants;
<#list EnumDetails as key, value> 
<#if value.enumTable?lower_case == ClassName?lower_case>
import [=PackageName].domain.core.[=value.enumName?cap_first];
</#if>	
</#list> 
import [=PackageName].domain.core.*;

@RunWith(SpringJUnit4ClassRunner.class)
@SpringBootTest(properties = "spring.profiles.active=test")
public class [=ClassName]ControllerTest extends DatabaseContainerConfig{
	
	@Autowired
	protected SortHandlerMethodArgumentResolver sortArgumentResolver;

	@Autowired
	@Qualifier("[=ClassName?uncap_first]Repository") 
	protected I[=ClassName]Repository [=ClassName?uncap_first]_repository;
	
	<#assign gList = []/>
	<#list Relationship as relationKey,relationValue>
	<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))> 
	<#if !gList?seq_contains(relationValue.eName)>
	<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
	<#if relationValue.isParent==false>
	@Autowired
	@Qualifier("[=relationValue.eName?uncap_first]Repository") 
	protected I[=relationValue.eName?cap_first]Repository [=relationValue.eName?uncap_first]Repository;
	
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
	@Qualifier("[=dkey?uncap_first]Repository") 
	protected I[=dkey?cap_first]Repository [=dkey?uncap_first]Repository;
	
	</#if>
	</#if>
	</#list>

	@SpyBean
	@Qualifier("[=ClassName?uncap_first]AppService")
	protected [=ClassName]AppService [=ClassName?uncap_first]AppService;
	
    <#assign mList = []/>
	<#list Relationship as relationKey,relationValue>
	<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))> 
	<#if !BackendExcludedEntityList?seq_contains(relationValue.eName)>
	<#if !mList?seq_contains(relationValue.eName)>
    <#if ClassName != relationValue.eName && relationValue.eName !="OneToMany">
    @SpyBean
    @Qualifier("[=relationValue.eName?uncap_first]AppService")
	protected [=relationValue.eName]AppService  [=relationValue.eName?uncap_first]AppService;
	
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
    
    static int relationCount = 10;
    static int yearCount = 1971;
    static int dayCount = 10;
	private BigDecimal bigdec = new BigDecimal(1.2);
    
    <#list DetailsMap as dkey, dvalue>
	<#if !(dkey == AuthenticationTable && (dkey == "Tokenverification" || dkey == "JwtEntity" || dkey == AuthenticationTable+"preference"))> 
	int count[=dkey] = 10;
	
	</#if>
	</#list>
    <#list PrimaryKeys as key,value>
    <#if value == "Date">
	protected String currDate = "1996-08-08 05:55:22";
	
	<#break>
    </#if>
    </#list>
    <#list PrimaryKeys as key,value>
    <#if value == "java.sql.Time">
	protected String currTime = "05:55:22";
	
	<#break>
    </#if>
    </#list>
    <#list PrimaryKeys as key,value>
    <#if value == "LocalDate">
	protected String currLocalDate = "1996-08-08";
	
	<#break>
    </#if>
    </#list>
    <#list PrimaryKeys as key,value>
    <#if value == "LocalDateTime">
	protected String currLocalDateTime = "1996-08-08 05:55:22";
	
	<#break>
    </#if>
    </#list>
    <#list PrimaryKeys as key,value>
    <#if value == "LocalTime">
	protected String currLocalTime = "05:55:22";
	
	<#break>
    </#if>
    </#list>
    <#list PrimaryKeys as key,value>
    <#if value == "OffsetDateTime">
	protected String currOffsetDateTime = "1996-08-08 05:55:22+06:00";
	
	<#break>
    </#if>
    </#list>
    <#list PrimaryKeys as key,value>
    <#if value == "OffsetTime">
	protected String currOffsetTime = "05:55:22+06:00";
	
	<#break>
    </#if>
    </#list>
	@PostConstruct
	public void init() {
	emfs = emf;
	}

	@AfterClass
	public static void cleanup() {
		EntityManager em = emfs.createEntityManager();
		em.getTransaction().begin();
	<#--	<#if ConnectionStringInfo.database == "h2">
		em.createNativeQuery("SET REFERENTIAL_INTEGRITY FALSE").executeUpdate();-->
		<#if ConnectionStringInfo.database == "mysql">
		em.createNativeQuery("SET FOREIGN_KEY_CHECKS = 0").executeUpdate();
		</#if>
		em.createNativeQuery("truncate table <#if Schema?? && Schema?has_content>[=Schema?lower_case].</#if><#if TableName??>[=TableName]<#else>[=ClassName?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]</#if> <#if ConnectionStringInfo.database == "postgresql">CASCADE</#if>").executeUpdate();
		<#assign cdList = []/>
		<#list Relationship as relationKey,relationValue>
		<#if !cdList?seq_contains(relationValue.eName)>
		<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))> 
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
		<#if !((ClassName == AuthenticationTable + "role" || ClassName == AuthenticationTable + "permission") && relationValue.eName == AuthenticationTable && !UserInput??) >
		em.createNativeQuery("truncate table <#if Schema?? && Schema?has_content>[=Schema?lower_case].</#if><#if relationValue.joinTableAnno??>[=relationValue.joinTableAnno]<#else>[=relationValue.eName?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]</#if> <#if ConnectionStringInfo.database == "postgresql">CASCADE</#if>").executeUpdate();
		<#else>
		em.createNativeQuery("truncate table <#if Schema?? && Schema?has_content>[=Schema?lower_case].</#if>f_user <#if ConnectionStringInfo.database == "postgresql">CASCADE</#if>").executeUpdate();
		</#if>
		<#assign cdList = cdList + [relationValue.eName]/>
		</#if> 
		</#if> 
		</#if>
		</#if>
		</#list>
		<#list DetailsMap as dkey, dvalue>
		<#if !(dkey == AuthenticationTable && (dkey == "Tokenverification" || dkey == "JwtEntity" || dkey == AuthenticationTable+"preference"))> 
		<#if !cdList?seq_contains(dkey)>
		<#if !((dkey == AuthenticationTable + "role" || dkey == dkey + "permission") && dkey == AuthenticationTable && !UserInput??) >
		em.createNativeQuery("truncate table <#if Schema?? && Schema?has_content>[=Schema?lower_case].</#if><#if dvalue.entityTableName??>[=dvalue.entityTableName]<#else>[=dkey?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]</#if> <#if ConnectionStringInfo.database == "postgresql">CASCADE</#if>").executeUpdate();
		<#else>
		em.createNativeQuery("truncate table <#if Schema?? && Schema?has_content>[=Schema?lower_case].</#if>f_user <#if ConnectionStringInfo.database == "postgresql">CASCADE</#if>").executeUpdate();
		</#if>
		</#if>
		</#if>
		</#list>
		<#if (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
		em.createNativeQuery("truncate table <#if Schema?? && Schema?has_content>[=Schema?lower_case].</#if><#if UserInput??>[=TableName]<#else>[=AuthenticationTable?uncap_first]</#if>preference <#if ConnectionStringInfo.database == "postgresql">CASCADE</#if>").executeUpdate();
 		<#if ProcessManagement>
 		em.createNativeQuery("truncate table <#if Schema?? && Schema?has_content>[=Schema?lower_case].</#if>act_id_user <#if ConnectionStringInfo.database == "postgresql">CASCADE</#if>").executeUpdate();
 		</#if>
	 	</#if>
	<#-- 	<#if ConnectionStringInfo.database == "h2">
		em.createNativeQuery("SET REFERENTIAL_INTEGRITY TRUE").executeUpdate(); -->
		<#if ConnectionStringInfo.database == "mysql">
		em.createNativeQuery("SET FOREIGN_KEY_CHECKS = 1").executeUpdate();
		</#if>
		em.getTransaction().commit();
	}
	
	<#list DetailsMap as dkey, dvalue>
	<#if !(dkey == AuthenticationTable && (dkey == "Tokenverification" || dkey == "JwtEntity" || dkey == AuthenticationTable+"preference"))> 
	public [=dkey] create[=dkey]Entity() {
	
		if(count[=dkey]>60) {
			count[=dkey] = 10;
		}

		if(dayCount>=31) {
			dayCount = 10;
			yearCount++;
		}
		
		[=dkey] [=dkey?uncap_first]Entity = new [=dkey?cap_first]();
		
	<#list dvalue.fieldsMap as fkey,fvalue>
	<#assign fType=fvalue.fieldType?lower_case>
		<#if AuthenticationFields?? && AuthenticationType == "database" && fvalue.fieldName == AuthenticationFields.EmailAddress.fieldName>
        [=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first]("bbc"+count[=dkey]+"@d.c");
		<#else>
		<#if fType == "long" || fType == "double" || fType == "biginteger">
		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first]([=fvalue.fieldType].valueOf(relationCount));
		<#elseif fType == "bigdecimal">
		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first](bigdec);
		bigdec = bigdec.add(BigDecimal.valueOf(1.2D));
		<#elseif fType == "integer">
		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first](relationCount);
		<#elseif fType == "short" || fType == "float">
		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first](([=fvalue.fieldType?uncap_first])relationCount);
		<#elseif fType == "boolean">
		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first](false);
		<#elseif fType == "date">
		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first](SearchUtils.stringToDate("19"+count[=dkey]+"-09-01 05:25:22"));
		<#elseif fType == "localdate">
		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first](SearchUtils.stringToLocalDate(yearCount+"-09-"+dayCount));
		<#elseif fType == "localdatetime">
		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first](SearchUtils.stringToLocalDateTime(yearCount+"-09-"+dayCount+" 05:25:22"));
		<#elseif fType == "localtime">
		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first](SearchUtils.stringToLocalTime("05:"+count[=dkey]+":22"));
		<#elseif fType == "offsetdatetime">
		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first](SearchUtils.stringToOffsetDateTime("19"+count[=dkey]+"-09-01 05:25:22+07:00"));
		<#elseif fType == "offsettime">
		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first](SearchUtils.stringToOffsetTime("05:"+count[=dkey]+":22+07:00"));
		<#elseif fType == "java.sql.time">
		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first](SearchUtils.stringToTime("05:"+count[=dkey]+":22"));
		<#elseif fType == "string">
		<#if ClassName == AuthenticationTable && fvalue.fieldName == "emailAddress">
		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first]("bbc"+ relationCount+"@d.c");
		<#else>
  		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first](String.valueOf(relationCount));
  		</#if>
		</#if> 
		</#if>
		<#assign enumKey = ClassName + "-" + fvalue.fieldType?cap_first>
		<#if EnumDetails[enumKey]?? && EnumDetails[enumKey].enumName?lower_case == fvalue.fieldType?lower_case>
  		<#list EnumDetails[enumKey].enumValues as ek, ev>
  		[=dkey?uncap_first]Entity.set[=fvalue.fieldName?cap_first]([=fvalue.fieldType?cap_first].[=ek]);
		<#break>
		</#list>
		</#if>
	</#list>
		[=dkey?uncap_first]Entity.setVersiono(0L);
		relationCount++;
	<#list dvalue.relationsMap as rkey, rvalue>
	<#if rvalue.relation == "ManyToOne" || rvalue.relation == "OneToOne">
	<#if rvalue.isParent==false>
	<#if dkey != rvalue.eName>
		[=rvalue.eName?cap_first] [=rvalue.fName?uncap_first]= create[=rvalue.eName?cap_first]Entity();
		[=dkey?uncap_first]Entity.set[=rvalue.fName?cap_first]([=rvalue.fName?uncap_first]);
		<#list rvalue.joinDetails as joinDetails>
		<#list dvalue.fieldsMap as key,value>
		<#if value.fieldName?uncap_first == joinDetails.joinColumn?uncap_first>
		<#if joinDetails.joinColumnType == "String">
	  	[=dkey?uncap_first]Entity.set[=joinDetails.joinColumn?cap_first]([=rvalue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]());
		<#elseif joinDetails.joinColumnType == "Boolean">
	  	[=dkey?uncap_first]Entity.set[=joinDetails.joinColumn?cap_first](false);
		<#elseif joinDetails.joinColumnType == "Integer">
		[=dkey?uncap_first]Entity.set[=joinDetails.joinColumn?cap_first](Integer.parseInt([=rvalue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "Double" || joinDetails.joinColumnType == "Short" || joinDetails.joinColumnType == "Long" || joinDetails.joinColumnType == "Float">
		[=dkey?uncap_first]Entity.set[=joinDetails.joinColumn?cap_first]([=joinDetails.joinColumnType?cap_first].parse[=joinDetails.joinColumnType?cap_first]([=rvalue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
		[=dkey?uncap_first]Entity.set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]([=rvalue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "Date" || joinDetails.joinColumnType == "LocalDate" || joinDetails.joinColumnType == "LocalDateTime" || joinDetails.joinColumnType == "LocalTime" || joinDetails.joinColumnType == "OffsetDateTime" || joinDetails.joinColumnType == "OffsetTime">
		[=dkey?uncap_first]Entity.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringTo[=joinDetails.joinColumnType?cap_first]([=joinDetails.joinColumnType?uncap_first]ToString([=rvalue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]())));
		<#elseif joinDetails.joinColumnType == "java.sql.Time">
		[=dkey?uncap_first]Entity.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime(timeToString([=rvalue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]())));
		</#if>
		</#if>
		</#list>
		</#list>
	</#if>	
	</#if>
	</#if>
	</#list>
		if(![=dkey?uncap_first]Repository.findAll().contains([=dkey?uncap_first]Entity))
		{
			 [=dkey?uncap_first]Entity = [=dkey?uncap_first]Repository.save([=dkey?uncap_first]Entity);
		}
		count[=dkey]++;
	    return [=dkey?uncap_first]Entity;
	}
	</#if>
	</#list>

	public [=ClassName] createEntity() {
	    <#list Relationship as relationKey,relationValue>
	    <#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))> 
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
		[=relationValue.eName?cap_first] [=relationValue.fName?uncap_first] = create[=relationValue.eName?cap_first]Entity();
		</#if> 
		</#if> 
		</#if>
		</#list>
	
		[=ClassName] [=ClassName?uncap_first]Entity = new [=ClassName]();
		<#list Fields as key,value>
		<#assign fType=value.fieldType?lower_case>
		<#if AuthenticationFields?? && AuthenticationType == "database" && value.fieldName == AuthenticationFields.EmailAddress.fieldName>
        [=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first]("bbc@d.c");
		<#else>
		<#if fType == "long">
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](1L);
		<#elseif fType == "integer">
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](1);
		<#elseif fType == "short">
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first]((short)1);
		<#elseif fType == "double">
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](1D);
		<#elseif fType == "float">
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](1F);
		<#elseif fType == "boolean">
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](false);
		<#elseif fType == "biginteger">
    	[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](new [=value.fieldType]("1"));
    	<#elseif fType == "bigdecimal">
    	<#if value.isPrimaryKey>
    	[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](bigdec);
    	bigdec = bigdec.add(BigDecimal.valueOf(1.2D));
    	<#else>
    	[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](new [=value.fieldType]("1.1"));
    	</#if>
    	<#elseif fType == "localdate">
    	[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](SearchUtils.stringToLocalDate("1996-09-01"));
    	<#elseif fType == "localdatetime">
    	[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](SearchUtils.stringToLocalDateTime("1996-09-01 09:15:22"));
    	<#elseif fType == "localtime">
    	[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](SearchUtils.stringToLocalTime("05:26:22"));
    	<#elseif fType == "offsetdatetime">
    	[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](SearchUtils.stringToOffsetDateTime("1996-09-01 09:15:22+07:00"));
    	<#elseif fType == "offsettime">
    	[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](SearchUtils.stringToOffsetTime("05:26:22+07:00"));
		<#elseif fType == "date">
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](SearchUtils.stringToDate("1996-09-01 05:15:22"));
		<#elseif fType == "java.sql.time">
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](SearchUtils.stringToTime("05:26:22"));
		<#elseif fType == "string">
		<#if ClassName == AuthenticationTable && value.fieldName == "emailAddress">
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first]("bbc@d.c");
		<#else>
		<#if value.colDefinition?? && value.colDefinition == "inet">
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](TestConstants.INET);
		<#elseif value.colDefinition?? && value.colDefinition == "json">
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](TestConstants.JSON);
		<#elseif value.colDefinition?? && value.colDefinition == "jsonb">
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](TestConstants.JSONB);
		<#elseif value.colDefinition?? && value.colDefinition == "xml">
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first](TestConstants.XML);
		<#else>
		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first]("1");
		</#if>
		</#if>
  		<#elseif fType == "char[]">
  		char[] [=value.fieldName?uncap_first] = {'c'};
  		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first]([=value.fieldName?uncap_first]);
  		<#elseif fType == "list<double>">
  		<#-- returns a fixed size list but ok to use in test cases-->
  		List<Double> [=value.fieldName?uncap_first] = Arrays.asList(1D);
  		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first]([=value.fieldName?uncap_first]);
		</#if>
		</#if>
		<#assign enumKey = ClassName + "-" + value.fieldType?cap_first>
		<#if EnumDetails[enumKey]??>
		</#if>
		<#if EnumDetails[enumKey]?? && EnumDetails[enumKey].enumName?lower_case == value.fieldType?lower_case>
		<#list EnumDetails[enumKey].enumValues as ek, ev>
  		[=ClassName?uncap_first]Entity.set[=value.fieldName?cap_first]([=value.fieldType?cap_first].[=ek]);
		<#break>
		</#list>
		</#if> 
		</#list>
		[=ClassName?uncap_first]Entity.setVersiono(0L);
		<#list Fields as key,value>
    	<#if value.fieldType == "Bigdecimal" && value.isPrimaryKey>
    	bigdec = bigdec.add(BigDecimal.valueOf(1.2D));
    	relationCount++;
    	<#break>
    	</#if>
    	</#list>
		<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
		<#if relationValue.relation == "ManyToOne">
		[=ClassName?uncap_first]Entity.set[=relationValue.fName?cap_first]([=relationValue.fName?uncap_first]);
		</#if>
		<#list relationValue.joinDetails as joinDetails>
		<#list Fields as key,value>
		<#if value.fieldName?uncap_first == joinDetails.joinColumn?uncap_first>
		<#if joinDetails.joinColumnType == "String">
	  	[=ClassName?uncap_first]Entity.set[=joinDetails.joinColumn?cap_first]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]());
		<#elseif joinDetails.joinColumnType == "Integer">
		[=ClassName?uncap_first]Entity.set[=joinDetails.joinColumn?cap_first](Integer.parseInt([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "Double" || joinDetails.joinColumnType == "Short" || joinDetails.joinColumnType == "Long" || joinDetails.joinColumnType == "Float" || joinDetails.joinColumnType == "Boolean">
		[=ClassName?uncap_first]Entity.set[=joinDetails.joinColumn?cap_first]([=joinDetails.joinColumnType?cap_first].parse[=joinDetails.joinColumnType?cap_first]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
		[=ClassName?uncap_first]Entity.set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "Date" || joinDetails.joinColumnType == "LocalDate" || joinDetails.joinColumnType == "LocalDateTime" || joinDetails.joinColumnType == "LocalTime" || joinDetails.joinColumnType == "OffsetDateTime" || joinDetails.joinColumnType == "OffsetTime">
		[=ClassName?uncap_first]Entity.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringTo[=joinDetails.joinColumnType?cap_first]([=joinDetails.joinColumnType?uncap_first]ToString([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]())));
		<#elseif joinDetails.joinColumnType == "java.sql.Time">
		[=ClassName?uncap_first]Entity.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime(timeToString([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]())));
		</#if>
		</#if>
		</#list>
		</#list>
		</#if> 
		</#if> 
		</#list>
		
		return [=ClassName?uncap_first]Entity;
	}
	<#if FileFieldsMap?? && FileFieldsMap?size gt 0>
	public MultiValueMap<String, String> createInputParams() {
    	MultiValueMap<String,String> map = new LinkedMultiValueMap<String, String>();
    	<#list Fields as key,value>
    	<#assign fieldType = value.fieldType?lower_case>
	    <#if CreateUpdateFields?seq_contains(key)>
	    <#if !value.isAutogenerated>
        <#if AuthenticationFields?? && AuthenticationType == "database" && value.fieldName == AuthenticationFields.EmailAddress.fieldName>
        map.add("[=value.fieldName?uncap_first]","abc@d.c");
		<#else>
		<#assign enumKey = ClassName + "-" + value.fieldType?cap_first>
		<#if 
			(value.isByteField && value.fieldType?lower_case != "byte[]")
			|| fieldType == "short"
			|| fieldType == "long"
			|| fieldType == "short"
			|| fieldType == "double"
			|| fieldType == "float">
		map.add("[=value.fieldName?uncap_first]","5");
		<#elseif EnumDetails[enumKey]?? && EnumDetails[enumKey].enumName?lower_case == value.fieldType?lower_case>
		<#list EnumDetails[enumKey].enumValues as ek, ev>
  		map.add("[=value.fieldName?uncap_first]",[=value.fieldType?cap_first].[=ek]);
		<#break>
		</#list>
		<#elseif fieldType == "boolean">
		map.add("[=value.fieldName?uncap_first]","false");
		<#elseif value.fieldType == "BigInteger">
		map.add("[=value.fieldName?uncap_first]","5");
		<#elseif value.fieldType == "BigDecimal">
		map.add("[=value.fieldName?uncap_first]","5.5");
    	<#elseif value.fieldType == "LocalDate">
    	map.add("[=value.fieldName?uncap_first]","1996-08-10");
    	<#elseif value.fieldType == "LocalDateTime">
    	map.add("[=value.fieldName?uncap_first]", "1996-08-10 05:25:22"));
    	<#elseif value.fieldType == "LocalTime">
    	map.add("[=value.fieldName?uncap_first]", "05:26:23");
    	<#elseif value.fieldType == "OffsetDateTime">
    	map.add("[=value.fieldName?uncap_first]", "1996-08-10 05:25:22+07:00");
    	<#elseif value.fieldType == "OffsetTime">
    	map.add("[=value.fieldName?uncap_first]", "05:26:23+07:00");
		<#elseif fieldType == "date">
		map.add("[=value.fieldName?uncap_first]", "1996-08-10 05:25:22");
		<#elseif fieldType == "java.sql.time">
		map.add("[=value.fieldName?uncap_first]", "05:26:23");
		<#elseif fieldType == "string">
  		<#if ClassName == AuthenticationTable && value.fieldName == "emailAddress">
		map.add("[=value.fieldName?uncap_first]","abc5@d.c");
		<#else>
		<#if value.colDefinition?? && value.colDefinition == "inet">
		map.add("[=value.fieldName?uncap_first]",TestConstants.INET);
		<#elseif value.colDefinition?? && value.colDefinition == "json">
		map.add("[=value.fieldName?uncap_first]",TestConstants.JSON);
		<#elseif value.colDefinition?? && value.colDefinition == "jsonb">
		map.add("[=value.fieldName?uncap_first]",TestConstants.JSONB);
		<#elseif value.colDefinition?? && value.colDefinition == "xml">
		map.add("[=value.fieldName?uncap_first]",TestConstants.XML);
		<#else>
  		map.add("[=value.fieldName?uncap_first]","5");
  		</#if>
  		</#if>
		</#if> 
		</#if>
		</#if>
		</#if>
		</#list>
		
		<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
		<#if relationValue.relation == "OneToOne">
		count[=relationValue.eName]++;
	    </#if>
	    
		[=relationValue.eName?cap_first]Entity [=relationValue.fName?uncap_first] =  create[=relationValue.eName?cap_first]Entity();

		<#list relationValue.joinDetails as joinDetails>
		<#list relationValue.fDetails as value>
		<#if value.fieldName==joinDetails.referenceColumn>
		<#assign jtype = joinDetails.joinColumnType?lower_case>
		<#if jtype == "string" || jtype == "integer" || jtype == "double" || jtype == "short" ||
			 jtype == "long" || jtype == "float" || jtype == "biginteger" || jtype == "bigdecimal" ||
			 jtype == "date" || jtype == "localdate" || jtype == "localdatetime" || jtype == "localtime" || 
		     jtype == "offsetdatetime" || jtype == "offsettime" || jtype == "java.sql.time">
		map.add("[=joinDetails.joinColumn?uncap_first]", "[=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()");
		<#elseif jtype == "Boolean">
	  	map.add("[=joinDetails.joinColumn?uncap_first]", "false");
		</#if>
		</#if>
		</#list>
		</#list>
		</#if> 
		</#if> 
		</#list>
		
		
    	return map;
    }
    
    public MultiValueMap<String, String> createUpdateParams() {
    	MultiValueMap<String,String> map = new LinkedMultiValueMap<String, String>();
    	<#list Fields as key,value>
    	<#assign fieldType = value.fieldType?lower_case>
	    <#if CreateUpdateFields?seq_contains(key)>
	    <#if !value.isAutogenerated>
        <#if AuthenticationFields?? && AuthenticationType == "database" && value.fieldName == AuthenticationFields.EmailAddress.fieldName>
        map.add("[=value.fieldName?uncap_first]","abc@d.c");
		<#else>
		<#assign enumKey = ClassName + "-" + value.fieldType?cap_first>
		<#if 
			(value.isByteField && value.fieldType?lower_case != "byte[]")
			|| fieldType == "short"
			|| fieldType == "long"
			|| fieldType == "short"
			|| fieldType == "double"
			|| fieldType == "float">
		map.add("[=value.fieldName?uncap_first]","4");
		<#elseif EnumDetails[enumKey]?? && EnumDetails[enumKey].enumName?lower_case == value.fieldType?lower_case>
		<#list EnumDetails[enumKey].enumValues as ek, ev>
  		map.add("[=value.fieldName?uncap_first]",[=value.fieldType?cap_first].[=ek]);
		<#break>
		</#list>
		<#elseif fieldType == "boolean">
		map.add("[=value.fieldName?uncap_first]","false");
		<#elseif value.fieldType == "BigInteger">
		map.add("[=value.fieldName?uncap_first]","4");
		<#elseif value.fieldType == "BigDecimal">
		map.add("[=value.fieldName?uncap_first]","4.5");
    	<#elseif value.fieldType == "LocalDate">
    	map.add("[=value.fieldName?uncap_first]","1996-08-10");
    	<#elseif value.fieldType == "LocalDateTime">
    	map.add("[=value.fieldName?uncap_first]", "1996-08-10 05:25:22"));
    	<#elseif value.fieldType == "LocalTime">
    	map.add("[=value.fieldName?uncap_first]", "05:26:23");
    	<#elseif value.fieldType == "OffsetDateTime">
    	map.add("[=value.fieldName?uncap_first]", "1996-08-10 05:25:22+07:00");
    	<#elseif value.fieldType == "OffsetTime">
    	map.add("[=value.fieldName?uncap_first]", "05:26:23+07:00");
		<#elseif fieldType == "date">
		map.add("[=value.fieldName?uncap_first]", "1996-08-10 05:25:22");
		<#elseif fieldType == "java.sql.time">
		map.add("[=value.fieldName?uncap_first]", "05:26:23");
		<#elseif fieldType == "string">
  		<#if ClassName == AuthenticationTable && value.fieldName == "emailAddress">
		map.add("[=value.fieldName?uncap_first]","abc5@d.c");
		<#else>
  		<#if value.colDefinition?? && value.colDefinition == "inet">
		map.add("[=value.fieldName?uncap_first]",TestConstants.INET);
		<#elseif value.colDefinition?? && value.colDefinition == "json">
		map.add("[=value.fieldName?uncap_first]",TestConstants.JSON);
		<#elseif value.colDefinition?? && value.colDefinition == "jsonb">
		map.add("[=value.fieldName?uncap_first]",TestConstants.JSONB);
		<#elseif value.colDefinition?? && value.colDefinition == "xml">
		map.add("[=value.fieldName?uncap_first]",TestConstants.XML);
		<#else>
  		map.add("[=value.fieldName?uncap_first]","4");
  		</#if>
  		</#if>
		</#if>
		</#if>
		</#if>
		</#if>
		</#list>
		
		<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
		<#if relationValue.relation == "OneToOne">
		count[=relationValue.eName]++;
	    </#if>
	    
		[=relationValue.eName?cap_first]Entity [=relationValue.fName?uncap_first] =  create[=relationValue.eName?cap_first]Entity();

		<#list relationValue.joinDetails as joinDetails>
		<#list relationValue.fDetails as value>
		<#if value.fieldName==joinDetails.referenceColumn>
		<#assign jtype = joinDetails.joinColumnType?lower_case>
		<#if jtype == "string" || jtype == "integer" || jtype == "double" || jtype == "short" ||
			 jtype == "long" || jtype == "float" || jtype == "biginteger" || jtype == "bigdecimal" ||
			 jtype == "date" || jtype == "localdate" || jtype == "localdatetime" || jtype == "localtime" || 
		     jtype == "offsetdatetime" || jtype == "offsettime" || jtype == "java.sql.time">
		map.add("[=joinDetails.joinColumn?uncap_first]", "[=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()");
		<#elseif jtype == "Boolean">
	  	map.add("[=joinDetails.joinColumn?uncap_first]", "false");
		</#if>
		</#if>
		</#list>
		</#list>
		</#if> 
		</#if> 
		</#list>
    	return map;
    }
    <#else>
    public Create[=ClassName]Input create[=ClassName]Input() {
	
	    Create[=ClassName]Input [=ClassName?uncap_first]Input = new Create[=ClassName]Input();
	    <#list Fields as key,value>
	    <#if CreateUpdateFields?seq_contains(key)>
	    <#if !value.isAutogenerated>
        <#if AuthenticationFields?? && AuthenticationType == "database" && value.fieldName == AuthenticationFields.EmailAddress.fieldName>
        [=ClassName?uncap_first]Input.set[=value.fieldName?cap_first]("pmk@d.c");
		<#else>
		<#assign enumKey = ClassName + "-" + value.fieldType?cap_first>
		<#if value.fieldType?lower_case == "long">
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](5L);
		<#elseif value.fieldType?lower_case == "integer">
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](5);
		<#elseif value.fieldType?lower_case == "short">
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first]((short)5);
		<#elseif value.fieldType?lower_case == "double">
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](5D);
		<#elseif value.fieldType?lower_case == "float">
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](5F);
		<#elseif value.fieldType?lower_case == "boolean">
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](false);
		<#elseif value.fieldType == "BigInteger">
    	[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](new [=value.fieldType]("5"));
    	<#elseif value.fieldType == "BigDecimal">
    	[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](new [=value.fieldType]("5.8"));
    	<#elseif value.fieldType == "LocalDate">
    	[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](SearchUtils.stringToLocalDate("1996-08-10"));
    	<#elseif value.fieldType == "LocalDateTime">
    	[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](SearchUtils.stringToLocalDateTime("1996-08-10 05:25:22"));
    	<#elseif value.fieldType == "LocalTime">
    	[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](SearchUtils.stringToLocalTime("05:26:23"));
    	<#elseif value.fieldType == "OffsetDateTime">
    	[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](SearchUtils.stringToOffsetDateTime("1996-08-10 05:25:22+07:00"));
    	<#elseif value.fieldType == "OffsetTime">
    	[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](SearchUtils.stringToOffsetTime("05:26:23+07:00"));
		<#elseif value.fieldType?lower_case == "date">
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](SearchUtils.stringToDate("1996-08-10 05:25:22"));
		<#elseif value.fieldType?lower_case == "java.sql.time">
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](SearchUtils.stringToTime("05:26:23"));
		<#elseif value.fieldType?lower_case == "string">
  		<#if ClassName == AuthenticationTable && value.fieldName == "emailAddress">
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first]("pmlo@d.c");
		<#else>
		<#if value.colDefinition?? && value.colDefinition == "inet">
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](TestConstants.INET);
		<#elseif value.colDefinition?? && value.colDefinition == "json">
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](TestConstants.JSON);
		<#elseif value.colDefinition?? && value.colDefinition == "jsonb">
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](TestConstants.JSONB);
		<#elseif value.colDefinition?? && value.colDefinition == "xml">
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](TestConstants.XML);
		<#else>
  		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first]("5");
  		</#if>
  		</#if>
  		<#elseif EnumDetails[enumKey]?? && EnumDetails[enumKey].enumName?lower_case == value.fieldType?lower_case>
		<#list EnumDetails[enumKey].enumValues as ek, ev>
  		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first]([=value.fieldType?cap_first].[=ek]);
		<#break>
		</#list>
		</#if>
		</#if>
		</#if>
		</#if>
		</#list>
		
		return [=ClassName?uncap_first]Input;
	}
    </#if>

	public [=ClassName] createNewEntity() {
		[=ClassName] [=ClassName?uncap_first] = new [=ClassName]();
		<#list Fields as key,value>
		<#if AuthenticationFields?? && AuthenticationType == "database" && value.fieldName == AuthenticationFields.EmailAddress.fieldName>
        [=ClassName?uncap_first].set[=value.fieldName?cap_first]("bmc@d.c");
		<#else>
		<#assign enumKey = ClassName + "-" + value.fieldType?cap_first>
		<#if value.fieldType?lower_case == "long">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](3L);
		<#elseif value.fieldType?lower_case == "integer">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](3);
		<#elseif value.fieldType?lower_case == "short">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first]((short)3);
		<#elseif value.fieldType?lower_case == "double">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](3D);
		<#elseif value.fieldType?lower_case == "float">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](3F);
		<#elseif value.fieldType?lower_case == "boolean">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](false);
		<#elseif value.fieldType == "BigInteger">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](new [=value.fieldType]("3"));
    	<#elseif value.fieldType == "BigDecimal">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](new [=value.fieldType]("3.3"));
    	<#elseif value.fieldType == "LocalDate">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToLocalDate("1996-08-11"));
    	<#elseif value.fieldType == "LocalDateTime">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToLocalDateTime("1996-08-11 05:35:22"));
    	<#elseif value.fieldType == "LocalTime">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToLocalTime("07:28:23"));
    	<#elseif value.fieldType == "OffsetDateTime">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToOffsetDateTime("1996-08-11 05:35:22+07:00"));
    	<#elseif value.fieldType == "OffsetTime">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToOffsetTime("07:28:23+07:00"));
		<#elseif value.fieldType?lower_case == "date">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToDate("1996-08-11 05:35:22"));
		<#elseif value.fieldType?lower_case == "java.sql.time">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToTime("07:28:23"));
		<#elseif value.fieldType?lower_case == "string">
  		<#if ClassName == AuthenticationTable && value.fieldName == "emailAddress">
  		[=ClassName?uncap_first].set[=value.fieldName?cap_first]("bmc@d.c");
		<#else>
		<#if value.colDefinition?? && value.colDefinition == "inet">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](TestConstants.INET);
		<#elseif value.colDefinition?? && value.colDefinition == "json">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](TestConstants.JSON);
		<#elseif value.colDefinition?? && value.colDefinition == "jsonb">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](TestConstants.JSONB);
		<#elseif value.colDefinition?? && value.colDefinition == "xml">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](TestConstants.XML);
		<#else>
		[=ClassName?uncap_first].set[=value.fieldName?cap_first]("3");
		</#if>
  		</#if>
  		<#elseif EnumDetails[enumKey]?? && EnumDetails[enumKey].enumName?lower_case == value.fieldType?lower_case>
		<#list EnumDetails[enumKey].enumValues as ek, ev>
  		[=ClassName?uncap_first].set[=value.fieldName?cap_first]([=value.fieldType?cap_first].[=ek]);
		<#break>
		</#list>
		</#if> 
		</#if>
		</#list>
		
		return [=ClassName?uncap_first];
	}
	
	public [=ClassName] createUpdateEntity() {
		[=ClassName] [=ClassName?uncap_first] = new [=ClassName]();
		<#list Fields as key,value>
		<#if AuthenticationFields?? && AuthenticationType == "database" && value.fieldName == AuthenticationFields.EmailAddress.fieldName>
        [=ClassName?uncap_first].set[=value.fieldName?cap_first]("pmlp@d.c");
		<#else>
		<#assign enumKey = ClassName + "-" + value.fieldType?cap_first>
		<#if value.fieldType?lower_case == "long">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](4L);
		<#elseif value.fieldType?lower_case == "integer">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](4);
		<#elseif value.fieldType?lower_case == "short">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first]((short)4);
		<#elseif value.fieldType?lower_case == "double">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](4D);
		<#elseif value.fieldType?lower_case == "float">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](4F);
		<#elseif value.fieldType?lower_case == "boolean">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](false);
		<#elseif value.fieldType == "BigInteger">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](new [=value.fieldType]("3"));
    	<#elseif value.fieldType == "BigDecimal">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](new [=value.fieldType]("3.3"));
    	<#elseif value.fieldType == "LocalDate">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToLocalDate("1996-09-09"));
    	<#elseif value.fieldType == "LocalDateTime">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToLocalDateTime("1996-09-09 05:45:22"));
    	<#elseif value.fieldType == "LocalTime">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToLocalTime("09:52:21"));
    	<#elseif value.fieldType == "OffsetDateTime">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToOffsetDateTime("1996-09-09 05:45:22+07:00"));
    	<#elseif value.fieldType == "OffsetTime">
    	[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToOffsetTime("09:52:21+07:00"));
		<#elseif value.fieldType?lower_case == "date">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToDate("1996-09-09 05:45:22"));
		<#elseif value.fieldType?lower_case == "java.sql.time">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToTime("09:52:21"));
		<#elseif value.fieldType?lower_case == "string">
  		<#if ClassName == AuthenticationTable && value.fieldName == "emailAddress">
  		[=ClassName?uncap_first].set[=value.fieldName?cap_first]("ppk@d.c");
		<#else>
		<#if value.colDefinition?? && value.colDefinition == "inet">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](TestConstants.INET);
		<#elseif value.colDefinition?? && value.colDefinition == "json">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](TestConstants.JSON);
		<#elseif value.colDefinition?? && value.colDefinition == "jsonb">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](TestConstants.JSONB);
		<#elseif value.colDefinition?? && value.colDefinition == "xml">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](TestConstants.XML);
		<#else>
		[=ClassName?uncap_first].set[=value.fieldName?cap_first]("4");
		</#if>
  		</#if>
		<#elseif EnumDetails[enumKey]?? && EnumDetails[enumKey].enumName?lower_case == value.fieldType?lower_case>
		<#list EnumDetails[enumKey].enumValues as ek, ev>
  		[=ClassName?uncap_first].set[=value.fieldName?cap_first]([=value.fieldType?cap_first].[=ek]);
		<#break>
		</#list>
		</#if>
		</#if> 
		</#list>
		
		return [=ClassName?uncap_first];
	}
	@Before
	public void setup() {
		MockitoAnnotations.initMocks(this);
    
		final [=ClassName]Controller [=ClassName?uncap_first]Controller = new [=ClassName]Controller([=ClassName?uncap_first]AppService,<#assign aList = []/><#list Relationship as relationKey,relationValue><#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))><#if !BackendExcludedEntityList?seq_contains(relationValue.eName)> <#if !aList?seq_contains(relationValue.eName)><#if ClassName != relationValue.eName && relationValue.eName !="OneToMany">[=relationValue.eName?uncap_first]AppService,<#assign aList = aList + [relationValue.eName]/></#if></#if></#if></#if></#list>
		<#if (AuthenticationType == "database" || AuthenticationType == "ldap")><#if ClassName == AuthenticationTable><#if AuthenticationType == "database">pEncoder,</#if></#if><#if ClassName == AuthenticationTable || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+ "permission" ><#if !(AuthenticationType == "ldap" && (ClassName == AuthenticationTable || (!IsUsers && (ClassName == AuthenticationTable+"role"))))><#if AuthenticationType != "oidc">jwtAppService,</#if></#if></#if></#if>logHelper,env);
		when(logHelper.getLogger()).thenReturn(loggerMock);
		doNothing().when(loggerMock).error(anyString());

		this.mvc = MockMvcBuilders.standaloneSetup([=ClassName?uncap_first]Controller)
				.setCustomArgumentResolvers(sortArgumentResolver)
				.setControllerAdvice()
				.build();
	}

	@Before
	public void initTest() {

		[=ClassName?uncap_first]= createEntity();
		List<[=ClassName]> list= [=ClassName?uncap_first]_repository.findAll();
		if(!list.contains([=ClassName?uncap_first])) {
			[=ClassName?uncap_first]=[=ClassName?uncap_first]_repository.save([=ClassName?uncap_first]);
			<#if (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
 		    <#if ProcessManagement>
 		    ActIdUserEntity actIdUser = actIdUserMapper.createUsersEntityToActIdUserEntity(user);
 		    if(!actIdUserRepo.findAll().contains(actIdUser)) {
 				idmIdentityService.createUser(user, actIdUser);
 		    }
 		    </#if>
	 		</#if>
		}

	}
	
	@Test
	public void FindById_IdIsValid_ReturnStatusOk() throws Exception {
	
		mvc.perform(get("/[=ClassName?uncap_first]/<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">[=key]="+ [=value?uncap_first]ToString([=ClassName?uncap_first].get[=key?cap_first]())<#elseif value == "java.sql.Time">[=key]="+ timeToString([=ClassName?uncap_first].get[=key?cap_first]()) <#else>[=key]=" + [=ClassName?uncap_first].get[=key?cap_first]()</#if><#sep>+ ",</#list><#else><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">"+ [=value?uncap_first]ToString([=ClassName?uncap_first].get[=key?cap_first]())<#elseif value == "java.sql.Time">"+ timeToString([=ClassName?uncap_first].get[=key?cap_first]()) <#else>" + [=ClassName?uncap_first].get[=key?cap_first]()</#if></#list></#if>+"/")
				.contentType(MediaType.APPLICATION_JSON))
		.andExpect(status().isOk());
	}  

	@Test
	public void FindById_IdIsNotValid_ReturnStatusNotFound() {

		 org.assertj.core.api.Assertions.assertThatThrownBy(() -> mvc.perform(get("/[=ClassName?uncap_first]/<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">[=key]="+ curr[=value?cap_first] + "<#elseif value == "java.sql.Time">[=key]="+ currTime + "<#else>[=key]=999</#if><#sep>,</#list><#else><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">"+ curr[=value?cap_first] + "<#elseif value == "java.sql.Time">"+ currTime + "<#else>999</#if></#list></#if>")
				.contentType(MediaType.APPLICATION_JSON))
					.andExpect(status().isOk())).hasCause(new EntityNotFoundException("Not found"));

	}
	<#if !((AuthenticationType == "ldap" || AuthenticationType == "oidc") && (ClassName == AuthenticationTable || (!IsUsers && (ClassName == AuthenticationTable+"role" || ClassName == "Role"))))>
	<#if (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
	@Test
	public void Create[=AuthenticationTable]_[=AuthenticationTable]DoesNotExist_ReturnStatusOk() throws Exception {
	    <#if AuthenticationFields??>
		<#list AuthenticationFields as authKey,authValue>
        <#if authKey== "UserName">
        Mockito.doReturn(null).when([=ClassName?uncap_first]AppService).findBy[=authValue.fieldName?cap_first](anyString());
	    <#break>
	    </#if> 
	    </#list>
	    <#else>
	    Mockito.doReturn(null).when([=ClassName?uncap_first]AppService).findByUserName(anyString());
	    </#if>
	  
		Create[=AuthenticationTable]Input [=ClassName?uncap_first] = create[=AuthenticationTable]Input();
		ObjectWriter ow = new ObjectMapper().registerModule(new JavaTimeModule()).disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS).writer().withDefaultPrettyPrinter();
		String json = ow.writeValueAsString([=ClassName?uncap_first]);
		
		<#if (ClassName == AuthenticationTable +"permission" || ClassName == AuthenticationTable +"role") && AuthenticationType != "oidc">
		doNothing().when(jwtAppService).deleteAllUserTokens(<#if AuthenticationType!= "none"><#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName">any([=authValue.fieldType].class)</#if></#list><#else>anyString()</#if></#if>);  
		</#if>
		
		mvc.perform(post("/[=ClassName?uncap_first]").contentType(MediaType.APPLICATION_JSON).content(json))
		  .andExpect(status().isOk());
		 
		 [=ClassName?uncap_first]_repository.delete(createNewEntity());
		 
		 <#if ProcessManagement>
 		 <#if AuthenticationFields??>
 		 <#list AuthenticationFields as authKey,authValue>
          <#if authKey== "UserName">
 		 idmIdentityService.deleteUser(createNewEntity().get[=authValue.fieldName?cap_first]());
 		 <#break>
 	    </#if> 
 	    </#list>
 	    <#else>
 	    idmIdentityService.deleteUser(createNewEntity().getUserName());
 	    </#if>
	 		 </#if>
	}  
    
	@Test
	public void Create[=ClassName]_[=ClassName]AlreadyExists_ThrowEntityExistsException() throws Exception {
	    Find[=ClassName]By<#if AuthenticationFields??>[=AuthenticationFields["UserName"].fieldName?cap_first]<#else>Name</#if>Output output= new Find[=ClassName]By<#if AuthenticationFields??>[=AuthenticationFields["UserName"].fieldName?cap_first]<#else>Name</#if>Output();
	    <#list Fields as key,value>
	    <#if CreateUpdateFields?seq_contains(key)>
		<#if value.isNullable==false>
		<#if !(AuthenticationFields?? && (AuthenticationType == "database" && AuthenticationFields.Password.fieldName == key))>
		<#if AuthenticationFields?? && AuthenticationType == "database" &&  key == AuthenticationFields.EmailAddress.fieldName>
        output.set[=value.fieldName?cap_first]("bpc@g.c");
		<#else>
		<#assign enumKey = ClassName + "-" + value.fieldType?cap_first>
		<#if value.fieldType?lower_case == "long">
		output.set[=key?cap_first](1L);
		<#elseif value.fieldType?lower_case == "integer">
		output.set[=key?cap_first](1);
		<#elseif value.fieldType?lower_case == "short">
		output.set[=key?cap_first]((short)1);
		<#elseif value.fieldType?lower_case == "double">
		output.set[=key?cap_first](1D);
		<#elseif value.fieldType?lower_case == "float">
		output.set[=key?cap_first](1F);
		<#elseif value.fieldType?lower_case == "boolean">
		output.set[=key?cap_first](false);
		<#elseif value.fieldType?lower_case == "biginteger">
		output.set[=key?cap_first](new [=value.fieldType]("1"));
		<#elseif value.fieldType?lower_case == "bigdecimal">
		output.set[=key?cap_first](new [=value.fieldType]("1.2"));
		<#elseif value.fieldType?lower_case == "date">
		output.set[=key?cap_first](SearchUtils.stringToDate("1996-08-22 04:45:22"));
		<#elseif value.fieldType?lower_case == "localdate">
		output.set[=key?cap_first](SearchUtils.stringToLocalDate("1996-08-22 04:45:22"));
		<#elseif value.fieldType?lower_case == "localdatetime">
		output.set[=key?cap_first](SearchUtils.stringToLocalDateTime("1996-08-22 04:45:22"));
		<#elseif value.fieldType?lower_case == "localtime">
		output.set[=key?cap_first](SearchUtils.stringToLocalTime("08:46:23"));
		<#elseif value.fieldType?lower_case == "offsetdatetime">
		output.set[=key?cap_first](SearchUtils.stringToOffsetDateTime("1996-08-22 04:45:22+07:00"));
		<#elseif value.fieldType?lower_case == "offsettime">
		output.set[=key?cap_first](SearchUtils.stringToOffsetTime("08:46:23+07:00"));
		<#elseif value.fieldType?lower_case == "java.sql.time">
		output.set[=key?cap_first](SearchUtils.stringToTime("08:46:23"));
		<#elseif value.fieldType?lower_case == "string">
		<#if ClassName == AuthenticationTable && value.fieldName == "emailAddress">
		output.set[=value.fieldName?cap_first]("bpc@g.c");
		<#elseif !(ClassName == AuthenticationTable && value.fieldName == "password")>
		<#if value.colDefinition?? && value.colDefinition == "inet">
		output.set[=value.fieldName?cap_first](TestConstants.INET);
		<#elseif value.colDefinition?? && value.colDefinition == "json">
		output.set[=value.fieldName?cap_first](TestConstants.JSON);
		<#elseif value.colDefinition?? && value.colDefinition == "jsonb">
		output.set[=value.fieldName?cap_first](TestConstants.JSONB);
		<#elseif value.colDefinition?? && value.colDefinition == "xml">
		output.set[=value.fieldName?cap_first](TestConstants.XML);
		<#else>
  		output.set[=key?cap_first]("1");
  		</#if>
  		</#if>
		<#elseif EnumDetails[enumKey]?? && EnumDetails[enumKey].enumName?lower_case == value.fieldType?lower_case>
		<#list EnumDetails[enumKey].enumValues as ek, ev>
  		output.set[=value.fieldName?cap_first]([=value.fieldType?cap_first].[=ek]);
		<#break>
		</#list>
		</#if> 
		</#if> 
		</#if>
		</#if>
		</#if>
		</#list>

        <#if AuthenticationFields??>
		<#list AuthenticationFields as authKey,authValue>
        <#if authKey== "UserName">
        Mockito.doReturn(output).when([=ClassName?uncap_first]AppService).findBy[=authValue.fieldName?cap_first](anyString());
	    Create[=ClassName]Input [=ClassName?uncap_first] = create[=ClassName]Input();
	    ObjectWriter ow = new ObjectMapper().registerModule(new JavaTimeModule()).disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS).writer().withDefaultPrettyPrinter();
	
		String json = ow.writeValueAsString([=ClassName?uncap_first]);
       
        org.assertj.core.api.Assertions.assertThatThrownBy(() -> mvc.perform(post("/[=ClassName?uncap_first]")
        		.contentType(MediaType.APPLICATION_JSON).content(json))
         .andExpect(status().isOk())).hasCause(new EntityExistsException("There already exists a [=ClassName?uncap_first] with [=authValue.fieldName?cap_first] =" + [=ClassName?uncap_first].get[=authValue.fieldName?cap_first]()));
	    <#break>
	    </#if> 
	    </#list>
	    <#else>
	    Mockito.doReturn(output).when([=ClassName?uncap_first]AppService).findByUserName(anyString());
	    Create[=ClassName]Input [=ClassName?uncap_first] = create[=ClassName]Input();
	    ObjectWriter ow = new ObjectMapper().registerModule(new JavaTimeModule()).disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS).writer().withDefaultPrettyPrinter();
		String json = ow.writeValueAsString([=ClassName?uncap_first]);
       
        org.assertj.core.api.Assertions.assertThatThrownBy(() -> mvc.perform(post("/[=ClassName?uncap_first]")
        		.contentType(MediaType.APPLICATION_JSON).content(json))
         .andExpect(status().isOk())).hasCause(new EntityExistsException("There already exists a [=ClassName?uncap_first] with UserName =" + [=ClassName?uncap_first].getUserName()));
	   
	    </#if>
	} 
	<#else>
	@Test
	public void Create[=ClassName]_[=ClassName]DoesNotExist_ReturnStatusOk() throws Exception {
		<#if !FileFieldsMap?? || FileFieldsMap?size == 0>
		Create[=ClassName]Input [=ClassName?uncap_first]Input = create[=ClassName]Input();	
		
		<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
		<#if relationValue.relation == "OneToOne">
		count[=relationValue.eName]++;
	    </#if>
	    
		[=relationValue.eName?cap_first] [=relationValue.fName?uncap_first] =  create[=relationValue.eName?cap_first]Entity();

		<#list relationValue.joinDetails as joinDetails>
		<#list relationValue.fDetails as value>
		<#if value.fieldName==joinDetails.referenceColumn>
		<#if joinDetails.joinColumnType == "String">
	  	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]());
		<#elseif joinDetails.joinColumnType == "Boolean">
	  	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](false);
		<#elseif joinDetails.joinColumnType == "Integer">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](Integer.parseInt([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "Double" || joinDetails.joinColumnType == "Short" || joinDetails.joinColumnType == "Long" || joinDetails.joinColumnType == "Float">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first]([=joinDetails.joinColumnType?cap_first].parse[=joinDetails.joinColumnType?cap_first]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
	    <#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
	    <#elseif joinDetails.joinColumnType == "Date" || joinDetails.joinColumnType == "LocalDate" || joinDetails.joinColumnType == "LocalDateTime" || joinDetails.joinColumnType == "LocalTime" || joinDetails.joinColumnType == "OffsetDateTime" || joinDetails.joinColumnType == "OffsetTime">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringTo[=joinDetails.joinColumnType?cap_first]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "java.sql.Time">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		</#if>
		</#if>
		</#list>
		</#list>
		</#if> 
		</#if> 
		</#list>
		</#if>
		<#if ClassName == "Rolepermission" && (AuthenticationType == "database" || UserOnly)>
		doNothing().when([=ClassName?uncap_first]AppService).deleteUserTokens(anyLong());
		</#if>
		<#if (ClassName == AuthenticationTable +"permission" || ClassName == AuthenticationTable +"role") && AuthenticationType != "oidc">
		doNothing().when(jwtAppService).deleteAllUserTokens(<#if AuthenticationType!= "none"><#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName">any([=authValue.fieldType].class)</#if></#list><#else>anyString()</#if></#if>);  
		</#if>
		
		<#if !FileFieldsMap?? || FileFieldsMap?size == 0>
		ObjectWriter ow = new ObjectMapper().registerModule(new JavaTimeModule()).disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS).writer().withDefaultPrettyPrinter();
	
		String json = ow.writeValueAsString([=ClassName?uncap_first]Input);

		mvc.perform(post("/[=ClassName?uncap_first]").contentType(MediaType.APPLICATION_JSON).content(json))
		.andExpect(status().isOk());
        <#else>
        mvc.perform(MockMvcRequestBuilders.multipart("/t1")
        		<#list FileFieldsMap as fileFieldKey,fileFieldValue>
                .file("[=fileFieldKey]", "ABC".getBytes("UTF-8"))
                </#list>
                .params(createInputParams())
        		)
                .andExpect(status().isOk());
		</#if>
	}     
    </#if>
    <#list Relationship as relationKey,relationValue>
    <#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))> 
	
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
        <#assign i=relationValue.joinDetails?size>
        <#if i==1>
	  	<#list relationValue.joinDetails as joinDetails>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
		<#if joinDetails.isJoinColumnOptional==false>
	@Test
	public void Create[=ClassName?cap_first]_[=relationValue.fName?uncap_first]DoesNotExists_ThrowEntityNotFoundException() throws Exception{

		Create[=ClassName?cap_first]Input [=ClassName?uncap_first] = create[=ClassName?cap_first]Input();
		ObjectWriter ow = new ObjectMapper().registerModule(new JavaTimeModule()).disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS).writer().withDefaultPrettyPrinter();
	
		String json = ow.writeValueAsString([=ClassName?uncap_first]);

		org.assertj.core.api.Assertions.assertThatThrownBy(() ->
		mvc.perform(post("/[=ClassName?uncap_first]")
				.contentType(MediaType.APPLICATION_JSON).content(json))
		.andExpect(status().isNotFound()));

	}    
		</#if>
        </#if>
        </#if>
        </#list>
        <#else>
	@Test
	public void Create[=ClassName?cap_first]_[=relationValue.fName?uncap_first]DoesNotExists_ThrowEntityNotFoundException() throws Exception {

		Create[=ClassName?cap_first]Input [=ClassName?uncap_first] = create[=ClassName?cap_first]Input();
		ObjectWriter ow = new ObjectMapper().registerModule(new JavaTimeModule()).disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS).writer().withDefaultPrettyPrinter();
	
		String json = ow.writeValueAsString([=ClassName?uncap_first]);

		org.assertj.core.api.Assertions.assertThatThrownBy(() ->
		mvc.perform(post("/[=ClassName?uncap_first]")
				.contentType(MediaType.APPLICATION_JSON).content(json))
		.andExpect(status().isNotFound()));
	}    
		</#if>
		</#if>
        </#if>
        </#if>
	</#list>

	@Test
	public void Delete[=ClassName]_IdIsNotValid_ThrowEntityNotFoundException() {

        <#if CompositeKeyClasses?seq_contains(ClassName)>
        doReturn(null).when([=ClassName?uncap_first]AppService).findById(new [=IdClass](<#list PrimaryKeys as key,value><#if value?lower_case == "long">999L<#elseif value?lower_case == "boolean">false<#elseif value?lower_case == "integer">999<#elseif value?lower_case == "biginteger" || value?lower_case == "bigdecimal">new [=value]("999")<#elseif value?lower_case == "short">(short)999<#elseif value?lower_case == "double">999D<#elseif value?lower_case == "float">999F<#elseif value?lower_case == "boolean">true<#elseif value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime" || value?lower_case == "date" || value?lower_case == "java.sql.time">any([=value].class)<#elseif value?lower_case == "string">"999"</#if><#sep>, </#list>));
        <#else>
        doReturn(null).when([=ClassName?uncap_first]AppService).findById(<#list PrimaryKeys as key,value><#if value?lower_case == "long">999L<#elseif value?lower_case == "integer">999<#elseif value?lower_case == "boolean">false<#elseif value?lower_case == "biginteger" || value?lower_case == "bigdecimal">new [=value]("999")<#elseif value?lower_case == "short">(short)999<#elseif value?lower_case == "double">999D<#elseif value?lower_case == "float">999F<#elseif value?lower_case == "boolean">true<#elseif value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime" || value?lower_case == "date" || value?lower_case == "java.sql.time">any([=value].class)<#elseif value?lower_case == "string">"999"</#if></#list>);
        </#if>
        org.assertj.core.api.Assertions.assertThatThrownBy(() ->  mvc.perform(delete("/[=ClassName?uncap_first]/<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value == "Date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">[=key]=" + curr[=value?cap_first] + "<#elseif value == "java.sql.Time">[=key]=" + currTime + "<#elseif value?lower_case == "boolean">[=key]=false<#else>[=key]=999</#if><#sep>,</#list><#else><#list PrimaryKeys as key,value><#if value?lower_case == "date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">" + curr[=value?cap_first] + "<#elseif value?lower_case == "java.sql.time">" + currTime + "<#elseif value?lower_case == "boolean">false<#else>999</#if></#list></#if>")
				.contentType(MediaType.APPLICATION_JSON))
				.andExpect(status().isOk())).hasCause(new EntityNotFoundException("There does not exist a [=ClassName?uncap_first] with a id=<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value == "Date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">[=key]=" + curr[=value?cap_first] + "<#elseif value == "java.sql.Time">[=key]=" + currTime + "<#elseif value?lower_case == "boolean">[=key]=false<#else>[=key]=999</#if><#sep>,</#list><#else><#list PrimaryKeys as key,value><#if value?lower_case == "date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">" + curr[=value?cap_first] + "<#elseif value?lower_case == "java.sql.time">" + currTime + "<#elseif value?lower_case == "boolean">false<#else>999</#if></#list></#if>"));

	}  

	@Test
	public void Delete_IdIsValid_ReturnStatusNoContent() throws Exception {
	
	 	[=ClassName] entity =  createNewEntity();
	 	entity.setVersiono(0L);
	    <#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
		[=relationValue.eName?cap_first] [=relationValue.fName?uncap_first] = create[=relationValue.eName?cap_first]Entity();
		<#list relationValue.joinDetails as joinDetails>
		<#list Fields as key,value>
		<#if value.fieldName?uncap_first == joinDetails.joinColumn?uncap_first>
		<#if joinDetails.joinColumnType == "String">
	  	entity.set[=joinDetails.joinColumn?cap_first]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]());
		<#elseif joinDetails.joinColumnType == "Boolean">
	  	entity.set[=joinDetails.joinColumn?cap_first](false);
		<#elseif joinDetails.joinColumnType == "Integer">
		entity.set[=joinDetails.joinColumn?cap_first](Integer.parseInt([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "Double" || joinDetails.joinColumnType == "Short" || joinDetails.joinColumnType == "Long" || joinDetails.joinColumnType == "Float">
		entity.set[=joinDetails.joinColumn?cap_first]([=joinDetails.joinColumnType?cap_first].parse[=joinDetails.joinColumnType?cap_first]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
		entity.set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "Date" || joinDetails.joinColumnType == "LocalDate" || joinDetails.joinColumnType == "LocalDateTime" || joinDetails.joinColumnType == "LocalTime" || joinDetails.joinColumnType == "OffsetDateTime" || joinDetails.joinColumnType == "OffsetTime">
		entity.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringTo[=joinDetails.joinColumnType?cap_first]([=joinDetails.joinColumnType?uncap_first]ToString([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]())));
		<#elseif joinDetails.joinColumnType == "java.sql.Time">
		entity.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime(timeToString([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]())));
		</#if>
		</#if>
		</#list>
		</#list>
		<#if relationValue.relation == "ManyToOne">
		entity.set[=relationValue.fName?cap_first]([=relationValue.fName?uncap_first]);
		</#if>
		</#if>
		</#if>  
		</#list>
		entity = [=ClassName?uncap_first]_repository.save(entity);
		
		<#if AuthenticationType != "none" && ClassName == AuthenticationTable>
		[=ClassName]preference [=ClassName?uncap_first]preference = new [=ClassName]preference();
		<#list PrimaryKeys as key,value>
		[=ClassName?uncap_first]preference.set[=key?cap_first](entity.get[=key?cap_first]());
		</#list>
		[=ClassName?uncap_first]preference.set[=ClassName?cap_first](entity);
		[=ClassName?uncap_first]preference.setTheme("Abc");
		[=ClassName?uncap_first]preference.setLanguage("abc");
	 	[=ClassName?uncap_first]preference=[=ClassName?uncap_first]preferenceManager.create([=ClassName?uncap_first]preference);
	 	</#if>

		Find[=ClassName]ByIdOutput output= new Find[=ClassName]ByIdOutput();
		<#list Fields as key,value>
		<#if value.isNullable==false>
		<#if !(AuthenticationFields?? && (AuthenticationType == "database" && AuthenticationFields.Password.fieldName == key))>
		<#if  !(ClassName == AuthenticationTable && value.fieldName == "password")>
		output.set[=key?cap_first](entity.get[=key?cap_first]());
		</#if>
		</#if>
		</#if> 
		</#list>
		
		<#if (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
        <#if ProcessManagement>
 	    ActIdUserEntity actIdUser = actIdUserMapper.createUsersEntityToActIdUserEntity(createNewEntity());
 		idmIdentityService.createUser(createNewEntity(), actIdUser);
 		</#if>
	 	</#if>
	    <#if CompositeKeyClasses?seq_contains(ClassName)>
	//    Mockito.when([=ClassName?uncap_first]AppService.findById(new [=ClassName]Id(<#list PrimaryKeys as key,value>entity.get[=key?cap_first]()<#sep>, </#list>))).thenReturn(output);
        Mockito.doReturn(output).when([=ClassName?uncap_first]AppService).findById(new [=IdClass](<#list PrimaryKeys as key,value>entity.get[=key?cap_first]()<#sep>, </#list>));
        <#else>
        <#if AuthenticationType != "none" && ClassName == AuthenticationTable>
         Mockito.doReturn(output).when([=ClassName?uncap_first]AppService).findById(<#list PrimaryKeys as key,value>any([=value].class)</#list>);
       
      //   Mockito.when([=ClassName?uncap_first]AppService.findById(<#list PrimaryKeys as key,value>any([=value].class)</#list>)).thenReturn(output);
        <#else>
         Mockito.doReturn(output).when([=ClassName?uncap_first]AppService).findById(<#list PrimaryKeys as key,value>entity.get[=key?cap_first]()</#list>);
       
    //    Mockito.when([=ClassName?uncap_first]AppService.findById(<#list PrimaryKeys as key,value>entity.get[=key?cap_first]()</#list>)).thenReturn(output);
        </#if>
        </#if>
        
        <#if ClassName == "Rolepermission" && (AuthenticationType == "database" || UserOnly)>
		doNothing().when([=ClassName?uncap_first]AppService).deleteUserTokens(anyLong());
		</#if>
		<#if (ClassName == AuthenticationTable +"permission" || ClassName == AuthenticationTable +"role") && AuthenticationType != "oidc">
		doNothing().when(jwtAppService).deleteAllUserTokens(<#if AuthenticationType!= "none"><#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName">any([=authValue.fieldType].class)</#if></#list><#else>anyString()</#if></#if>);  
		</#if>
		mvc.perform(delete("/[=ClassName?uncap_first]/<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">[=key]="+ [=value?uncap_first]ToString(entity.get[=key?cap_first]())<#elseif value == "java.sql.Time">[=key]="+ timeToString(entity.get[=key?cap_first]()) <#else>[=key]="+ entity.get[=key?cap_first]()</#if><#sep>+ ",</#list><#else><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">"+ [=value?uncap_first]ToString(entity.get[=key?cap_first]())<#elseif value == "java.sql.Time">"+ timeToString(entity.get[=key?cap_first]()) <#else>" + entity.get[=key?cap_first]()</#if></#list></#if>+"/")
				.contentType(MediaType.APPLICATION_JSON))
		.andExpect(status().isNoContent());
	}  


	@Test
	public void Update[=ClassName]_[=ClassName]DoesNotExist_ReturnStatusNotFound() throws Exception {
   
		<#if CompositeKeyClasses?seq_contains(ClassName)>
        doReturn(null).when([=ClassName?uncap_first]AppService).findById(new [=IdClass](<#list PrimaryKeys as key,value><#if value?lower_case == "long">999L<#elseif value?lower_case == "integer">999<#elseif value?lower_case == "biginteger" || value?lower_case == "bigdecimal">new [=value]("999")<#elseif value?lower_case == "short">(short)999<#elseif value?lower_case == "double">999D<#elseif value?lower_case == "float">999F<#elseif value?lower_case == "date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">SearchUtils.stringTo[=value?cap_first](curr[=value?cap_first])<#elseif value?lower_case == "java.sql.time">SearchUtils.stringToTime(currTime)<#elseif value?lower_case == "boolean">false<#elseif value?lower_case == "string">"999"</#if><#sep>, </#list>));
        <#else>
        doReturn(null).when([=ClassName?uncap_first]AppService).findById(<#list PrimaryKeys as key,value><#if value?lower_case == "long">999L<#elseif value?lower_case == "integer">999<#elseif value?lower_case == "biginteger" || value?lower_case == "bigdecimal">new [=value]("999")<#elseif value?lower_case == "short">(short)999<#elseif value?lower_case == "double">999D<#elseif value?lower_case == "float">999F<#elseif value?lower_case == "date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">SearchUtils.stringTo[=value?cap_first](curr[=value?cap_first])<#elseif value?lower_case == "java.sql.time">SearchUtils.stringToTime(currTime)<#elseif value?lower_case == "boolean">false<#elseif value?lower_case == "string">"999"</#if></#list>);
        </#if>
        
        <#if !FileFieldsMap?? || FileFieldsMap?size == 0>
        Update[=ClassName]Input [=ClassName?uncap_first] = new Update[=ClassName]Input();
		<#list Fields as key,value>
		<#if CreateUpdateFields?seq_contains(key) || value.isAutogenerated>
		<#if !(AuthenticationFields?? && (AuthenticationType == "database" && AuthenticationFields.Password.fieldName == key))>
        <#if AuthenticationFields?? && AuthenticationType == "database" && value.fieldName == AuthenticationFields.EmailAddress.fieldName>
        [=ClassName?uncap_first].set[=value.fieldName?cap_first]("bmc@g.c");
		<#else>
		<#assign enumKey = ClassName + "-" + value.fieldType?cap_first>
		<#if EnumDetails[enumKey]?? >
		</#if>
		<#if value.fieldType?lower_case == "long">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](999L);
		<#elseif value.fieldType?lower_case == "integer">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](999);
		<#elseif value.fieldType?lower_case == "short">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first]((short)999);
		<#elseif value.fieldType?lower_case == "double">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](999D);
		<#elseif value.fieldType?lower_case == "float">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](999F);
		<#elseif value.fieldType?lower_case == "boolean">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](false);
		<#elseif value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](new [=value.fieldType?cap_first]("999"));
		<#elseif value.fieldType?lower_case == "localdate">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToLocalDate("1996-09-28"));
		<#elseif value.fieldType?lower_case == "localdatetime">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToLocalDateTime("1996-09-28 07:15:22"));
		<#elseif value.fieldType?lower_case == "localtime">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToLocalTime("01:15:23"));
		<#elseif value.fieldType?lower_case == "offsetdatetime">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToOffsetDateTime("1996-09-28 07:15:22+07:00"));
		<#elseif value.fieldType?lower_case == "offsettime">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToOffsetTime("01:15:23+07:00"));
		<#elseif value.fieldType?lower_case == "date">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToDate("1996-09-28 07:15:22"));
		<#elseif value.fieldType?lower_case == "java.sql.time">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](SearchUtils.stringToTime("01:15:23"));
		<#elseif value.fieldType?lower_case == "string">
  		<#if ClassName == AuthenticationTable && value.fieldName == "emailAddress">
  		[=ClassName?uncap_first].set[=value.fieldName?cap_first]("bmc@g.c");
		<#elseif !(ClassName == AuthenticationTable && value.fieldName == "password")>
  		<#if value.colDefinition?? && value.colDefinition == "inet">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](TestConstants.INET);
		<#elseif value.colDefinition?? && value.colDefinition == "json">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](TestConstants.JSON);
		<#elseif value.colDefinition?? && value.colDefinition == "jsonb">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](TestConstants.JSONB);
		<#elseif value.colDefinition?? && value.colDefinition == "xml">
		[=ClassName?uncap_first].set[=value.fieldName?cap_first](TestConstants.XML);
		<#else>
  		[=ClassName?uncap_first].set[=value.fieldName?cap_first]("999");
  		</#if>
  		</#if>
		<#elseif EnumDetails[enumKey]?? && EnumDetails[enumKey].enumName?lower_case == value.fieldType?lower_case>
		<#list EnumDetails[enumKey].enumValues as ek, ev>
  		[=ClassName?uncap_first].set[=value.fieldName?cap_first]([=value.fieldType?cap_first].[=ek]);
		<#break>
		</#list>
		</#if> 
		</#if> 
		</#if>
		</#if>
		</#list>

		ObjectWriter ow = new ObjectMapper().registerModule(new JavaTimeModule()).disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS).writer().withDefaultPrettyPrinter();
		String json = ow.writeValueAsString([=ClassName?uncap_first]);

		 org.assertj.core.api.Assertions.assertThatThrownBy(() -> mvc.perform(
		 	put("/[=ClassName?uncap_first]/<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value?lower_case == "date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime"> [=key]=" + curr[=value?cap_first] + "<#elseif value?lower_case == "java.sql.time"> [=key]=" + currTime + "<#elseif value?lower_case == "boolean">[=key]=false<#else>[=key]=999</#if><#sep>,</#list><#else><#list PrimaryKeys as key,value><#if value?lower_case == "date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">" + curr[=value?cap_first] + "<#elseif value?lower_case == "java.sql.time">" + currTime + "<#elseif value?lower_case == "boolean">false<#else>999</#if></#list></#if>")
		 	.contentType(MediaType.APPLICATION_JSON)
		 	.content(json))
			.andExpect(status().isOk())).hasCause(new EntityNotFoundException("Unable to update. [=ClassName?cap_first] with id=<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value?lower_case == "date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime"> [=key]=" + curr[=value?cap_first] + "<#elseif value?lower_case == "java.sql.time"> [=key]=" + currTime + "<#elseif value?lower_case == "boolean">[=key]=false<#else>[=key]=999</#if><#sep>,</#list><#else><#list PrimaryKeys as key,value><#if value?lower_case == "date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">" + curr[=value?cap_first] + "<#elseif value?lower_case == "java.sql.time">" + currTime + "<#elseif value?lower_case == "boolean">false<#else>999</#if></#list></#if> not found."));
		<#else>
		MockMultipartHttpServletRequestBuilder builder =
                MockMvcRequestBuilders
                .multipart("/[=ClassName?uncap_first]/<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value?lower_case == "date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime"> [=key]=" + curr[=value?cap_first] + "<#elseif value?lower_case == "java.sql.time"> [=key]=" + currTime + "<#elseif value?lower_case == "boolean">[=key]=false<#else>[=key]=999</#if><#sep>,</#list><#else><#list PrimaryKeys as key,value><#if value?lower_case == "date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">" + curr[=value?cap_first] + "<#elseif value?lower_case == "java.sql.time">" + currTime + "<#elseif value?lower_case == "boolean">false<#else>999</#if></#list></#if>");
        builder.with(request -> {
        	request.setMethod("PUT");
        	return request;
        });
       org.assertj.core.api.Assertions.assertThatThrownBy(() -> mvc.perform(builder
                <#list FileFieldsMap as fileFieldKey,fileFieldValue>
                .file("[=fileFieldKey]", "ABC".getBytes("UTF-8")).contentType(MediaType.APPLICATION_JSON)
                </#list>
                .params(createUpdateParams())
        		)
                .andExpect(status().isOk())).hasCause(new EntityNotFoundException("Unable to update. [=ClassName?cap_first] with id=<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value?lower_case == "date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime"> [=key]=" + curr[=value?cap_first] + "<#elseif value?lower_case == "java.sql.time"> [=key]=" + currTime + "<#elseif value?lower_case == "boolean">[=key]=false<#else>[=key]=999</#if><#sep>,</#list><#else><#list PrimaryKeys as key,value><#if value?lower_case == "date" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">" + curr[=value?cap_first] + "<#elseif value?lower_case == "java.sql.time">" + currTime + "<#elseif value?lower_case == "boolean">false<#else>999</#if></#list></#if> not found."));
		</#if>
	}    

	@Test
	public void Update[=ClassName]_[=ClassName]Exists_ReturnStatusOk() throws Exception {
		[=ClassName] entity =  createUpdateEntity();
		entity.setVersiono(0L);
		
		<#list Relationship as relationKey,relationValue>
		<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))> 
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
		[=relationValue.eName?cap_first] [=relationValue.fName?uncap_first] = create[=relationValue.eName?cap_first]Entity();
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#list relationValue.joinDetails as joinDetails>
		<#list Fields as key,value>
		<#if value.isPrimaryKey==true && value.fieldName?uncap_first == joinDetails.joinColumn?uncap_first>
		<#if joinDetails.joinColumnType == "String">
	  	entity.set[=joinDetails.joinColumn?cap_first]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]());
		<#elseif joinDetails.joinColumnType == "Boolean">
	  	entity.set[=joinDetails.joinColumn?cap_first](false);
		<#elseif joinDetails.joinColumnType == "Integer">
		entity.set[=joinDetails.joinColumn?cap_first](Integer.parseInt([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "Double" || joinDetails.joinColumnType == "Short" || joinDetails.joinColumnType == "Long" || joinDetails.joinColumnType == "Float">
		entity.set[=joinDetails.joinColumn?cap_first]([=joinDetails.joinColumnType?cap_first].parse[=joinDetails.joinColumnType?cap_first]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
		entity.set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "Date" || joinDetails.joinColumnType == "LocalDate" || joinDetails.joinColumnType == "LocalDateTime" || joinDetails.joinColumnType == "LocalTime" || joinDetails.joinColumnType == "OffsetDateTime" || joinDetails.joinColumnType == "OffsetTime">
		entity.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringTo[=joinDetails.joinColumnType]([=joinDetails.joinColumnType?uncap_first]ToString([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]())));
		<#elseif joinDetails.joinColumnType == "java.sql.Time">
		entity.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime(timeToString([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]())));
		</#if>
		</#if>
		</#list>
		</#list>
		</#if>
		<#if relationValue.relation == "ManyToOne">
		entity.set[=relationValue.fName?cap_first]([=relationValue.fName?uncap_first]);
		</#if>
		</#if> 
		</#if> 
		</#if>
		</#list>
		entity = [=ClassName?uncap_first]_repository.save(entity);
		<#if AuthenticationType == "database" && ClassName == AuthenticationTable>
		Find[=ClassName]WithAllFieldsByIdOutput output= new Find[=ClassName]WithAllFieldsByIdOutput();
		<#else>
		Find[=ClassName]ByIdOutput output= new Find[=ClassName]ByIdOutput();
        </#if>
		<#list Fields as key,value>
		<#if value.fieldType?lower_case != "byte[]">
		output.set[=key?cap_first](entity.get[=value.fieldName?cap_first]());
		</#if>
		</#list>
		output.setVersiono(entity.getVersiono());
		
		<#if (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
        <#if ProcessManagement>
 	    ActIdUserEntity actIdUser = actIdUserMapper.createUsersEntityToActIdUserEntity(createNewEntity());
 		idmIdentityService.createUser(createNewEntity(), actIdUser);
 		</#if>
	 	</#if>
		<#if CompositeKeyClasses?seq_contains(ClassName)>
		<#if AuthenticationType == "database" && ClassName == AuthenticationTable>
		Mockito.when([=ClassName?uncap_first]AppService.findWithAllFieldsById(new [=IdClass](<#list PrimaryKeys as key,value>entity.get[=key?cap_first]()<#sep>, </#list>))).thenReturn(output);
		<#else>
	    Mockito.when([=ClassName?uncap_first]AppService.findById(new [=IdClass](<#list PrimaryKeys as key,value>entity.get[=key?cap_first]()<#sep>, </#list>))).thenReturn(output);
        
        </#if>
        <#else>
        <#if AuthenticationType == "database" && ClassName == AuthenticationTable>
		Mockito.when([=ClassName?uncap_first]AppService.findWithAllFieldsById(<#list PrimaryKeys as key,value>entity.get[=key?cap_first]()</#list>)).thenReturn(output);
		<#else>
        Mockito.when([=ClassName?uncap_first]AppService.findById(<#list PrimaryKeys as key,value>entity.get[=key?cap_first]()</#list>)).thenReturn(output);
        
        </#if>
        </#if>
        
        <#if ClassName == "Rolepermission" && (AuthenticationType == "database" || UserOnly)>
		doNothing().when([=ClassName?uncap_first]AppService).deleteUserTokens(anyLong());
		</#if>
		<#if (ClassName == AuthenticationTable +"permission" || ClassName == AuthenticationTable +"role") && AuthenticationType != "oidc">
		doNothing().when(jwtAppService).deleteAllUserTokens(<#if AuthenticationType!= "none"><#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName">any([=authValue.fieldType].class)</#if></#list><#else>anyString()</#if></#if>);  
		</#if>
		
        <#if !FileFieldsMap?? || FileFieldsMap?size == 0>
		Update[=ClassName]Input [=ClassName?uncap_first]Input = new Update[=ClassName]Input();
		<#list Fields as key,value>
		<#if CreateUpdateFields?seq_contains(key) || value.isAutogenerated>
		<#if value.isNullable==false>
		[=ClassName?uncap_first]Input.set[=value.fieldName?cap_first](entity.get[=key?cap_first]());
		</#if>
		</#if>
		</#list>
		
		<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
 		<#list relationValue.joinDetails as joinDetails>
 		<#if joinDetails.joinEntityName == relationValue.eName>
 		<#if joinDetails.joinColumn?? && joinDetails.joinColumnType??>
 		<#if !Fields[joinDetails.joinColumn?uncap_first]?? >
  		<#if joinDetails.joinColumnType == "String">
	  	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]());
		<#elseif joinDetails.joinColumnType == "Boolean">
	  	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](false);
		<#elseif joinDetails.joinColumnType == "Integer">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](Integer.parseInt([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "Double" || joinDetails.joinColumnType == "Short" || joinDetails.joinColumnType == "Long" || joinDetails.joinColumnType == "Float">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first]([=joinDetails.joinColumnType?cap_first].parse[=joinDetails.joinColumnType?cap_first]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]().toString()));
		<#elseif joinDetails.joinColumnType == "Date" || joinDetails.joinColumnType == "LocalDate" || joinDetails.joinColumnType == "LocalDateTime" || joinDetails.joinColumnType == "LocalTime" || joinDetails.joinColumnType == "OffsetDateTime" || joinDetails.joinColumnType == "OffsetTime">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToDate(dateToString([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]())));
		<#elseif joinDetails.joinColumnType == "java.sql.Time">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime(timeToString([=relationValue.fName?uncap_first].get[=joinDetails.referenceColumn?cap_first]())));
		</#if>
 		</#if>
 		</#if>
 		</#if>
 		</#list>
		</#if>
		</#list>

		ObjectWriter ow = new ObjectMapper().registerModule(new JavaTimeModule()).disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS).writer().withDefaultPrettyPrinter();
		String json = ow.writeValueAsString([=ClassName?uncap_first]Input);
	
		mvc.perform(put("/[=ClassName?uncap_first]/<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">[=key]="+ [=value?uncap_first]ToString(entity.get[=key?cap_first]())<#elseif value == "java.sql.Time">[=key]="+ timeToString(entity.get[=key?cap_first]()) <#else>[=key]=" + entity.get[=key?cap_first]()</#if><#sep>+ ",</#list><#else><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">"+ [=value?uncap_first]ToString(entity.get[=key?cap_first]())<#elseif value == "java.sql.Time">"+ timeToString(entity.get[=key?cap_first]()) <#else>" + entity.get[=key?cap_first]()</#if></#list></#if>+"/").contentType(MediaType.APPLICATION_JSON).content(json))
		.andExpect(status().isOk());
		<#else>
		MockMultipartHttpServletRequestBuilder builder =
                MockMvcRequestBuilders.multipart("/[=ClassName?uncap_first]/<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">[=key]="+ [=value?uncap_first]ToString(entity.get[=key?cap_first]())<#elseif value == "java.sql.Time">[=key]="+ timeToString(entity.get[=key?cap_first]()) <#else>[=key]=" + entity.get[=key?cap_first]()</#if><#sep>+ ",</#list><#else><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">"+ [=value?uncap_first]ToString(entity.get[=key?cap_first]())<#elseif value == "java.sql.Time">"+ timeToString(entity.get[=key?cap_first]()) <#else>" + entity.get[=key?cap_first]()</#if></#list></#if>+"/");
        builder.with(request -> {
        	request.setMethod("PUT");
        	return request;
        });
        mvc.perform(builder
                <#list FileFieldsMap as fileFieldKey,fileFieldValue>
                .file("[=fileFieldKey]", "ABC".getBytes("UTF-8")).contentType(MediaType.APPLICATION_JSON)
                </#list>
                .params(createUpdateParams())
        		)
                .andExpect(status().isOk());
		</#if>

		[=ClassName] de = createUpdateEntity();
		<#list PrimaryKeys as key,value>
		de.set[=key?cap_first](entity.get[=key?cap_first]());
		</#list>
		[=ClassName?uncap_first]_repository.delete(de);
		
		<#if ProcessManagement>
 		 <#if AuthenticationFields??>
 		 <#list AuthenticationFields as authKey,authValue>
          <#if authKey== "UserName">
 		 idmIdentityService.deleteUser(de.get[=authValue.fieldName?cap_first]());
 		 <#break>
 	    </#if> 
 	    </#list>
 	    </#if>
	    </#if>

	}    
</#if>
	@Test
	public void FindAll_SearchIsNotNullAndPropertyIsValid_ReturnStatusOk() throws Exception {

		mvc.perform(get("/[=ClassName?uncap_first]?search=<#list PrimaryKeys as key,value><#if value?lower_case == "date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">[=key][equals]=" + curr[=value?cap_first] + "<#elseif value?lower_case == "java.sql.time">[=key][equals]=" + currTime + "<#elseif value?lower_case == "boolean">[=key][equals]=false<#else>[=key][equals]=1</#if><#break></#list>&limit=10&offset=1")
				.contentType(MediaType.APPLICATION_JSON))
		.andExpect(status().isOk());
	}
		
	<#assign vList = []/>
	<#list Relationship as relationKey,relationValue>
	<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))> 
	
    <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
    <#if CompositeKeyClasses?seq_contains(ClassName)>
	@Test
	public void Get[=relationValue.fName?cap_first]_IdIsNotEmptyAndIdIsNotValid_ThrowException() {
		
		org.assertj.core.api.Assertions.assertThatThrownBy(() ->  mvc.perform(get("/[=ClassName?uncap_first]/<#list PrimaryKeys as key,value><#if value == "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime"> [=key]" + curr[=value] + "<#elseif value?lower_case == "java.sql.time"> [=key]" + currTime + "<#elseif value?lower_case == "boolean">[=key][equals]false<#else>[=key]999</#if><#break></#list>/[=relationValue.eName?uncap_first]")
				.contentType(MediaType.APPLICATION_JSON))
	    		  .andExpect(status().isOk())).hasCause(new EntityNotFoundException("Invalid id=<#list PrimaryKeys as key,value><#if value == "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime"> [=key]" + curr[=value] + "<#elseif value?lower_case == "java.sql.time"> [=key]" + currTime + "<#elseif value?lower_case == "boolean">[=key][equals]false<#else>[=key]999</#if><#break></#list>"));
	
	}    
	</#if>
	@Test
	public void Get[=relationValue.fName?cap_first]_IdIsNotEmptyAndIdDoesNotExist_ReturnNotFound() {
  
	   org.assertj.core.api.Assertions.assertThatThrownBy(() ->  mvc.perform(get("/[=ClassName?uncap_first]/<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value?lower_case == "date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime"> [=key]=" + curr[=value] + "<#elseif value?lower_case == "java.sql.time"> [=key]=" + currTime + "<#elseif value?lower_case == "boolean">[=key][equals]=false<#else>[=key]=999</#if><#sep>,</#list><#else><#list PrimaryKeys as key,value><#if value == "Date" || value == "LocalDate" || value == "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">" + curr[=value] + "<#elseif value?lower_case == "java.sql.time">" + currTime + "<#elseif value?lower_case == "boolean">false<#else>999</#if></#list></#if>/[=relationValue.fName?uncap_first]")
				.contentType(MediaType.APPLICATION_JSON))
		.andExpect(status().isOk())).hasCause(new EntityNotFoundException("Not found"));
	
	}    
	
	@Test
	public void Get[=relationValue.fName?cap_first]_searchIsNotEmptyAndPropertyIsValid_ReturnList() throws Exception {
	
	   mvc.perform(get("/[=ClassName?uncap_first]/<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">[=key]="+ [=value?uncap_first]ToString([=ClassName?uncap_first].get[=key?cap_first]())<#elseif value == "java.sql.Time">[=key]="+ timeToString([=ClassName?uncap_first].get[=key?cap_first]()) <#else>[=key]=" + [=ClassName?uncap_first].get[=key?cap_first]()</#if><#sep>+ ",</#list><#else><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">"+ [=value?uncap_first]ToString([=ClassName?uncap_first].get[=key?cap_first]())<#elseif value == "java.sql.Time">"+ timeToString([=ClassName?uncap_first].get[=key?cap_first]()) <#else>" + [=ClassName?uncap_first].get[=key?cap_first]()</#if></#list></#if>+ "/[=relationValue.eName?uncap_first]")
				.contentType(MediaType.APPLICATION_JSON))
	    		  .andExpect(status().isOk());
	}  
	
    <#elseif relationValue.relation == "OneToMany">
    <#if !vList?seq_contains(relationValue.fName) && !BackendExcludedEntityList?seq_contains(relationValue.eName)>
	
	@Test
	public void Get[=relationValue.fName?cap_first]_searchIsNotEmptyAndPropertyIsValid_ReturnList() throws Exception {

		Map<String,String> joinCol = new HashMap<String,String>();
		<#list relationValue.joinDetails as joinDetails>
		<#if joinDetails?? && joinDetails.joinColumn??>
		joinCol.put("[=joinDetails.referenceColumn?uncap_first]", "1");
		<#break>
		</#if>
		</#list>
		
        Mockito.when([=ClassName?uncap_first]AppService.parse[=relationValue.fName?cap_first]JoinColumn("<#list relationValue.joinDetails as joinDetails><#if joinDetails?? && joinDetails.joinColumn??>[=joinDetails.joinColumn?uncap_first]<#break></#if></#list>")).thenReturn(joinCol);
		mvc.perform(get("/[=ClassName?uncap_first]/<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">[=key]="+ [=value?uncap_first]ToString([=ClassName?uncap_first].get[=key?cap_first]())+ "<#elseif value == "java.sql.Time">[=key]="+ timeToString([=ClassName?uncap_first].get[=key?cap_first]())+ "<#elseif value?lower_case == "boolean">[=key]=false<#else>[=key]=1</#if><#sep>,</#list><#else><#list PrimaryKeys as key,value><#if value== "Date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">"+ [=value?uncap_first]ToString([=ClassName?uncap_first].get[=key?cap_first]())+ "<#elseif value == "java.sql.Time">"+ timeToString([=ClassName?uncap_first].get[=key?cap_first]()) + "<#elseif value?lower_case == "boolean">false<#else>1</#if></#list></#if>/[=relationValue.fName?uncap_first]?search=<#list relationValue.joinDetails as joinDetails><#if joinDetails?? && joinDetails.joinColumn??>[=joinDetails.joinColumn?uncap_first]<#break></#if></#list>[equals]=1&limit=10&offset=1")
				.contentType(MediaType.APPLICATION_JSON))
	    		  .andExpect(status().isOk());
	}  
	
	@Test
	public void Get[=relationValue.fName?cap_first]_searchIsNotEmpty() {
	
		Mockito.when([=ClassName?uncap_first]AppService.parse[=relationValue.fName?cap_first]JoinColumn(anyString())).thenReturn(null);
	 		  		    		  
	    org.assertj.core.api.Assertions.assertThatThrownBy(() -> mvc.perform(get("/[=ClassName?uncap_first]/<#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value><#if value?lower_case == "date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime"> [=key]=" + curr[=value] + "<#elseif value?lower_case == "java.sql.time"> [=key]=" + currTime + "<#else>[=key]=1</#if><#sep>,</#list><#else><#list PrimaryKeys as key,value><#if value?lower_case == "date" || value== "LocalDate" || value== "LocalDateTime" || value== "LocalTime" || value== "OffsetDateTime" || value== "OffsetTime">" + curr[=value] + "<#elseif value?lower_case == "java.sql.time">" + currTime + "<#elseif value?lower_case == "boolean">false<#else>1</#if></#list></#if>/[=relationValue.fName?uncap_first]?search=<#list relationValue.joinDetails as joinDetails><#if joinDetails?? && joinDetails.joinColumn??>[=joinDetails.joinColumn?uncap_first]<#break></#if></#list>[equals]=1&limit=10&offset=1")
				.contentType(MediaType.APPLICATION_JSON))
		.andExpect(status().isOk())).hasCause(new EntityNotFoundException("Invalid join column"));
	}    
	<#assign vList = vList + [relationValue.fName]/>
	</#if>
    </#if>
    </#if>
    </#list>
    
       <#assign dCount1 =0>
        <#assign ldCount1 =0>
         <#assign ldtCount1 =0>
     <#assign ltCount1 =0>
     <#assign otCount1 =0>
     <#assign odtCount1 =0>
            <#assign tCount1 =0>
        <#list PrimaryKeys as key,value>
		<#if value == "Date">
		<#if dCount1 == 0>
	private String dateToString(Date d) {
		SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");  
        return formatter.format(d);
	}

		<#assign dCount1 = dCount1+1>
		</#if>
		<#elseif value == "LocalDate">
		<#if ldCount1 == 0>
	private String localDateToString(LocalDate d) {
		LocalDate dt = LocalDateTime.parse(d);
		DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd");
		return fmt.format(dt);
	}
		<#assign ldCount1 = ldCount1+1>
		</#if>
		<#elseif value == "LocalTime">
		<#if ltCount1 == 0>
	private String localTimeToString(LocalTime d) {
		LocalTime dt = LocalTime.parse(d);
		DateTimeFormatter fmt = DateTimeFormatter.ofPattern("HH:mm:ss");
		return fmt.format(dt);
	}
		<#assign ltCount1 = ltCount1+1>
		</#if>
		<#elseif value == "LocalDateTime">
		<#if ltCount1 == 0>
	private String localDateTimeToString(LocalDateTime d) {
		LocalDateTime dt = LocalDateTime.parse(d);
		DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");
		return fmt.format(dt);
	}
		<#assign ltCount1 = ltCount1+1>
		</#if>
		<#elseif value == "OffsetTime">
		<#if otCount1 == 0>
	private String offsetTimeToString(OffsetTime d) {
		OffsetTime time = OffsetTime.parse(d);
		DateTimeFormatter fmt = DateTimeFormatter.ISO_OFFSET_TIME;
		return fmt.format(time);
	}

		<#assign otCount1 = otCount1+1>
		</#if>
		<#elseif value == "OffsetDateTime">
		<#if odtCount1 == 0>
	private String offsetDateTimeToString(OffsetDateTime d) {
		OffsetDateTime dt = OffsetDateTime.parse(d);
		DateTimeFormatter fmt = DateTimeFormatter.ISO_OFFSET_DATE_TIME;
		return fmt.format(dt);
	}

		<#assign odtCount1 = odtCount1+1>
		</#if>
		<#elseif value == "java.sql.Time">
		<#if tCount1 == 0>
	private String timeToString(java.sql.Time d) {
		SimpleDateFormat formatter = new SimpleDateFormat("HH:mm:ss");  
        return formatter.format(d);
	}
		<#assign tCount1 = tCount1+1>
		</#if>
		</#if>
		</#list>
}
