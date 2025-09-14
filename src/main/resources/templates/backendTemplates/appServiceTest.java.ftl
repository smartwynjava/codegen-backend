package [=PackageName].application.core<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case];

import static org.mockito.Mockito.when;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.doNothing;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;
import java.util.Optional;

import org.assertj.core.api.Assertions;
import org.junit.After;
import org.junit.Before;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.Spy;
import org.mockito.Mockito;
import org.mockito.MockitoAnnotations;
import org.slf4j.Logger;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.test.context.junit4.SpringJUnit4ClassRunner;

<#if AuthenticationType != "none" && ClassName == AuthenticationTable>
<#if ReportingModule>
<#if IncludeSharing>
import [=PackageName].addons.reporting.domain.dashboarduser.IDashboarduserRepository;
import [=PackageName].addons.reporting.domain.reportuser.IReportuserRepository;
</#if>
import [=PackageName].addons.reporting.domain.dashboardversion.*;
import [=PackageName].addons.reporting.domain.dashboardversionreport.*;
import [=PackageName].addons.reporting.domain.reportversion.*;
</#if>
</#if>
<#if ProcessManagement>
import [=PackageName].domain.processmanagement.users.ActIdUserEntity;
import [=PackageName].application.processmanagement.ActIdUserMapper;
import [=PackageName].application.processmanagement.FlowableIdentityService;
</#if>
import [=PackageName].domain.core<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].*;
import [=CommonModulePackage].search.*;
import [=PackageName].application.core<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].dto.*;
import [=PackageName].domain.core<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].Q[=EntityClassName];
import [=PackageName].domain.core<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].[=EntityClassName];
<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.core<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=IdClassName?lower_case].[=IdClass];
</#if>

<#list Relationship as relationKey,relationValue>
<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification"))>
<#if ClassName != relationValue.eName>
import [=PackageName].domain.core<#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable + "permission" || relationValue.eName == AuthenticationTable + "role" || relationValue.eName == AuthenticationTable + "preference")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName];
import [=PackageName].domain.core<#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable + "permission" || relationValue.eName == AuthenticationTable + "role" || relationValue.eName == AuthenticationTable + "preference")>.authorization</#if>.[=relationValue.eName?lower_case].I[=relationValue.eName]Repository;
<#if relationValue.relation == "ManyToOne">
<#assign i= relationValue.joinDetails?size>
<#if i!=0 && i!=1>
import [=PackageName].domain.core<#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable + "permission" || relationValue.eName == AuthenticationTable + "role" || relationValue.eName == AuthenticationTable + "preference")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName]Id;
</#if>
</#if>
</#if>
</#if>
<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification"))>
<#if CompositeKeyClasses?seq_contains(relationValue.eName) && relationValue.relation != "OneToOne">
import [=PackageName].domain.core<#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable + "permission" || relationValue.eName == AuthenticationTable + "role" || relationValue.eName == AuthenticationTable + "preference")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName]Id;
</#if>
</#if>
</#if>
</#list>
<#if ClassName == "Rolepermission" && (AuthenticationType == "database" || UserOnly)>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleRepository;
<#if AuthenticationType != "oidc">
import [=PackageName].security.JWTAppService;
</#if>
</#if>
<#if (AuthenticationType == "database" || UserOnly)  && ClassName == AuthenticationTable>
import [=PackageName].domain.core.authorization.role.IRoleRepository;
import [=PackageName].domain.core.authorization.role.Role;
</#if>
import [=CommonModulePackage].logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;
import com.querydsl.core.types.Predicate;
<#list Fields as key,value>
<#if value.isPrimaryKey!false && value.fieldType?lower_case == "date">
import java.util.Date;
<#break>
</#if>
</#list>
import java.math.BigDecimal;
import java.math.BigInteger;
import java.time.*;

@RunWith(SpringJUnit4ClassRunner.class)
public class [=ClassName]AppServiceTest {

	@InjectMocks
	@Spy
	protected [=ClassName]AppService _appService;
	<#if ClassName == "Rolepermission" && (AuthenticationType == "database" || (UserOnly && AuthenticationType == "ldap"))>
	@Mock
	protected JWTAppService jwtAppService;

	@Mock
	protected I[=AuthenticationTable]roleRepository _[=AuthenticationTable?uncap_first]roleRepository;

	</#if>
	@Mock
	protected I[=ClassName]Repository _[=ClassName?uncap_first]Repository;
	
	<#if AuthenticationType != "none" && ClassName == AuthenticationTable>
	<#if ReportingModule>
	<#if IncludeSharing>
	@Mock
 	protected IDashboarduserRepository _dashboarduserRepository;
	
	@Mock
 	protected IReportuserRepository _reportuserRepository;
	</#if>
	
	@Mock
 	protected IDashboardversionRepository _dashboardversionRepository;
	
	@Mock
 	protected IReportversionRepository _reportversionRepository;
	
	@Mock
 	protected IDashboardversionreportRepository _reportDashboardRepository;

	</#if>
	</#if>
	<#if AuthenticationType != "none"  && ClassName == AuthenticationTable>
 	<#if ProcessManagement>
 	@Mock
 	protected FlowableIdentityService idmIdentityService;
  
 	@Mock
 	protected ActIdUserMapper actIdUserMapper;

 	</#if>
	</#if>
	<#assign mList = []/>
	<#list Relationship as relationKey,relationValue>
	<#if !(ClassName == AuthenticationTable && relationValue.eName == "Tokenverification")>
	<#if !mList?seq_contains(relationValue.eName)>
    <#if ClassName != relationValue.eName && relationValue.relation !="OneToMany">
    @Mock
	protected I[=relationValue.eName]Repository _[=relationValue.eName?uncap_first]Repository;

	<#assign mList = mList + [relationValue.eName]/>
    </#if>
    </#if>
    </#if>
    </#list>
	@Mock
	protected I[=ClassName]Mapper _mapper;

	@Mock
	protected Logger loggerMock;

	@Mock
	protected LoggingHelper logHelper;
	
	<#if (AuthenticationType == "database" || UserOnly)  && ClassName == AuthenticationTable>
	@Mock
	protected IRoleRepository _roleRepository;

	</#if>
	<#if CompositeKeyClasses?seq_contains(ClassName)>
    @Mock
    protected [=IdClass] [=IdClass?uncap_first];
    
    private static final Long ID = 15L;
    <#else>
    <#list Fields as key,value>
    <#if value.isPrimaryKey!false>
    <#if value.fieldType?lower_case == "long">
    protected static [=value.fieldType] ID=15L;
    <#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short">
    protected static [=value.fieldType] ID=15;
    <#elseif value.fieldType?lower_case == "double">
    protected static [=value.fieldType] ID=15D;
    <#elseif value.fieldType?lower_case == "boolean">
    protected static [=value.fieldType] ID = true;
    <#elseif value.fieldType?lower_case == "float">
    protected static [=value.fieldType] ID = 15F;
    <#elseif value.fieldType?lower_case == "date">
    protected static [=value.fieldType] ID = SearchUtils.stringToDate("1996-09-28 07:15:22");
    <#elseif value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal">
    protected static [=value.fieldType] ID = new [=value.fieldType]("15");
    <#elseif value.fieldType?lower_case == "localdate">
    protected static [=value.fieldType] ID = SearchUtils.stringToLocalDate("1996-09-28");
    <#elseif value.fieldType?lower_case == "localdatetime">
    protected static [=value.fieldType] ID = SearchUtils.stringToLocalDateTime("1996-09-28 07:15:22");
    <#elseif value.fieldType?lower_case == "localtime">
    protected static [=value.fieldType] ID = SearchUtils.stringToLocalTime("07:15:22");
    <#elseif value.fieldType?lower_case == "offsetdatetime">
    protected static [=value.fieldType] ID = SearchUtils.stringToOffsetDateTime("1996-09-28 07:15:22+07:00");
    <#elseif value.fieldType?lower_case == "offsettime">
    protected static [=value.fieldType] ID = SearchUtils.stringToOffsetTime("07:15:22+07:00");
    <#elseif value.fieldType?lower_case == "java.sql.time">
    protected static [=value.fieldType] ID =  SearchUtils.stringToTime("07:15:22");
    <#elseif value.fieldType?lower_case == "string">
    protected static String ID="15";
    </#if>
    </#if>
    </#list>
    </#if>
	 
