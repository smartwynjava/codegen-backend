package [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case];

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.util.Optional;
import java.math.BigDecimal;
import java.math.BigInteger;
import java.time.*;

import org.assertj.core.api.Assertions;
import org.junit.After;
import org.junit.Before;
import org.junit.Test;
import org.junit.runner.RunWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.Mockito;
import org.mockito.MockitoAnnotations;
import org.slf4j.Logger;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.test.context.junit4.SpringJUnit4ClassRunner;

import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].[=EntityClassName];
<#list Relationship as relationKey, relationValue>
<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable+"preference"))>
<#if ClassName != relationValue.eName>
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role")>.authorization</#if>.[=relationValue.eName?lower_case].I[=relationValue.eName]Repository;
</#if>
<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName]Entity;
</#if>
</#if>   
</#list>
<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=IdClassName?lower_case].[=IdClass];
</#if>
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].I[=ClassName]Repository;
import [=CommonModulePackage].logging.LoggingHelper;
import [=CommonModulePackage].search.*;
import com.querydsl.core.types.Predicate;
<#list Fields as key,value>
<#if value.isPrimaryKey!false && value.fieldType?lower_case == "date">
import java.util.Date;
<#break>
</#if>
</#list>

@RunWith(SpringJUnit4ClassRunner.class)
public class [=ClassName]ManagerTest {

	@InjectMocks
	protected [=ClassName]Manager _[=ClassName?uncap_first]Manager;
	
	@Mock
	protected I[=ClassName]Repository  _[=ClassName?uncap_first]Repository;
	<#assign fList = []/>
   	<#list Relationship as relationKey,relationValue>
   	<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable+"preference"))>
   	<#if !fList?seq_contains(relationValue.eName)>
    <#if ClassName != relationValue.eName>
    
    @Mock
	protected I[=relationValue.eName]Repository  _[=relationValue.eName?lower_case]Repository;
	<#assign fList = fList + [relationValue.eName]/>
    </#if>
    </#if>
    </#if>
    </#list>

	@Mock
    protected Logger loggerMock;
   
	@Mock
	protected LoggingHelper logHelper;
	
	<#if CompositeKeyClasses?seq_contains(ClassName)>
	@Mock
	protected [=IdClass] [=IdClass?uncap_first];
	<#else>
	<#list Fields as key,value>
	<#if value.isPrimaryKey>
	<#if value.fieldType?lower_case == "long">
	protected static [=value.fieldType?cap_first] ID=15L;
	<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short">
	protected static [=value.fieldType?cap_first] ID=15;
	<#elseif value.fieldType?lower_case == "boolean">
    protected static [=value.fieldType?cap_first] ID = true;
	<#elseif value.fieldType?lower_case == "double">
	protected static [=value.fieldType?cap_first] ID=15D;
	<#elseif value.fieldType?lower_case == "float">
    protected static [=value.fieldType?cap_first] ID = 15F;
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
    <#elseif value.fieldType?lower_case == "date">
    protected static [=value.fieldType?cap_first] ID = new Date();
    <#elseif value.fieldType?lower_case == "java.sql.time">
    protected static [=value.fieldType] ID =  new java.sql.Time(new Date().getTime());
	<#elseif value.fieldType?lower_case == "string">
	protected static String ID="15";
	</#if></#if></#list></#if>
	
	@Before
	public void setUp() {
		MockitoAnnotations.initMocks(_[=ClassName?uncap_first]Manager);
		when(logHelper.getLogger()).thenReturn(loggerMock);
		doNothing().when(loggerMock).error(anyString());
	}

<#--	@After-->
<#--	public void tearDown() throws Exception {-->
<#--	}-->
	
	@Test
	public void find[=ClassName]ById_IdIsNotNullAndIdExists_Return[=ClassName]() {
		[=ClassName]Entity [=ClassName?uncap_first] =mock([=ClassName]Entity.class);

        Optional<[=ClassName]Entity> db[=ClassName] = Optional.of(([=ClassName]Entity) [=ClassName?uncap_first]);
		Mockito.when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn(db[=ClassName]);
		Assertions.assertThat(_[=ClassName?uncap_first]Manager.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>ID</#if></#list></#if>)).isEqualTo([=ClassName?uncap_first]);
	}

	@Test 
	public void find[=ClassName]ById_IdIsNotNullAndIdDoesNotExist_ReturnNull() {

	    Mockito.<Optional<[=ClassName]Entity>>when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn(Optional.empty());
		Assertions.assertThat(_[=ClassName?uncap_first]Manager.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>ID</#if></#list></#if>)).isEqualTo(null);
	}
	<#if (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
	<#if AuthenticationFields??>
	<#list AuthenticationFields as authKey,authValue>
	<#if authKey== "UserName">
	
    @Test
	public void find[=ClassName]ByName_NameIsNotNullAndNameExists_ReturnA[=ClassName]() {
		[=EntityClassName] [=ClassName?uncap_first]Entity = mock([=EntityClassName].class);

		Mockito.when(_[=ClassName?uncap_first]Repository.findBy[=authValue.fieldName?cap_first](anyString())).thenReturn([=ClassName?uncap_first]Entity);
		Assertions.assertThat(_[=ClassName?uncap_first]Manager.findBy[=authValue.fieldName?cap_first]("User1")).isEqualTo([=ClassName?uncap_first]Entity);
	}

	@Test 
	public void find[=ClassName]ByName_NameIsNotNullAndNameDoesNotExist_ReturnNull() {

		Mockito.when(_[=ClassName?uncap_first]Repository.findBy[=authValue.fieldName?cap_first](anyString())).thenReturn(null);
		Assertions.assertThat(_[=ClassName?uncap_first]Manager.findBy[=authValue.fieldName?cap_first]("User1")).isEqualTo(null);
	
	}
	</#if>
    </#list>
    <#else>
    @Test
	public void find[=ClassName]ByName_NameIsNotNullAndNameExists_ReturnA[=ClassName]() {
		[=EntityClassName] [=ClassName?uncap_first]Entity = mock([=EntityClassName].class);

		Mockito.when(_[=ClassName?uncap_first]Repository.findByUserName(anyString())).thenReturn([=ClassName?uncap_first]Entity);
		Assertions.assertThat(_[=ClassName?uncap_first]Manager.findByUserName("User1")).isEqualTo([=ClassName?uncap_first]Entity);
	}

	@Test 
	public void find[=ClassName]ByName_NameIsNotNullAndNameDoesNotExist_ReturnNull() {

		Mockito.when(_[=ClassName?uncap_first]Repository.findByUserName(anyString())).thenReturn(null);
		Assertions.assertThat(_[=ClassName?uncap_first]Manager.findByUserName("User1")).isEqualTo(null);
	
	}
    </#if>
    </#if>
	
	@Test
	public void create[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]DoesNotExist_Store[=ClassName]() {

		[=ClassName]Entity [=ClassName?uncap_first] =mock([=ClassName]Entity.class);
		Mockito.when(_[=ClassName?uncap_first]Repository.save(any([=ClassName]Entity.class))).thenReturn([=ClassName?uncap_first]);
		Assertions.assertThat(_[=ClassName?uncap_first]Manager.create([=ClassName?uncap_first])).isEqualTo([=ClassName?uncap_first]);
	}

	@Test
	public void delete[=ClassName]_[=ClassName]Exists_Remove[=ClassName]() {

		[=ClassName]Entity [=ClassName?uncap_first] =mock([=ClassName]Entity.class);
		_[=ClassName?uncap_first]Manager.delete([=ClassName?uncap_first]);
		verify(_[=ClassName?uncap_first]Repository).delete([=ClassName?uncap_first]);
	}

	@Test
	public void update[=ClassName]_[=ClassName]IsNotNullAnd[=ClassName]Exists_Update[=ClassName]() {
		
		[=ClassName]Entity [=ClassName?uncap_first] =mock([=ClassName]Entity.class);
		Mockito.when(_[=ClassName?uncap_first]Repository.save(any([=ClassName]Entity.class))).thenReturn([=ClassName?uncap_first]);
		Assertions.assertThat(_[=ClassName?uncap_first]Manager.update([=ClassName?uncap_first])).isEqualTo([=ClassName?uncap_first]);
	}

	@Test
	public void findAll_PageableIsNotNull_ReturnPage() {
		Page<[=ClassName]Entity> [=ClassName?uncap_first] = mock(Page.class);
		Pageable pageable = mock(Pageable.class);
		Predicate predicate = mock(Predicate.class);

		Mockito.when(_[=ClassName?uncap_first]Repository.findAll(any(Predicate.class),any(Pageable.class))).thenReturn([=ClassName?uncap_first]);
		Assertions.assertThat(_[=ClassName?uncap_first]Manager.findAll(predicate,pageable)).isEqualTo([=ClassName?uncap_first]);
	}
	
  <#list Relationship as relationKey,relationValue>
  <#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable+"preference"))>
  <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
    //[=relationValue.eName]
	@Test
	public void get[=relationValue.fName?cap_first]_if_[=ClassName]IdIsNotNull_return[=relationValue.eName]() {

		[=EntityClassName] [=ClassName?uncap_first]Entity = mock([=EntityClassName].class);
		[=relationValue.eName]Entity [=relationValue.eName?uncap_first] = mock([=relationValue.eName]Entity.class);
		
        Optional<[=EntityClassName]> db[=ClassName] = Optional.of(([=EntityClassName]) [=ClassName?uncap_first]Entity);
		Mockito.<Optional<[=EntityClassName]>>when(_[=ClassName?uncap_first]Repository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>any([=IdClass].class)<#else><#list Fields as key,value><#if value.isPrimaryKey><#if value.fieldType?lower_case == "long">anyLong()<#elseif value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" ||  value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">any([=value.fieldType].class)<#elseif value.fieldType?lower_case == "string">anyString()</#if></#if></#list></#if>)).thenReturn(db[=ClassName]);
		Mockito.when([=ClassName?uncap_first]Entity.get[=relationValue.fName?cap_first]()).thenReturn([=relationValue.eName?uncap_first]);
		Assertions.assertThat(_[=ClassName?uncap_first]Manager.get[=relationValue.fName?cap_first](<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>ID</#if></#list></#if>)).isEqualTo([=relationValue.eName?uncap_first]);

	}
</#if>
   </#if>
  </#list>
}