	@Before
	public void setUp() {

		MockitoAnnotations.initMocks(_appService);
		when(logHelper.getLogger()).thenReturn(loggerMock);
		doNothing().when(loggerMock).error(anyString());
	}
	
<#--	@After-->
<#--	public void tearDown() throws Exception {-->
<#--	}-->
	@Test
	public void find[=ClassName]ById_IdIsNotNullAndIdDoesNotExist_ReturnNull() {
		Optional<[=ClassName]> nullOptional = Optional.ofNullable(null);
		Mockito.when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn(nullOptional);
		Assertions.assertThat(_appService.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">ID <#elseif value.fieldType?lower_case == "string">ID.toString()</#if></#if></#list></#if>)).isEqualTo(null);
	}
	
	@Test
	public void find[=ClassName]ById_IdIsNotNullAndIdExists_Return[=ClassName]() {

		[=EntityClassName] [=ClassName?uncap_first] = mock([=EntityClassName].class);
		Optional<[=EntityClassName]> [=ClassName?uncap_first]Optional = Optional.of(([=EntityClassName?cap_first]) [=ClassName?uncap_first]);
		<#if AuthenticationType != "none"  && ClassName == AuthenticationTable>
		[=ClassName?cap_first]preference [=ClassName?uncap_first]preference = new [=ClassName?cap_first]preference();
		Optional<[=ClassName?cap_first]preference> [=ClassName?uncap_first]preferenceOptional = Optional.of(([=ClassName?cap_first]preference) [=ClassName?uncap_first]preference);
		Mockito.when(_[=ClassName?uncap_first]preferenceRepository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">ID <#elseif value.fieldType?lower_case == "string">ID.toString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]preferenceOptional);
		</#if>
		Mockito.when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]Optional);
		
		<#if AuthenticationType != "none"  && ClassName == AuthenticationTable>
		Assertions.assertThat(_appService.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">ID <#elseif value.fieldType?lower_case == "string">ID.toString()</#if></#if></#list></#if>)).isEqualTo(_mapper.[=EntityClassName?uncap_first]ToFind[=ClassName]ByIdOutput([=ClassName?uncap_first],[=ClassName?uncap_first]preference));
	    <#else>
	    Assertions.assertThat(_appService.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">ID <#elseif value.fieldType?lower_case == "string">ID.toString()</#if></#if></#list></#if>)).isEqualTo(_mapper.[=EntityClassName?uncap_first]ToFind[=ClassName]ByIdOutput([=ClassName?uncap_first]));
	    </#if>
	}
	
	<#if AuthenticationType != "none" && ClassName == "Role" || ClassName == "Permission">
	@Test 
	public void find[=ClassName]ByName_NameIsNotNullAnd[=ClassName]DoesNotExist_ReturnNull() {
		
		Mockito.when(_[=ClassName?uncap_first]Repository.findBy[=ClassName]Name(anyString())).thenReturn(null);	
		Assertions.assertThat(_appService.findBy[=ClassName]Name("[=ClassName]1")).isEqualTo(null);	
	}

	@Test
	public void find[=ClassName]ByName_NameIsNotNullAnd[=ClassName]Exists_ReturnA[=ClassName]() {

		[=ClassName] [=ClassName?uncap_first] = mock([=ClassName].class);

		Mockito.when(_[=ClassName?uncap_first]Repository.findBy[=ClassName]Name(anyString())).thenReturn([=ClassName?uncap_first]);
		Assertions.assertThat(_appService.findBy[=ClassName]Name("[=ClassName]1")).isEqualTo(_mapper.[=ClassName?uncap_first]ToFind[=ClassName]ByNameOutput([=ClassName?uncap_first]));
	}
	</#if>
	
	@Test 
    public void create[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]DoesNotExist_Store[=ClassName]() { 
 
        [=EntityClassName] [=ClassName?uncap_first]Entity = mock([=EntityClassName].class); 
    	Create[=ClassName]Input [=ClassName?uncap_first]Input = new Create[=ClassName]Input();
        <#if AuthenticationType != "none"  && ClassName == AuthenticationTable>
		
		[=ClassName?cap_first]preference [=ClassName?uncap_first]preference = new [=ClassName?cap_first]preference();
		Optional<[=ClassName?cap_first]preference> [=ClassName?uncap_first]preferenceOptional = Optional.of(([=ClassName?cap_first]preference) [=ClassName?uncap_first]preference);
		Mockito.when(_[=ClassName?uncap_first]preferenceRepository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">ID <#elseif value.fieldType?lower_case == "string">ID.toString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]preferenceOptional);
		</#if>
        <#list Relationship as relationKey,relationValue>
        <#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable+"preference"))>
		<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent==false)>
		
        [=relationValue.eName] [=relationValue.fName?uncap_first] = mock([=relationValue.eName].class);
		Optional<[=relationValue.eName]> [=relationValue.fName?uncap_first]Optional = Optional.of(([=relationValue.eName]) [=relationValue.fName?uncap_first]);
        <#assign i=relationValue.joinDetails?size>
        <#if i !=0 >
	  	<#list relationValue.joinDetails as joinDetails>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
        <#if relationValue.relation == "ManyToOne">
        <#if joinDetails.joinColumnType == "String">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first]("15");
        <#elseif joinDetails.joinColumnType == "Integer">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15);
		<#elseif joinDetails.joinColumnType == "Long">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15L);
		<#elseif joinDetails.joinColumnType == "Short">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first]((short) 15);
		<#elseif joinDetails.joinColumnType == "Float">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15F);
		<#elseif joinDetails.joinColumnType == "Double">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15D);
		<#elseif joinDetails.joinColumnType == "Boolean">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](true);
		<#elseif joinDetails.joinColumnType == "Date">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToDate("1996-08-28 07:25:22"));
        <#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]("15"));
    	<#elseif joinDetails.joinColumnType == "LocalDate">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDate("1996-08-28"));
    	<#elseif joinDetails.joinColumnType == "LocalDateTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDateTime("1996-08-28 07:25:22"));
    	<#elseif joinDetails.joinColumnType == "LocalTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalTime("07:25:22"));
    	<#elseif joinDetails.joinColumnType == "OffsetDateTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetDateTime("1996-08-28 07:25:22+07:00"));
    	<#elseif joinDetails.joinColumnType == "OffsetTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetTime("07:25:22+07:00"));
        <#elseif joinDetails.joinColumnType == "java.sql.Time">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime("06:15:22"));
		</#if>
		
		<#else>
		<#if joinDetails.joinColumnType == "String">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first]("15");
        <#elseif joinDetails.joinColumnType == "Integer">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15);
		<#elseif joinDetails.joinColumnType == "Long">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15L);
		<#elseif joinDetails.joinColumnType == "Short">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first]((short) 15);
		<#elseif joinDetails.joinColumnType == "Float">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15F);
		<#elseif joinDetails.joinColumnType == "Double">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15D);
		<#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]("15"));
    	<#elseif joinDetails.joinColumnType == "LocalDate">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDate("1996-09-18"));
    	<#elseif joinDetails.joinColumnType == "LocalDateTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDateTime("1996-09-18 07:26:22"));
    	<#elseif joinDetails.joinColumnType == "LocalTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalTime("07:26:22"));
    	<#elseif joinDetails.joinColumnType == "OffsetDateTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetDateTime("1996-09-18 07:26:22+07:00"));
    	<#elseif joinDetails.joinColumnType == "OffsetTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetTime("07:26:22+07:00"));
		<#elseif joinDetails.joinColumnType == "Boolean">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](true);
		<#elseif joinDetails.joinColumnType == "Date">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToDate("1996-09-18 07:15:22"));
        <#elseif joinDetails.joinColumnType == "java.sql.Time">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime("07:15:22"));
		</#if>
		</#if>
		</#if>
        </#if>
        </#list>
        <#list relationValue.joinDetails as joinDetails>
        <#if !joinDetails.isUniqueFk>
        <#if !CompositeKeyClasses?seq_contains(relationValue.eName)>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(any([=joinDetails.referenceColumnType].class))).thenReturn([=relationValue.fName?uncap_first]Optional);
        
        </#if>
        </#if>
        <#else>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(any([=relationValue.eName]Id.class))).thenReturn([=relationValue.fName?uncap_first]Optional);
       
        </#if>
        <#else>
        // Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(<#if !CompositeKeyClasses?seq_contains(relationValue.eName)><#list relationValue.joinDetails as joinDetails><#if joinDetails.joinEntityName == relationValue.eName><#if joinDetails.joinColumn??>any([=joinDetails.referenceColumnType].class)</#if></#if></#list><#else>any([=relationValue.eName]Id.class)</#if>)).thenReturn([=relationValue.fName?uncap_first]Optional);
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName](any([=joinDetails.referenceColumnType].class))).thenReturn([=relationValue.fName?uncap_first]Optional);
        </#if>
        </#list>
        </#if>
		</#if>
        </#if>
		</#list>
		
		<#if AuthenticationType != "none"  && ClassName == AuthenticationTable>
        <#if ProcessManagement>
        ActIdUserEntity actIdUser = mock (ActIdUserEntity.class);
 			
 	    Mockito.when(actIdUserMapper.createUsersEntityToActIdUserEntity(any([=ClassName].class))).thenReturn(actIdUser);
 	    doNothing().when(idmIdentityService).createUser(any([=ClassName].class),any(ActIdUserEntity.class)); 
        </#if>
	    </#if>
        Mockito.when(_mapper.create[=ClassName]InputTo[=ClassName](any(Create[=ClassName]Input.class))).thenReturn([=ClassName?uncap_first]Entity); 
        Mockito.when(_[=ClassName?uncap_first]Repository.save(any([=ClassName].class))).thenReturn([=ClassName?uncap_first]Entity);

        <#if ClassName == AuthenticationTable + "permission">
	    Create[=AuthenticationTable]permissionOutput output = new Create[=AuthenticationTable]permissionOutput();
        Mockito.when(_mapper.[=AuthenticationTable?uncap_first]permissionToCreate[=AuthenticationTable]permissionOutput(any([=AuthenticationTable]permission.class))).thenReturn(output);

	    </#if>
     	<#if AuthenticationType != "none"  && ClassName == AuthenticationTable>
		Assertions.assertThat(_appService.create([=ClassName?uncap_first]Input)).isEqualTo(_mapper.[=EntityClassName?uncap_first]ToCreate[=ClassName]Output([=ClassName?uncap_first]Entity,[=ClassName?uncap_first]preference)); 
        <#else>
	   	Assertions.assertThat(_appService.create([=ClassName?uncap_first]Input)).isEqualTo(_mapper.[=EntityClassName?uncap_first]ToCreate[=ClassName]Output([=ClassName?uncap_first]Entity));
    	</#if>

    } 
<#list Relationship as relationKey,relationValue>
<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable+"preference"))>
<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent==false)>
<#assign i=relationValue.joinDetails?size>
<#if i==1>
<#list relationValue.joinDetails as joinDetails>
<#if joinDetails.joinEntityName == relationValue.eName>
<#if joinDetails.joinColumn??>
<#if joinDetails.isJoinColumnOptional==false>
	@Test
	public void create[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]DoesNotExistAndChildIsNullAndChildIsMandatory_ReturnNull() {

		Create[=ClassName]Input [=ClassName?uncap_first] = mock(Create[=ClassName]Input.class);
		
		Mockito.when(_mapper.create[=ClassName]InputTo[=ClassName](any(Create[=ClassName]Input.class))).thenReturn(null); 
		Assertions.assertThat(_appService.create([=ClassName?uncap_first])).isEqualTo(null);
	}
	
	@Test
	public void create[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]DoesNotExistAndChildIsNotNullAndChildIsMandatoryAndFindByIdIsNull_ReturnNull() {

		Create[=ClassName]Input [=ClassName?uncap_first] = new Create[=ClassName]Input();
	    
        <#assign i=relationValue.joinDetails?size>
        <#if i !=0 >
	  	<#list relationValue.joinDetails as joinDetails>
	  	<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable+"preference"))>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
        <#if relationValue.relation == "ManyToOne">
        <#if joinDetails.joinColumnType == "String">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](String.valueOf(ID));
        <#elseif joinDetails.joinColumnType == "Integer">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15);
		<#elseif joinDetails.joinColumnType == "Long">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15L);
		<#elseif joinDetails.joinColumnType == "Short">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first]((short) 15);
		<#elseif joinDetails.joinColumnType == "Float">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15F);
		<#elseif joinDetails.joinColumnType == "Double">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15D);
		<#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]("15"));
    	<#elseif joinDetails.joinColumnType == "LocalDate">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDate("1996-09-15"));
    	<#elseif joinDetails.joinColumnType == "LocalDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDateTime("1996-09-15 09:15:22"));
    	<#elseif joinDetails.joinColumnType == "LocalTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalTime("09:15:22"));
    	<#elseif joinDetails.joinColumnType == "OffsetDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetDateTime("1996-09-15 09:15:22+07:00"));
    	<#elseif joinDetails.joinColumnType == "OffsetTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetTime("05:15:22+07:00"));
		<#elseif joinDetails.joinColumnType == "Boolean">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](true);
        <#elseif joinDetails.joinColumnType == "Date">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToDate("1996-09-15 09:15:22"));
		<#elseif joinDetails.joinColumnType == "java.sql.Time">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime("05:15:22"));
		</#if>
		<#else>
		<#if i==1>
		<#if joinDetails.joinColumnType == "String">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](String.valueOf(ID));
        <#elseif joinDetails.joinColumnType == "Integer">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15);
		<#elseif joinDetails.joinColumnType == "Long">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15L);
		<#elseif joinDetails.joinColumnType == "Short">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first]((short) 15);
		<#elseif joinDetails.joinColumnType == "Float">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15F);
		<#elseif joinDetails.joinColumnType == "Double">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15D);
		<#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]("15"));
    	<#elseif joinDetails.joinColumnType == "LocalDate">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDate("1996-09-15"));
    	<#elseif joinDetails.joinColumnType == "LocalDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDateTime("1996-09-15 09:15:22"));
    	<#elseif joinDetails.joinColumnType == "LocalTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalTime("09:15:22"));
    	<#elseif joinDetails.joinColumnType == "OffsetDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetDateTime("1996-09-15 09:15:22+07:00"));
    	<#elseif joinDetails.joinColumnType == "OffsetTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetTime("05:15:22+07:00"));
		<#elseif joinDetails.joinColumnType == "Boolean">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](true);
        <#elseif joinDetails.joinColumnType == "Date">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToDate("1996-09-15 09:15:22"));
		<#elseif joinDetails.joinColumnType == "java.sql.Time">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime("05:15:22"));
		</#if>
		<#else>
		<#if joinDetails.joinColumnType == "String">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](String.valueOf(ID));
         <#elseif joinDetails.joinColumnType == "Integer">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15);
		<#elseif joinDetails.joinColumnType == "Long">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15L);
		<#elseif joinDetails.joinColumnType == "Short">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first]((short) 15);
		<#elseif joinDetails.joinColumnType == "Float">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15F);
		<#elseif joinDetails.joinColumnType == "Double">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15D);
		<#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]("15"));
    	<#elseif joinDetails.joinColumnType == "LocalDate">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDate("1996-09-15"));
    	<#elseif joinDetails.joinColumnType == "LocalDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDateTime("1996-09-15 09:15:22"));
    	<#elseif joinDetails.joinColumnType == "LocalTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalTime("09:15:22"));
    	<#elseif joinDetails.joinColumnType == "OffsetDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetDateTime("1996-09-15 09:15:22+07:00"));
    	<#elseif joinDetails.joinColumnType == "OffsetTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetTime("05:15:22+07:00"));
		<#elseif joinDetails.joinColumnType == "Boolean">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](true);
        <#elseif joinDetails.joinColumnType == "Date"> 
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToDate("1996-09-15 09:15:22"));
		<#elseif joinDetails.joinColumnType == "java.sql.Time">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime("05:15:22"));
		</#if>
		</#if>
		</#if>
		</#if>
        </#if>
        </#if>
        </#list>
		</#if>
     
     	Optional<[=relationValue.eName?cap_first]> nullOptional = Optional.ofNullable(null);
     	<#list relationValue.joinDetails as joinDetails>
        <#if !joinDetails.isUniqueFk>
        <#if !CompositeKeyClasses?seq_contains(relationValue.eName)>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(any([=joinDetails.referenceColumnType].class))).thenReturn(nullOptional);
        
        </#if>
        </#if>
        <#else>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(any([=relationValue.eName]Id.class))).thenReturn(nullOptional);
       
        </#if>
        <#else>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName](any([=joinDetails.referenceColumnType].class))).thenReturn(nullOptional);
        </#if>
        </#list>
//		Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(<#assign i=relationValue.joinDetails?size><#if i ==1 ><#list relationValue.joinDetails as joinDetails><#if joinDetails.joinEntityName == relationValue.eName><#if joinDetails.joinColumn??><#if joinDetails.referenceColumnType?lower_case == "string">any(String.class)<#elseif joinDetails.referenceColumnType?lower_case == "long" || joinDetails.referenceColumnType?lower_case == "integer" || joinDetails.referenceColumnType?lower_case == "double" || joinDetails.referenceColumnType?lower_case == "short" || joinDetails.referenceColumnType?lower_case == "date" || joinDetails.referenceColumnType?lower_case == "java.sql.time" || joinDetails.referenceColumnType?lower_case == "biginteger" || joinDetails.referenceColumnType?lower_case == "bigdecimal" || joinDetails.referenceColumnType?lower_case == "localdate" || joinDetails.referenceColumnType?lower_case == "localdatetime" || joinDetails.referenceColumnType?lower_case == "localtime" || joinDetails.referenceColumnType?lower_case == "offsetdatetime" || joinDetails.referenceColumnType?lower_case == "offsettime">any([=joinDetails.referenceColumnType].class)</#if></#if></#if></#list><#else>any([=relationValue.eName]Id.class)</#if>)).thenReturn(nullOptional);
		Assertions.assertThat(_appService.create([=ClassName?uncap_first])).isEqualTo(null);
    }
    
    @Test
	public void update[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]DoesNotExistAndChildIsNullAndChildIsMandatory_ReturnNull() {

		Update[=ClassName]Input [=ClassName?uncap_first]Input = mock(Update[=ClassName]Input.class);
		[=EntityClassName] [=ClassName?uncap_first] = mock([=EntityClassName].class); 
		
     	Optional<[=EntityClassName]> [=ClassName?uncap_first]Optional = Optional.of(([=EntityClassName]) [=ClassName?uncap_first]);
		Mockito.when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time"|| value.fieldType?lower_case == "double" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]Optional);
		
		Mockito.when(_mapper.update[=ClassName]InputTo[=ClassName](any(Update[=ClassName]Input.class))).thenReturn([=ClassName?uncap_first]); 
		Assertions.assertThat(_appService.update(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">ID</#if></#if></#list></#if>,[=ClassName?uncap_first]Input)).isEqualTo(null);
	}
	
	@Test
	public void update[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]DoesNotExistAndChildIsNotNullAndChildIsMandatoryAndFindByIdIsNull_ReturnNull() {
		
		Update[=ClassName]Input [=ClassName?uncap_first]Input = new Update[=ClassName]Input();
	    <#assign i=relationValue.joinDetails?size>
        <#if i !=0 >
	  	<#list relationValue.joinDetails as joinDetails>
	  	<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable+"preference"))>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
        <#if relationValue.relation == "ManyToOne">
        <#if joinDetails.joinColumnType == "String">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](String.valueOf(ID));
        <#elseif joinDetails.joinColumnType == "Integer">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15);
		<#elseif joinDetails.joinColumnType == "Long">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15L);
		<#elseif joinDetails.joinColumnType == "Short">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first]((short) 15);
		<#elseif joinDetails.joinColumnType == "Float">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15F);
		<#elseif joinDetails.joinColumnType == "Double">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15D);
		<#elseif joinDetails.joinColumnType == "Boolean">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](true);
        <#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]("15"));
    	<#elseif joinDetails.joinColumnType == "LocalDate">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDate("1996-03-15"));
    	<#elseif joinDetails.joinColumnType == "LocalDateTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDateTime("1996-03-15 09:15:22"));
    	<#elseif joinDetails.joinColumnType == "LocalTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalTime("03:15:22"));
    	<#elseif joinDetails.joinColumnType == "OffsetDateTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetDateTime("1996-03-15 09:15:22+07:00"));
    	<#elseif joinDetails.joinColumnType == "OffsetTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetTime("03:15:22+07:00"));
        <#elseif joinDetails.joinColumnType == "Date">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToDate("1996-03-15 09:15:22"));
        <#elseif joinDetails.joinColumnType == "java.sql.Time">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime("03:15:22"));
		</#if>
		<#else>
		<#if joinDetails.joinColumnType == "String">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](String.valueOf(ID));
        <#elseif joinDetails.joinColumnType == "Integer">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15);
		<#elseif joinDetails.joinColumnType == "Long">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15L);
		<#elseif joinDetails.joinColumnType == "Short">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first]((short) 15);
		<#elseif joinDetails.joinColumnType == "Float">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15F);
		<#elseif joinDetails.joinColumnType == "Double">
		[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](15D);
		<#elseif joinDetails.joinColumnType == "Boolean">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](true);
        <#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]("15"));
    	<#elseif joinDetails.joinColumnType == "LocalDate">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDate("1996-03-15"));
    	<#elseif joinDetails.joinColumnType == "LocalDateTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDateTime("1996-03-15 09:15:22"));
    	<#elseif joinDetails.joinColumnType == "LocalTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalTime("03:15:22"));
    	<#elseif joinDetails.joinColumnType == "OffsetDateTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetDateTime("1996-03-15 09:15:22+07:00"));
    	<#elseif joinDetails.joinColumnType == "OffsetTime">
    	[=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetTime("03:15:22+07:00"));
        <#elseif joinDetails.joinColumnType == "Date">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToDate("1996-03-15 09:15:22"));
        <#elseif joinDetails.joinColumnType == "java.sql.Time">
        [=ClassName?uncap_first]Input.set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime("03:15:22"));
		</#if>
		</#if>
        </#if>
        </#if>
        </#if>
        </#list>
		</#if>
     
    	[=EntityClassName] [=ClassName?uncap_first] = mock([=EntityClassName].class);
		
     	Optional<[=EntityClassName]> [=ClassName?uncap_first]Optional = Optional.of(([=EntityClassName]) [=ClassName?uncap_first]);
		Mockito.when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time"|| value.fieldType?lower_case == "double" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]Optional);
		
		Mockito.when(_mapper.update[=ClassName]InputTo[=EntityClassName](any(Update[=ClassName]Input.class))).thenReturn([=ClassName?uncap_first]);
     	Optional<[=relationValue.eName]> nullOptional = Optional.ofNullable(null);
     	<#list relationValue.joinDetails as joinDetails>
        <#if !joinDetails.isUniqueFk>
        <#if !CompositeKeyClasses?seq_contains(relationValue.eName)>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(any([=joinDetails.referenceColumnType].class))).thenReturn(nullOptional);
        
        </#if>
        </#if>
        <#else>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(any([=relationValue.eName]Id.class))).thenReturn(nullOptional);
       
        </#if>
        <#else>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName](any([=joinDetails.referenceColumnType].class))).thenReturn(nullOptional);
        </#if>
        </#list>
	//	Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(<#assign i=relationValue.joinDetails?size><#if i ==1 ><#list relationValue.joinDetails as joinDetails><#if joinDetails.joinEntityName == relationValue.eName><#if joinDetails.joinColumn??>any([=joinDetails.referenceColumnType].class)</#if></#if></#list><#else>any([=relationValue.eName]Id.class)</#if>)).thenReturn(nullOptional);
		Assertions.assertThat(_appService.update(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey!false>ID</#if></#list></#if>,[=ClassName?uncap_first]Input)).isEqualTo(null);
	}

<#else>
    @Test
	public void create[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]DoesNotExistAndChildIsNullAndChildIsNotMandatory_Store[=ClassName]() {

		[=EntityClassName] [=ClassName?uncap_first] = mock([=EntityClassName].class);
		Create[=ClassName]Input [=ClassName?uncap_first]Input = mock(Create[=ClassName]Input.class);
		
		<#if AuthenticationType != "none"  && ClassName == AuthenticationTable>
		[=ClassName?cap_first]preference [=ClassName?uncap_first]preference = new [=ClassName?cap_first]preference();
		Optional<[=ClassName?cap_first]preference> [=ClassName?uncap_first]preferenceOptional = Optional.of(([=ClassName?cap_first]preference) [=ClassName?uncap_first]preference);
		Mockito.when(_[=ClassName?uncap_first]preferenceRepository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "bigdecimal"|| value.fieldType?lower_case == "biginteger"|| value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">ID <#elseif value.fieldType?lower_case == "string">ID.toString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]preferenceOptional);
		</#if>
		
		Mockito.when(_mapper.create[=ClassName]InputTo[=EntityClassName](any(Create[=ClassName]Input.class))).thenReturn([=ClassName?uncap_first]);
		Mockito.when(_[=ClassName?uncap_first]Repository.save(any([=EntityClassName].class))).thenReturn([=ClassName?uncap_first]);
		<#if AuthenticationType != "none"  && ClassName == AuthenticationTable>
		Assertions.assertThat(_appService.create([=ClassName?uncap_first]Input)).isEqualTo(_mapper.[=EntityClassName?uncap_first]ToCreate[=ClassName]Output([=ClassName?uncap_first],[=ClassName?uncap_first]preference)); 
        <#else>
	    Assertions.assertThat(_appService.create([=ClassName?uncap_first]Input)).isEqualTo(_mapper.[=EntityClassName?uncap_first]ToCreate[=ClassName]Output([=ClassName?uncap_first])); 
        </#if>
	}
	
    @Test
	public void update[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]DoesNotExistAndChildIsNullAndChildIsNotMandatory_ReturnUpdated[=ClassName]() {

		[=EntityClassName] [=ClassName?uncap_first] = mock([=EntityClassName].class);
		Update[=ClassName]Input [=ClassName?uncap_first]Input = mock(Update[=ClassName]Input.class);
		
		Optional<[=EntityClassName]> [=ClassName?uncap_first]Optional = Optional.of(([=EntityClassName]) [=ClassName?uncap_first]);
		Mockito.when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time"|| value.fieldType?lower_case == "double" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]Optional);
		
		Mockito.when(_mapper.update[=ClassName]InputTo[=EntityClassName](any(Update[=ClassName]Input.class))).thenReturn([=ClassName?uncap_first]);
		Mockito.when(_[=ClassName?uncap_first]Repository.save(any([=EntityClassName].class))).thenReturn([=ClassName?uncap_first]);
		Assertions.assertThat(_appService.update(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>ID</#if></#list></#if>,[=ClassName?uncap_first]Input)).isEqualTo(_mapper.[=EntityClassName?uncap_first]ToUpdate[=ClassName]Output([=ClassName?uncap_first]));
	}
	
</#if>
</#if>
</#if>
</#list>
<#else>
  @Test
	public void create[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]DoesNotExistAndChildIsNullAndChildIsMandatory_ReturnNull() {

		Create[=ClassName]Input [=ClassName?uncap_first] = mock(Create[=ClassName]Input.class);
		
		Mockito.when(_mapper.create[=ClassName]InputTo[=ClassName](any(Create[=ClassName]Input.class))).thenReturn(null); 
		Assertions.assertThat(_appService.create([=ClassName?uncap_first])).isEqualTo(null);
	}
	
	@Test
	public void create[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]DoesNotExistAndChildIsNotNullAndChildIsMandatoryAndFindByIdIsNull_ReturnNull() {

		Create[=ClassName]Input [=ClassName?uncap_first] = new Create[=ClassName]Input();
	    
        <#assign i=relationValue.joinDetails?size>
        <#if i !=0 >
	  	<#list relationValue.joinDetails as joinDetails>
        <#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable+"preference"))>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
       <#if relationValue.relation == "ManyToOne">
        <#if joinDetails.joinColumnType == "String">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](String.valueOf(ID));
        <#elseif joinDetails.joinColumnType == "Integer">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15);
		<#elseif joinDetails.joinColumnType == "Long">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15L);
		<#elseif joinDetails.joinColumnType == "Short">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first]((short) 15);
		<#elseif joinDetails.joinColumnType == "Float">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15F);
		<#elseif joinDetails.joinColumnType == "Double">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15D);
		<#elseif joinDetails.joinColumnType == "Boolean">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](true);
        <#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]("15"));
    	<#elseif joinDetails.joinColumnType == "LocalDate">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDate("1996-02-15"));
    	<#elseif joinDetails.joinColumnType == "LocalDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDateTime("1996-02-15 01:27:22"));
    	<#elseif joinDetails.joinColumnType == "LocalTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalTime("09:27:22"));
    	<#elseif joinDetails.joinColumnType == "OffsetDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetDateTime("1996-02-15 01:27:22+07:00"));
    	<#elseif joinDetails.joinColumnType == "OffsetTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetTime("09:27:22+07:00"));
        <#elseif joinDetails.joinColumnType == "Date">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToDate("1996-02-15 01:15:22"));
        <#elseif joinDetails.joinColumnType == "java.sql.time">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime("09:27:22"));
		</#if>
		<#else>
		<#if joinDetails.joinColumnType == "String">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](String.valueOf(ID));
        <#elseif joinDetails.joinColumnType == "Integer">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15);
		<#elseif joinDetails.joinColumnType == "Long">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15L);
		<#elseif joinDetails.joinColumnType == "Short">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first]((short) 15);
		<#elseif joinDetails.joinColumnType == "Float">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15F);
		<#elseif joinDetails.joinColumnType == "Double">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15D);
		<#elseif joinDetails.joinColumnType == "Boolean">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](true);
        <#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]("15"));
    	<#elseif joinDetails.joinColumnType == "LocalDate">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDate("1996-11-11"));
    	<#elseif joinDetails.joinColumnType == "LocalDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDateTime("1996-11-11 01:29:22"));
    	<#elseif joinDetails.joinColumnType == "LocalTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalTime("11:22:18"));
    	<#elseif joinDetails.joinColumnType == "OffsetDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetDateTime("1996-11-11 01:29:22+07:00"));
    	<#elseif joinDetails.joinColumnType == "OffsetTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetTime("11:22:18+07:00"));
        <#elseif joinDetails.joinColumnType == "Date">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToDate("1996-11-11 09:25:22"));
        <#elseif joinDetails.joinColumnType == "java.sql.time">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime("11:22:18"));
		</#if>
		</#if>
		
        </#if>
        </#if>
        </#if>
        </#list>
		</#if>
		
     	Optional<[=relationValue.eName]> nullOptional = Optional.ofNullable(null);
     	<#list relationValue.joinDetails as joinDetails>
        <#if !joinDetails.isUniqueFk>
        <#if !CompositeKeyClasses?seq_contains(relationValue.eName)>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(any([=joinDetails.referenceColumnType].class))).thenReturn(nullOptional);
        
        </#if>
        </#if>
        <#else>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(any([=relationValue.eName]Id.class))).thenReturn(nullOptional);
       
        </#if>
        <#else>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName](any([=joinDetails.referenceColumnType].class))).thenReturn(nullOptional);
        </#if>
        </#list>
	//	Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(<#assign i=relationValue.joinDetails?size><#if i ==1 ><#list relationValue.joinDetails as joinDetails><#if joinDetails.joinEntityName == relationValue.eName><#if joinDetails.joinColumn??>any([=joinDetails.joinColumnType].class)</#if></#if></#list><#else>any([=relationValue.eName]Id.class)</#if>)).thenReturn(nullOptional);
		Assertions.assertThat(_appService.create([=ClassName?uncap_first])).isEqualTo(null);
    }
    
    @Test
	public void update[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]DoesNotExistAndChildIsNullAndChildIsMandatory_ReturnNull() {

		Update[=ClassName]Input [=ClassName?uncap_first] = mock(Update[=ClassName]Input.class);
		[=EntityClassName] [=ClassName?uncap_first]Entity = mock([=EntityClassName].class); 
		
		Optional<[=EntityClassName]> [=ClassName?uncap_first]Optional = Optional.of(([=EntityClassName]) [=ClassName?uncap_first]Entity);
		Mockito.when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time"|| value.fieldType?lower_case == "double" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]Optional);
		
		Mockito.when(_mapper.update[=ClassName]InputTo[=ClassName](any(Update[=ClassName]Input.class))).thenReturn([=ClassName?uncap_first]Entity); 
		Assertions.assertThat(_appService.update(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>ID</#if></#list></#if>,[=ClassName?uncap_first])).isEqualTo(null);
	}
	
	@Test
	public void update[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]DoesNotExistAndChildIsNotNullAndChildIsMandatoryAndFindByIdIsNull_ReturnNull() {
		
		Update[=ClassName]Input [=ClassName?uncap_first] = new Update[=ClassName]Input();
	    <#assign i=relationValue.joinDetails?size>
        <#if i !=0 >
	  	<#list relationValue.joinDetails as joinDetails>
        <#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable+"preference"))>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
        <#if relationValue.relation == "ManyToOne">
        <#if joinDetails.joinColumnType == "String">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](String.valueOf(ID));
        <#elseif joinDetails.joinColumnType == "Integer">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15);
		<#elseif joinDetails.joinColumnType == "Long">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15L);
		<#elseif joinDetails.joinColumnType == "Short">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first]((short) 15);
		<#elseif joinDetails.joinColumnType == "Float">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15F);
		<#elseif joinDetails.joinColumnType == "Double">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15D);
		<#elseif joinDetails.joinColumnType == "Boolean">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](true);
        <#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]("15"));
    	<#elseif joinDetails.joinColumnType == "LocalDate">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDate("1997-09-15"));
    	<#elseif joinDetails.joinColumnType == "LocalDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDateTime("1997-09-15 09:15:22"));
    	<#elseif joinDetails.joinColumnType == "LocalTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalTime("09:09:22"));
    	<#elseif joinDetails.joinColumnType == "OffsetDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetDateTime("1997-09-15 09:15:22+07:00"));
    	<#elseif joinDetails.joinColumnType == "OffsetTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetTime("09:09:22+07:00"));
        <#elseif joinDetails.joinColumnType == "Date">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToDate("1997-09-15 09:15:22"));
		<#elseif joinDetails.joinColumnType == "java.sql.Time">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime("09:09:22"));
		</#if>
		<#else>
		<#if joinDetails.joinColumnType == "String">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](String.valueOf(ID));
       <#elseif joinDetails.joinColumnType == "Integer">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15);
		<#elseif joinDetails.joinColumnType == "Long">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15L);
		<#elseif joinDetails.joinColumnType == "Short">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first]((short) 15);
		<#elseif joinDetails.joinColumnType == "Float">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15F);
		<#elseif joinDetails.joinColumnType == "Double">
		[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](15D);
		<#elseif joinDetails.joinColumnType == "Boolean">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](true);
        <#elseif joinDetails.joinColumnType == "BigInteger" || joinDetails.joinColumnType == "BigDecimal">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](new [=joinDetails.joinColumnType]("15"));
    	<#elseif joinDetails.joinColumnType == "LocalDate">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDate("1997-09-15"));
    	<#elseif joinDetails.joinColumnType == "LocalDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalDateTime("1997-09-15 08:28:28"));
    	<#elseif joinDetails.joinColumnType == "LocalTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToLocalTime("08:28:28"));
    	<#elseif joinDetails.joinColumnType == "OffsetDateTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetDateTime("1997-09-15 08:28:28+07:00"));
    	<#elseif joinDetails.joinColumnType == "OffsetTime">
    	[=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToOffsetTime("08:28:28+07:00"));
        <#elseif joinDetails.joinColumnType == "Date">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToDate("1997-09-15 08:28:28"));
		<#elseif joinDetails.joinColumnType == "java.sql.Time">
        [=ClassName?uncap_first].set[=joinDetails.joinColumn?cap_first](SearchUtils.stringToTime("08:28:28"));
		</#if>
		</#if>
        </#if>
        </#if>
        </#if>
        </#list>
		</#if>
     
     	[=EntityClassName] [=ClassName?uncap_first]Entity = mock([=EntityClassName].class); 
		
		Optional<[=EntityClassName]> [=ClassName?uncap_first]Optional = Optional.of(([=EntityClassName]) [=ClassName?uncap_first]Entity);
		Mockito.when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time"|| value.fieldType?lower_case == "double" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]Optional);
		
		Mockito.when(_mapper.update[=ClassName]InputTo[=ClassName](any(Update[=ClassName]Input.class))).thenReturn([=ClassName?uncap_first]Entity); 
     	Optional<[=relationValue.eName]> nullOptional = Optional.ofNullable(null);
     	<#list relationValue.joinDetails as joinDetails>
        <#if !joinDetails.isUniqueFk>
        <#if !CompositeKeyClasses?seq_contains(relationValue.eName)>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(any([=joinDetails.referenceColumnType].class))).thenReturn(nullOptional);
        
        </#if>
        </#if>
        <#else>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(any([=relationValue.eName]Id.class))).thenReturn(nullOptional);
       
        </#if>
        <#else>
        Mockito.when(_[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName](any([=joinDetails.referenceColumnType].class))).thenReturn(nullOptional);
        </#if>
        </#list>
	//	Mockito.when(_[=relationValue.eName?uncap_first]Repository.findById(<#assign i=relationValue.joinDetails?size><#if i ==1 ><#list relationValue.joinDetails as joinDetails><#if joinDetails.joinEntityName == relationValue.eName><#if joinDetails.joinColumn??>any([=joinDetails.joinColumnType].class)</#if></#if></#list><#else>any([=relationValue.eName]Id.class)</#if>)).thenReturn(nullOptional);
		Assertions.assertThat(_appService.update(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>ID</#if></#list></#if>,[=ClassName?uncap_first])).isEqualTo(null);
	}

</#if>
		
<#break>
</#if>
</#if>
</#list>
	@Test
	public void update[=ClassName]_[=ClassName]IdIsNotNullAndIdExists_ReturnUpdated[=ClassName]() {

		[=EntityClassName] [=ClassName?uncap_first]Entity = mock([=EntityClassName].class);
		Update[=ClassName]Input [=ClassName?uncap_first]= mock(Update[=ClassName]Input.class);
		
		Optional<[=EntityClassName]> [=ClassName?uncap_first]Optional = Optional.of(([=EntityClassName]) [=ClassName?uncap_first]Entity);
		Mockito.when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time"|| value.fieldType?lower_case == "double" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]Optional);
		<#if AuthenticationType != "none"  && ClassName == AuthenticationTable>
        <#if ProcessManagement>
        
        ActIdUserEntity actIdUser = mock (ActIdUserEntity.class);
 		Mockito.when(actIdUserMapper.createUsersEntityToActIdUserEntity(any([=ClassName]Entity.class))).thenReturn(actIdUser);
 		doNothing().when(idmIdentityService).updateUser(any([=ClassName]Entity.class),any(ActIdUserEntity.class)); 
 		</#if>
	 	</#if>
	 		
		Mockito.when(_mapper.update[=ClassName]InputTo[=EntityClassName](any(Update[=ClassName]Input.class))).thenReturn([=ClassName?uncap_first]Entity);
		Mockito.when(_[=ClassName?uncap_first]Repository.save(any([=EntityClassName].class))).thenReturn([=ClassName?uncap_first]Entity);
		Assertions.assertThat(_appService.update(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>ID</#if></#list></#if>,[=ClassName?uncap_first])).isEqualTo(_mapper.[=EntityClassName?uncap_first]ToUpdate[=ClassName]Output([=ClassName?uncap_first]Entity));
	}
    
	@Test
	public void delete[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]Exists_[=ClassName]Removed() {

		[=EntityClassName] [=ClassName?uncap_first] = mock([=EntityClassName].class);
		Optional<[=EntityClassName]> [=ClassName?uncap_first]Optional = Optional.of(([=EntityClassName?cap_first]) [=ClassName?uncap_first]);
		Mockito.when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]Optional);
		<#if ClassName == AuthenticationTable>
		<#if ReportingModule>
		
		List<Dashboardversionreport> dvrList = new ArrayList<>();
		Mockito.when(_reportDashboardRepository.findBy[=AuthenticationTable]Id(<#list AuthPrimaryKeys as key,value><#if value?lower_case == "long">anyLong()<#elseif value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "float" || value?lower_case == "boolean" || value?lower_case == "date" || value?lower_case == "java.sql.time" || value?lower_case == "double" || value?lower_case == "bigdecimal" || value?lower_case == "biginteger" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">any([=value].class)<#elseif value?lower_case == "string">anyString()</#if><#sep>,</#list>)).thenReturn(dvrList);
		
		List<Dashboardversion> dvList= new ArrayList<>();
		Mockito.when(_dashboardversionRepository.findBy[=AuthenticationTable]Id(<#list AuthPrimaryKeys as key,value><#if value?lower_case == "long">anyLong()<#elseif value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "float" || value?lower_case == "boolean" || value?lower_case == "date" || value?lower_case == "java.sql.time" || value?lower_case == "double" || value?lower_case == "bigdecimal" || value?lower_case == "biginteger" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">any([=value].class)<#elseif value?lower_case == "string">anyString()</#if><#sep>,</#list>)).thenReturn(dvList);
		
		List<Reportversion> rvList= new ArrayList<>();
		Mockito.when(_reportversionRepository.findBy[=AuthenticationTable]Id(<#list AuthPrimaryKeys as key,value><#if value?lower_case == "long">anyLong()<#elseif value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "float" || value?lower_case == "boolean" || value?lower_case == "date" || value?lower_case == "java.sql.time" || value?lower_case == "double" || value?lower_case == "bigdecimal" || value?lower_case == "biginteger" || value?lower_case == "localdate" || value?lower_case == "localdatetime" || value?lower_case == "localtime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">any([=value].class)<#elseif value?lower_case == "string">anyString()</#if><#sep>,</#list>)).thenReturn(rvList);
		</#if>
		[=ClassName?cap_first]preference [=ClassName?uncap_first]preference = mock([=ClassName?cap_first]preference.class);
		Optional<[=ClassName?cap_first]preference> [=ClassName?uncap_first]preferenceOptional = Optional.of(([=ClassName?cap_first]preference) [=ClassName?uncap_first]preference);
		Mockito.when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]Optional);
		Mockito.when(_[=ClassName?uncap_first]preferenceRepository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]preferenceOptional);
		doNothing().when(_[=ClassName?uncap_first]preferenceRepository).delete(any([=ClassName?cap_first]preference.class));
		</#if>
		<#if AuthenticationType != "none"  && ClassName == AuthenticationTable>
		<#if ProcessManagement>
 		 
 		doNothing().when(idmIdentityService).deleteUser(anyString()); 
 		</#if>
 		</#if>
 		
		_appService.delete(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>ID</#if></#list></#if>); 
		verify(_[=ClassName?uncap_first]Repository).delete([=ClassName?uncap_first]);
	}
	
	@Test
	public void find_ListIsEmpty_ReturnList() throws Exception {

		List<[=EntityClassName]> list = new ArrayList<>();
		Page<[=EntityClassName]> foundPage = new PageImpl(list);
		Pageable pageable = mock(Pageable.class);
		List<Find[=ClassName]ByIdOutput> output = new ArrayList<>();
		SearchCriteria search= new SearchCriteria();

		Mockito.when(_appService.search(any(SearchCriteria.class))).thenReturn(new BooleanBuilder());
		Mockito.when(_[=ClassName?uncap_first]Repository.findAll(any(Predicate.class),any(Pageable.class))).thenReturn(foundPage);
		Assertions.assertThat(_appService.find(search, pageable)).isEqualTo(output);
	}
	
	@Test
	public void find_ListIsNotEmpty_ReturnList() throws Exception {

		List<[=EntityClassName]> list = new ArrayList<>();
		[=EntityClassName] [=ClassName?uncap_first] = mock([=EntityClassName].class);
		list.add([=ClassName?uncap_first]);
    	Page<[=EntityClassName]> foundPage = new PageImpl(list);
		Pageable pageable = mock(Pageable.class);
		List<Find[=ClassName]ByIdOutput> output = new ArrayList<>();
        SearchCriteria search= new SearchCriteria();

        <#if AuthenticationType != "none"  && ClassName == AuthenticationTable>
	    [=ClassName?cap_first]preference [=ClassName?uncap_first]preference = new [=ClassName?cap_first]preference();
		Optional<[=ClassName?cap_first]preference> [=ClassName?uncap_first]preferenceOptional = Optional.of(([=ClassName?cap_first]preference) [=ClassName?uncap_first]preference);
		Mockito.when(_[=ClassName?uncap_first]preferenceRepository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass?cap_first].class)<#else><#list Fields as key,value><#if value.isPrimaryKey>any([=value.fieldType].class)</#if></#list></#if>)).thenReturn([=ClassName?uncap_first]preferenceOptional);
		
		output.add(_mapper.[=EntityClassName?uncap_first]ToFind[=ClassName]ByIdOutput([=ClassName?uncap_first], [=ClassName?uncap_first]preference));
		<#else>
		output.add(_mapper.[=EntityClassName?uncap_first]ToFind[=ClassName]ByIdOutput([=ClassName?uncap_first]));
		</#if>
		
		Mockito.when(_appService.search(any(SearchCriteria.class))).thenReturn(new BooleanBuilder());
    	Mockito.when(_[=ClassName?uncap_first]Repository.findAll(any(Predicate.class),any(Pageable.class))).thenReturn(foundPage);
		Assertions.assertThat(_appService.find(search, pageable)).isEqualTo(output);
	}
	
	@Test
	public void searchKeyValuePair_PropertyExists_ReturnBooleanBuilder() {
		Q[=EntityClassName] [=ClassName?uncap_first] = Q[=EntityClassName].[=EntityClassName?uncap_first]Entity;
	    SearchFields searchFields = new SearchFields();
		searchFields.setOperator("equals");
		searchFields.setSearchValue("xyz");
	    Map<String,SearchFields> map = new HashMap<>();
	    <#list Fields as key,value>
        <#if value.fieldType?lower_case == "string">
        <#if value.isPrimaryKey==false>
        map.put("[=key?uncap_first]",searchFields);
        <#break>
		</#if> 
		</#if> 
        </#list>		
		Map<String,String> searchMap = new HashMap<>();
        searchMap.put("xyz",String.valueOf(ID));
		BooleanBuilder builder = new BooleanBuilder();
		<#list Fields as key,value>
        <#if value.fieldType?lower_case == "string">
        <#if value.isPrimaryKey==false>
        builder.and([=ClassName?uncap_first].[=key?uncap_first].eq("xyz"));
        <#break>
		</#if> 
		</#if> 
        </#list>
		Assertions.assertThat(_appService.searchKeyValuePair([=ClassName?uncap_first],map,searchMap)).isEqualTo(builder);
	}
	
	@Test (expected = Exception.class)
	public void checkProperties_PropertyDoesNotExist_ThrowException() throws Exception {
		List<String> list = new ArrayList<>();
		list.add("xyz");
		_appService.checkProperties(list);
	}
	
	@Test
	public void checkProperties_PropertyExists_ReturnNothing() throws Exception {
		List<String> list = new ArrayList<>();
		<#list Fields as key,value>
        <#if value.fieldType?lower_case == "string">
        <#if value.isPrimaryKey==false>
        list.add("[=key?uncap_first]");
		</#if> 
		</#if> 
        </#list>
		_appService.checkProperties(list);
	}
	
	@Test
	public void search_SearchIsNotNullAndSearchContainsCaseThree_ReturnBooleanBuilder() throws Exception {
	
		Map<String,SearchFields> map = new HashMap<>();
		Q[=EntityClassName] [=ClassName?uncap_first] = Q[=EntityClassName].[=EntityClassName?uncap_first]Entity;
		List<SearchFields> fieldsList= new ArrayList<>();
		SearchFields fields=new SearchFields();
		SearchCriteria search= new SearchCriteria();
		search.setType(3);
		search.setValue("xyz");
		search.setOperator("equals");
		<#list Fields as key,value>
        <#if value.fieldType?lower_case == "string">
        <#if value.isPrimaryKey==false>
        fields.setFieldName("[=key?uncap_first]");
        <#break>
		</#if> 
		</#if> 
        </#list>
        fields.setOperator("equals");
		fields.setSearchValue("xyz");
        fieldsList.add(fields);
        search.setFields(fieldsList);
		BooleanBuilder builder = new BooleanBuilder();
	    <#list Fields as key,value>
        <#if value.fieldType?lower_case == "string">
        <#if value.isPrimaryKey==false>
        builder.or([=ClassName?uncap_first].[=key?uncap_first].eq("xyz"));
        <#break>
		</#if> 
		</#if> 
        </#list>
        Mockito.doNothing().when(_appService).checkProperties(any(List.class));
		Mockito.doReturn(builder).when(_appService).searchKeyValuePair(any(Q[=EntityClassName].class), any(HashMap.class), any(HashMap.class));
        
		Assertions.assertThat(_appService.search(search)).isEqualTo(builder);
	}
	
	@Test
	public void search_StringIsNull_ReturnNull() throws Exception {

		Assertions.assertThat(_appService.search(null)).isEqualTo(null);
	}
   <#list Relationship as relationKey, relationValue>
   <#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable+"preference"))>
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
   
    //[=relationValue.eName]
	@Test
	public void Get[=relationValue.fName?cap_first]_If[=ClassName]IdAnd[=relationValue.eName]IdIsNotNullAnd[=ClassName]Exists_Return[=relationValue.eName]() {
		[=EntityClassName] [=ClassName?uncap_first] = mock([=EntityClassName].class);
		Optional<[=EntityClassName]> [=ClassName?uncap_first]Optional = Optional.of(([=EntityClassName?cap_first]) [=ClassName?uncap_first]);
		[=relationValue.eName] [=relationValue.eName?uncap_first]Entity = mock([=relationValue.eName].class);

		Mockito.when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn([=ClassName?uncap_first]Optional);

		Mockito.when([=ClassName?uncap_first].get[=relationValue.fName?cap_first]()).thenReturn([=relationValue.eName?uncap_first]Entity);
		Assertions.assertThat(_appService.get[=relationValue.fName?cap_first](<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>ID</#if></#list></#if>)).isEqualTo(_mapper.[=relationValue.fName?uncap_first]ToGet[=relationValue.eName]Output([=relationValue.eName?uncap_first]Entity, [=ClassName?uncap_first]));
	}

	@Test 
	public void Get[=relationValue.fName?cap_first]_If[=ClassName]IdAnd[=relationValue.eName]IdIsNotNullAnd[=ClassName]DoesNotExist_ReturnNull() {
		Optional<[=ClassName]> nullOptional = Optional.ofNullable(null);;
		Mockito.when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time"|| value.fieldType?lower_case == "double" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn(nullOptional);
		Assertions.assertThat(_appService.get[=relationValue.fName?cap_first](<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>ID</#if></#list></#if>)).isEqualTo(null);
	}
   </#if>
   </#if>
  </#list>

  <#if CompositeKeyClasses?seq_contains(ClassName)>
  
	@Test
	public void Parse[=ClassName]Key_KeysStringIsNotEmptyAndKeyValuePairExists_Return[=IdClass]()
	{
		String keyString= "<#list PrimaryKeys as fieldName,fieldType><#if fieldName_has_next><#if fieldType?lower_case == "boolean">[=fieldName]=true,<#elseif fieldType?lower_case == "localdate">[=fieldName]=1997-09-15,<#elseif fieldType?lower_case == "localdatetime">[=fieldName]=1997-01-09 07:29:28,<#elseif fieldType?lower_case == "localtime">[=fieldName]=07:29:28,<#elseif fieldType?lower_case == "offsetdatetime">[=fieldName]=1997-01-09 07:29:28+07:00,<#elseif fieldType?lower_case == "offsettime">[=fieldName]=07:27:28+07:00,<#else>[=fieldName]=15,</#if><#else><#if fieldType?lower_case == "boolean">[=fieldName]=true<#elseif fieldType?lower_case == "localdate">[=fieldName]=1997-09-15<#elseif fieldType?lower_case == "localdatetime">[=fieldName]=1997-01-09 07:29:28<#elseif fieldType?lower_case == "localtime">[=fieldName]=07:29:28<#elseif fieldType?lower_case == "offsetdatetime">[=fieldName]=1997-01-09 07:29:28+07:00<#elseif fieldType?lower_case == "offsettime">[=fieldName]=07:27:28+07:00<#else>[=fieldName]=15</#if></#if></#list>";
	
		[=IdClass] [=IdClass?uncap_first] = new [=IdClass]();
		<#list PrimaryKeys as fieldName,fieldType>
		<#if fieldType == "String" >
		[=IdClass?uncap_first].set[=fieldName?cap_first](String.valueOf(ID));
		<#elseif fieldType == "Integer">
        [=IdClass?uncap_first].set[=fieldName?cap_first](15);
		<#elseif fieldType == "Long">
        [=IdClass?uncap_first].set[=fieldName?cap_first](15L);
		<#elseif fieldType == "Short">
		[=IdClass?uncap_first].set[=fieldName?cap_first]((short) 15);
		<#elseif fieldType == "Float">
		[=IdClass?uncap_first].set[=fieldName?cap_first](15F);
		<#elseif fieldType == "Double">
		[=IdClass?uncap_first].set[=fieldName?cap_first](15D);
		<#elseif fieldType == "Boolean">
        [=IdClass?uncap_first].set[=fieldName?cap_first](true);
        <#elseif fieldType == "BigInteger" || fieldType == "BigDecimal">
        [=IdClass?uncap_first].set[=fieldName?cap_first](new [=fieldType]("15"));
    	<#elseif fieldType == "LocalDate">
    	[=IdClass?uncap_first].set[=fieldName?cap_first](SearchUtils.stringToLocalDate("1997-09-15"));
    	<#elseif fieldType == "LocalDateTime">
    	[=IdClass?uncap_first].set[=fieldName?cap_first](SearchUtils.stringToLocalDateTime("1997-01-09 07:29:28"));
    	<#elseif fieldType == "LocalTime">
    	[=IdClass?uncap_first].set[=fieldName?cap_first](SearchUtils.stringToLocalDateTime("1997-01-09 07:29:28"));
    	<#elseif fieldType == "OffsetDateTime">
    	[=IdClass?uncap_first].set[=fieldName?cap_first](SearchUtils.stringToOffsetDateTime("1997-01-09 07:29:28+07:00"));
    	<#elseif fieldType == "OffsetTime">
    	[=IdClass?uncap_first].set[=fieldName?cap_first](SearchUtils.stringToOffsetTime("07:27:28+07:00"));
    	<#elseif fieldType == "Date">
		[=IdClass?uncap_first].set[=fieldName?cap_first](SearchUtils.stringToDate("1997-01-09 07:29:28"));
		<#elseif fieldType == "java.sql.Time">
		[=IdClass?uncap_first].set[=fieldName?cap_first](SearchUtils.stringToTime("07:27:28"));
		</#if>
		</#list>

		Assertions.assertThat(_appService.parse[=ClassName]Key(keyString)).isEqualToComparingFieldByField([=IdClass?uncap_first]);
	}
	
	@Test
	public void Parse[=ClassName]Key_KeysStringIsEmpty_ReturnNull()
	{
		String keyString= "";
		Assertions.assertThat(_appService.parse[=ClassName]Key(keyString)).isEqualTo(null);
	}
	
	@Test
	public void Parse[=ClassName]Key_KeysStringIsNotEmptyAndKeyValuePairDoesNotExist_ReturnNull()
	{
		String keyString= "<#list PrimaryKeys as fieldName,fieldType>[=fieldName]"<#break></#list>;

		Assertions.assertThat(_appService.parse[=ClassName]Key(keyString)).isEqualTo(null);
	}
	</#if>
    <#if (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
	
	@Test 
	public void find[=ClassName]ByName_NameIsNotNullAnd[=ClassName]DoesNotExist_ReturnNull() {
        <#if AuthenticationFields??>
	    <#list AuthenticationFields as authKey,authValue>
	    <#if authKey== "UserName">
		Mockito.when(_[=ClassName?uncap_first]Repository.findBy[=authValue.fieldName?cap_first]IgnoreCase(anyString())).thenReturn(null);	
		Assertions.assertThat(_appService.findBy[=authValue.fieldName?cap_first]("User1")).isEqualTo(null);	
        </#if>
	    </#list>
	    <#else>
	    Mockito.when(_[=ClassName?uncap_first]Repository.findByUserNameIgnoreCase(anyString())).thenReturn(null);	
		Assertions.assertThat(_appService.findByUserName("User1")).isEqualTo(null);	
        </#if>
	}

	@Test
	public void find[=ClassName]ByName_NameIsNotNullAnd[=ClassName]Exists_ReturnA[=ClassName]() {

		[=EntityClassName] [=ClassName?uncap_first] = mock([=EntityClassName].class);
        <#if AuthenticationFields??>
	    <#list AuthenticationFields as authKey,authValue>
	    <#if authKey== "UserName">
		Mockito.when(_[=ClassName?uncap_first]Repository.findBy[=authValue.fieldName?cap_first]IgnoreCase(anyString())).thenReturn([=ClassName?uncap_first]);
		Assertions.assertThat(_appService.findBy[=authValue.fieldName?cap_first]("User1")).isEqualTo(_mapper.[=EntityClassName?uncap_first]ToFind[=ClassName]By[=AuthenticationFields.UserName.fieldName?cap_first]Output([=ClassName?uncap_first]));
		</#if>
	    </#list>
	    <#else>
	    Mockito.when(_[=ClassName?uncap_first]Repository.findByUserNameIgnoreCase(anyString())).thenReturn([=ClassName?uncap_first]);
		Assertions.assertThat(_appService.findByUserName("User1")).isEqualTo(_mapper.[=EntityClassName?uncap_first]ToFind[=ClassName]ByNameOutput([=ClassName?uncap_first]));
        </#if>
	}
	</#if>
	<#list Relationship as relationKey,relationValue>
    <#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable+"preference"))>
	<#if relationValue.relation == "OneToMany">
	<#list relationValue.joinDetails as joinDetails>
    <#assign i=relationValue.joinDetails?size>
    <#if i!=1>
    @Test
	public void Parse[=relationValue.fName?cap_first]JoinColumn_KeysStringIsNotEmptyAndKeyValuePairExists_ReturnNull()
	{
	    Map<String,String> joinColumnMap = new HashMap<String,String>();
		String keyString= "<#list relationValue.joinDetails as joinDetails>[=joinDetails.referenceColumn]=15<#sep>,</#list>";
		
		<#list relationValue.joinDetails as joinDetails>
		joinColumnMap.put("[=joinDetails.joinColumn?uncap_first]","15");
		</#list>
		Assertions.assertThat(_appService.parse[=relationValue.fName?cap_first]JoinColumn(keyString)).isEqualTo(joinColumnMap);
	}
    <#elseif i==1>
	@Test
	public void Parse[=relationValue.fName]JoinColumn_KeysStringIsNotEmptyAndKeyValuePairDoesNotExist_ReturnNull()
	{
	    Map<String,String> joinColumnMap = new HashMap<String,String>();
		String keyString= "15";
		<#list relationValue.joinDetails as joinDetails>
		<#if joinDetails.joinColumn?? >
		<#assign i=relationValue.joinDetails?size>
        <#if i==1>
		joinColumnMap.put("[=joinDetails.joinColumn?uncap_first]", keyString);
		<#else>
		joinColumnMap.put("[=joinDetails.joinColumn?uncap_first]", keyMap.get("[=joinDetails.referenceColumn]"));
		<#if joinDetails.descriptiveCol?? && joinDetails.joinColumn != joinDetails.descriptiveCol>
		joinColumnMap.put("[=joinDetails.descriptiveCol]", keyMap.get("[=joinDetails.descriptiveCol]"));
		</#if>
		</#if>
		</#if>
		</#list>
		Assertions.assertThat(_appService.parse[=relationValue.fName?cap_first]JoinColumn(keyString)).isEqualTo(joinColumnMap);
	}
	</#if>
	<#break>
    </#list>
     </#if>
     </#if>
    </#list>
}