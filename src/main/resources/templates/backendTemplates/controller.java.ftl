package [=PackageName]<#if ClassName == "File">.addons.docmgmt.restcontrollers<#else>.restcontrollers.core</#if>;

import lombok.NonNull;
import lombok.RequiredArgsConstructor;
<#if AuthenticationType != "none" &&  (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
import javax.persistence.EntityExistsException;
</#if>
import javax.persistence.EntityNotFoundException;
import javax.validation.Valid;

<#if AuthenticationType != "none">
import org.springframework.security.access.prepost.PreAuthorize;
</#if>
import org.springframework.beans.factory.annotation.Qualifier;
import org.apache.commons.beanutils.PropertyUtils;
import org.springframework.core.env.Environment;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.HttpHeaders;
import java.lang.reflect.InvocationTargetException;
<#if AuthenticationType != "none" && (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
<#if AuthenticationType == "database">
import org.springframework.security.crypto.password.PasswordEncoder;
</#if>
</#if>
<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+"preference" || ClassName == "Tokenverification")>.authorization</#if>.[=IdClassName?lower_case].[=IdClass];
</#if>
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchUtils;
import [=CommonModulePackage].search.OffsetBasedPageRequest;
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.application<#else>.application.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+"preference" || ClassName == "Tokenverification")>.authorization</#if>.[=ClassName?lower_case].I[=ClassName]AppService;
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.application<#else>.application.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+"preference" || ClassName == "Tokenverification")>.authorization</#if>.[=ClassName?lower_case].dto.*;
<#assign mList = []/>
<#assign nList = []/>
<#list Relationship as relationKey,relationValue>
<#if ClassName != relationValue.eName>
<#if !(ClassName == AuthenticationTable && (relationValue.eName?lower_case == "dashboard" || relationValue.eName?lower_case == "dashboardversion" || relationValue.eName?lower_case == "report" || relationValue.eName?lower_case == "reportversion" || relationValue.eName?lower_case == "tokenverification" || relationValue.eName?lower_case == "jwtentity" || relationValue.eName == AuthenticationTable+"preference"))> 
<#if !mList?seq_contains(relationValue.eName)>
<#if !BackendExcludedEntityList?seq_contains(relationValue.eName)>
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.application<#else>.application.core</#if><#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == AuthenticationTable+"preference" || relationValue.eName == "Tokenverification")>.authorization</#if>.[=relationValue.eName?lower_case].I[=relationValue.eName]AppService;
<#assign mList = mList + [relationValue.eName]/>
</#if>
</#if>
</#if>
</#if>
<#if relationValue.relation == "OneToMany">
<#if !nList?seq_contains(relationValue.eName)>
<#if !(ClassName == AuthenticationTable && (relationValue.eName?lower_case == "dashboard" || relationValue.eName?lower_case == "dashboardversion" || relationValue.eName?lower_case == "report" || relationValue.eName?lower_case == "reportversion" || relationValue.eName?lower_case == "tokenverification" || relationValue.eName?lower_case == "jwtentity" || relationValue.eName == AuthenticationTable+"preference"))>
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.application<#else>.application.core</#if><#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == AuthenticationTable+"preference" || relationValue.eName == "Tokenverification")>.authorization</#if>.[=relationValue.eName?lower_case].dto.Find[=relationValue.eName]ByIdOutput;
<#assign nList = nList + [relationValue.eName]/>
</#if>
</#if>
</#if>
</#list>
<#if AuthenticationType != "none" && (AuthenticationType == "database" || AuthenticationType == "ldap") && (ClassName == AuthenticationTable || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
<#if AuthenticationType != "oidc">
import [=PackageName].application.core.authorization.[=AuthenticationTable?lower_case].dto.Find[=AuthenticationTable]ByIdOutput;
<#if !(AuthenticationType == "ldap" && (ClassName == AuthenticationTable || (!IsUsers && (ClassName == AuthenticationTable+"role"))))>
import [=PackageName].security.JWTAppService;
</#if>
</#if>
</#if>
<#if ClassName == AuthenticationTable + "permission" || ClassName == AuthenticationTable + "role">
<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Id;
</#if>
</#if>
import java.util.*;
import java.math.BigDecimal;
import java.math.BigInteger;
import java.time.*;
import java.net.MalformedURLException;
import [=CommonModulePackage].logging.LoggingHelper;

@RestController
@RequestMapping("/[=ApiPath]")
@RequiredArgsConstructor
public class [=ClassName]Controller {

	@Qualifier("[=ClassName?uncap_first]AppService")
	@NonNull protected final I[=ClassName]AppService _[=ClassName?uncap_first]AppService;
    <#assign pList = []/>
	<#list Relationship as relationKey,relationValue>
	<#if !pList?seq_contains(relationValue.eName)>
	<#if !BackendExcludedEntityList?seq_contains(relationValue.eName)>
    <#if ClassName != relationValue.eName && relationValue.eName !="OneToMany">
    <#if !(ClassName == AuthenticationTable && (relationValue.eName?lower_case == "dashboard" || relationValue.eName?lower_case == "dashboardversion" || relationValue.eName?lower_case == "report" || relationValue.eName?lower_case == "reportversion" || relationValue.eName?lower_case == "tokenverification" || relationValue.eName?lower_case == "jwtentity" || relationValue.eName == AuthenticationTable+"preference"))>
    @Qualifier("[=relationValue.eName?uncap_first]AppService")
	@NonNull  protected final I[=relationValue.eName]AppService  _[=relationValue.eName?uncap_first]AppService;

	<#assign pList = pList + [relationValue.eName]/>
	</#if>
	</#if>
	</#if>
    </#if>
    </#list>
	<#if AuthenticationType == "database" && ClassName == AuthenticationTable>
	@NonNull protected final PasswordEncoder pEncoder;

	</#if>
	<#if AuthenticationType != "none" && (AuthenticationType == "database" || AuthenticationType == "ldap") >
    <#if ClassName == AuthenticationTable || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+ "permission" >
	<#if !(AuthenticationType == "ldap" && (ClassName == AuthenticationTable || (!IsUsers && (ClassName == AuthenticationTable+"role"))))>
	<#if AuthenticationType != "oidc">
	@NonNull protected final JWTAppService _jwtAppService;

 	</#if>
 	</#if>
 	</#if>
    </#if>
	@NonNull protected final LoggingHelper logHelper;

	@NonNull protected final Environment env;

    <#if !((AuthenticationType == "ldap" || AuthenticationType == "oidc") && (ClassName == AuthenticationTable || (!IsUsers && (ClassName == AuthenticationTable+"role" || ClassName == "Role"))))>
	<#if AuthenticationType != "none">
    @PreAuthorize("hasAnyAuthority('[=ClassName?upper_case]ENTITY_CREATE')")
    </#if>
	@RequestMapping(method = RequestMethod.POST, <#if !FileFieldsMap?? || FileFieldsMap?size == 0>consumes = {"application/json"},</#if> produces = {"application/json"})
	public ResponseEntity<Create[=ClassName]Output> create(<#if FileFieldsMap?? && FileFieldsMap?size gt 0>@ModelAttribute <#else> @RequestBody @Valid</#if> Create[=ClassName]Input [=ClassName?uncap_first]) {
		<#if AuthenticationType != "none" &&  (AuthenticationType == "database") && ClassName == AuthenticationTable>
		<#if AuthenticationFields??>
		<#list AuthenticationFields as authKey,authValue>
        <#if authKey== "UserName">
		Find[=ClassName]By[=authValue.fieldName?cap_first]Output found[=ClassName] = _[=ClassName?uncap_first]AppService.findBy[=authValue.fieldName?cap_first]([=ClassName?uncap_first].get[=authValue.fieldName?cap_first]());

	        if (found[=ClassName] != null) {
	            logHelper.getLogger().error("There already exists a [=ClassName?uncap_first] with a [=authValue.fieldName?cap_first]='{}'", [=ClassName?uncap_first].get[=authValue.fieldName?cap_first]());
	            throw new EntityExistsException(
	                    String.format("There already exists a [=ClassName?uncap_first] with [=authValue.fieldName?cap_first] =%s", [=ClassName?uncap_first].get[=authValue.fieldName?cap_first]()));
	        }
	    </#if>
        <#if AuthenticationType == "database">
        <#if authKey == "Password">
	    [=ClassName?uncap_first].set[=authValue.fieldName?cap_first](pEncoder.encode([=ClassName?uncap_first].get[=authValue.fieldName?cap_first]()));
	    <#elseif authKey == "IsEmailConfirmed">
	    [=ClassName?uncap_first].set[=authValue.fieldName?cap_first](true);
	    </#if>
	    </#if>
	    </#list>
	    found[=ClassName] = _[=ClassName?uncap_first]AppService.findBy[=AuthenticationFields.EmailAddress.fieldName?cap_first]([=ClassName?uncap_first].get[=AuthenticationFields.EmailAddress.fieldName?cap_first]());

	        if (found[=ClassName] != null) {
	            logHelper.getLogger().error("There already exists a [=ClassName?uncap_first] with a email ='{}'", [=ClassName?uncap_first].get[=AuthenticationFields.EmailAddress.fieldName?cap_first]());
	            throw new EntityExistsException(
	                    String.format("There already exists a [=ClassName?uncap_first] with email =%s", [=ClassName?uncap_first].get[=AuthenticationFields.EmailAddress.fieldName?cap_first]()));
	        }
	    <#else>
	    Find[=ClassName]ByNameOutput found[=ClassName] = _[=ClassName?uncap_first]AppService.findByUserName([=ClassName?uncap_first].getUserName());

        if (found[=ClassName] != null) {
            logHelper.getLogger().error("There already exists a [=ClassName?uncap_first] with a UserName='{}'", [=ClassName?uncap_first].getUserName());
            throw new EntityExistsException(
                    String.format("There already exists a [=ClassName?uncap_first] with UserName =%s", [=ClassName?uncap_first].getUserName()));
        }
	    <#if AuthenticationType == "database">
	    [=ClassName?uncap_first].setPassword(pEncoder.encode([=ClassName?uncap_first].getPassword()));
	    [=ClassName?uncap_first].setIsEmailConfirmed(true);
	    </#if>
	    found[=ClassName] = _[=ClassName?uncap_first]AppService.findByEmailAddress([=ClassName?uncap_first].getEmailAddress());

	        if (found[=ClassName] != null) {
	            logHelper.getLogger().error("There already exists a [=ClassName?uncap_first] with a email ='{}'", [=ClassName?uncap_first].getEmailAddress());
	            throw new EntityExistsException(
	                    String.format("There already exists a [=ClassName?uncap_first] with email =%s", [=ClassName?uncap_first].getEmailAddress()));
	    }
        </#if>

		</#if>
		Create[=ClassName]Output output=_[=ClassName?uncap_first]AppService.create([=ClassName?uncap_first]);
		<#assign ex="false">
		<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
        <#assign i=relationValue.joinDetails?size>
        <#if ex == "false">
        <#if i==1>
	  	<#list relationValue.joinDetails as joinDetails>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
		<#if joinDetails.isJoinColumnOptional==false>
		if(output == null) {
			throw new EntityNotFoundException("No record found");
		}
		<#assign ex="true">
		</#if>
        </#if>
        </#if>
        </#list>
        <#else>
		if(output == null) {
			throw new EntityNotFoundException("No record found");
		}
		<#assign ex="true">
		</#if>
		</#if>
		</#if>
        </#if>
		</#list>
		<#if ClassName == "Rolepermission" &&  (AuthenticationType == "database" || UserOnly)>
		_[=ClassName?uncap_first]AppService.deleteUserTokens(output.getRoleId());

		</#if>
		<#if (ClassName == AuthenticationTable +"permission" || ClassName == AuthenticationTable +"role") && AuthenticationType != "oidc">
		Find[=AuthenticationTable]ByIdOutput found[=AuthenticationTable] =_[=AuthenticationTable?uncap_first]AppService.findById(<#if (AuthenticationType!="none" && !UserInput??)>output.get[=AuthenticationTable]Id()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>new [=AuthenticationTable]Id(</#if></#if><#list AuthPrimaryKeys as key,value><#if key_has_next>output.get[=AuthenticationTable][=key?cap_first](),<#else>output.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>)</#if></#if>);
		_jwtAppService.deleteAllUserTokens(found[=AuthenticationTable].get<#if AuthenticationType!= "none"><#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName">[=authValue.fieldName?cap_first]</#if></#list><#else>UserName</#if></#if>());

		</#if>
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	// ------------ Delete [=ClassName?uncap_first] ------------
	<#if AuthenticationType != "none">
	@PreAuthorize("hasAnyAuthority('[=ClassName?upper_case]ENTITY_DELETE')")
	</#if>
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE, consumes = {"application/json"})
	public void delete(@PathVariable String id) {

	<#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?lower_case] =_[=ClassName?uncap_first]AppService.parse[=ClassName]Key(id);
		if([=IdClass?lower_case] == null) {
			throw new EntityNotFoundException(String.format("Invalid id=%s", id));
		}	

		Find[=ClassName]ByIdOutput output = _[=ClassName?uncap_first]AppService.findById([=IdClass?lower_case]);
	<#else>
    <#list Fields as key,value>
    <#if value.isPrimaryKey!false>
    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float">
    	Find[=ClassName]ByIdOutput output = _[=ClassName?uncap_first]AppService.findById([=value.fieldType?cap_first].valueOf(id));
    <#elseif value.fieldType?lower_case == "string">
  		Find[=ClassName]ByIdOutput output = _[=ClassName?uncap_first]AppService.findById(id);
  	<#elseif value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal">
  		Find[=ClassName]ByIdOutput output = _[=ClassName?uncap_first]AppService.findById(new [=value.fieldType](id));	
  	<#elseif value.fieldType?lower_case == "date" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">
    	Find[=ClassName]ByIdOutput output = _[=ClassName?uncap_first]AppService.findById(SearchUtils.stringTo[=value.fieldType](id));
    <#elseif value.fieldType?lower_case == "java.sql.time">
    	Find[=ClassName]ByIdOutput output = _[=ClassName?uncap_first]AppService.findById(SearchUtils.stringToTime(id));
    </#if>
    </#if>
    </#list>
    </#if>
    	if(output == null) {
    		throw new EntityNotFoundException(String.format("There does not exist a [=ClassName?uncap_first] with a id=%s", id));
    	}	

    <#if CompositeKeyClasses?seq_contains(ClassName)>
		_[=ClassName?uncap_first]AppService.delete([=IdClass?lower_case]);
    <#else>
    <#list Fields as key,value>
    <#if value.isPrimaryKey!false>
    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float">
    	_[=ClassName?uncap_first]AppService.delete([=value.fieldType?cap_first].valueOf(id));
    <#elseif value.fieldType?lower_case == "string">
  	 	_[=ClassName?uncap_first]AppService.delete(id);
  	<#elseif value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal">
  		_[=ClassName?uncap_first]AppService.delete(new [=value.fieldType](id));	
  	<#elseif value.fieldType?lower_case == "date" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">
     	_[=ClassName?uncap_first]AppService.delete(SearchUtils.stringTo[=value.fieldType](id));
    <#elseif value.fieldType?lower_case == "java.sql.time">
   		 _[=ClassName?uncap_first]AppService.delete(SearchUtils.stringToTime(id));
    </#if>
    </#if>
    </#list>
    </#if>
    <#if ClassName == "Rolepermission" &&  (AuthenticationType == "database" || UserOnly)>

		_[=ClassName?uncap_first]AppService.deleteUserTokens(output.getRoleId());
		</#if>
		<#if (ClassName == AuthenticationTable +"permission" || ClassName == AuthenticationTable +"role") && AuthenticationType != "oidc">
		Find[=AuthenticationTable]ByIdOutput found[=AuthenticationTable] =_[=AuthenticationTable?uncap_first]AppService.findById(<#if (AuthenticationType!="none" && !UserInput??)>output.get[=AuthenticationTable]Id()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>new [=AuthenticationTable]Id(</#if></#if><#list AuthPrimaryKeys as key,value><#if key_has_next>output.get[=AuthenticationTable][=key?cap_first](),<#else>output.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>)</#if></#if>);
		_jwtAppService.deleteAllUserTokens(found[=AuthenticationTable].get<#if AuthenticationType!= "none"><#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName">[=authValue.fieldName?cap_first]</#if></#list><#else>UserName</#if></#if>());
		</#if>
    }

	<#if ClassName == AuthenticationTable>
	@RequestMapping(value = "/updateProfile", method = RequestMethod.PUT, <#if !FileFieldsMap?? || FileFieldsMap?size == 0>consumes = {"application/json"},</#if> produces = {"application/json"})
	public ResponseEntity<[=ClassName]Profile> updateProfile(@RequestBody @Valid [=ClassName]Profile [=ClassName?uncap_first]Profile) {

		[=ClassName] [=ClassName?uncap_first] = _[=ClassName?uncap_first]AppService.get[=AuthenticationTable]();
        <#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?uncap_first] = new [=IdClass](<#list PrimaryKeys as fieldName,fieldType> [=ClassName?uncap_first].get[=fieldName?cap_first]() <#sep>,</#list>);
		</#if>

        <#if AuthenticationFields??>
        Find[=ClassName]By[=AuthenticationFields.UserName.fieldName?cap_first]Output [=ClassName?uncap_first]Output;
		<#list AuthenticationFields as authKey,authValue>
        <#if authKey== "EmailAddress">
		[=ClassName?uncap_first]Output = _[=ClassName?uncap_first]AppService.findBy[=authValue.fieldName?cap_first]([=ClassName?uncap_first].get[=authValue.fieldName?cap_first]());
		if([=ClassName?uncap_first]Output != null &&
		<#list PrimaryKeys as fieldName,fieldType><#if fieldType == "String">![=ClassName?uncap_first]Output.get[=fieldName?cap_first]().equals([=ClassName?uncap_first].get[=fieldName?cap_first]())<#else>[=ClassName?uncap_first]Output.get[=fieldName?cap_first]() != [=ClassName?uncap_first].get[=fieldName?cap_first]()</#if> <#sep>&& </#list>)
		{
			logHelper.getLogger().error("There already exists a [=ClassName?uncap_first] with a email='{}'", [=ClassName?uncap_first].get[=authValue.fieldName?cap_first]());
			throw new EntityExistsException(
					String.format("There already exists a [=ClassName?uncap_first] with a email=%s", [=ClassName?uncap_first].get[=authValue.fieldName?cap_first]()));
		}
		<#elseif authKey== "UserName">
		[=ClassName?uncap_first]Output = _[=ClassName?uncap_first]AppService.findBy[=authValue.fieldName?cap_first]([=ClassName?uncap_first].get[=authValue.fieldName?cap_first]());
		if([=ClassName?uncap_first]Output != null &&
		<#list PrimaryKeys as fieldName,fieldType><#if fieldType == "String">![=ClassName?uncap_first]Output.get[=fieldName?cap_first]().equals([=ClassName?uncap_first].get[=fieldName?cap_first]())<#else>[=ClassName?uncap_first]Output.get[=fieldName?cap_first]() != [=ClassName?uncap_first].get[=fieldName?cap_first]()</#if> <#sep>&& </#list>)
		{
			logHelper.getLogger().error("There already exists a [=ClassName?uncap_first] with user name='{}'", [=ClassName?uncap_first].get[=authValue.fieldName?cap_first]());
			throw new EntityExistsException(
					String.format("There already exists a [=ClassName?uncap_first] with user name=%s", [=ClassName?uncap_first].get[=authValue.fieldName?cap_first]()));
		}
		</#if>
		</#list>
		</#if>

		Find[=ClassName]WithAllFieldsByIdOutput current[=ClassName] =  _[=ClassName?uncap_first]AppService.findWithAllFieldsById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=ClassName?uncap_first].get[=value.fieldName?cap_first]()</#if></#list></#if>);
		return new ResponseEntity<>(_[=ClassName?uncap_first]AppService.update[=ClassName]Profile(current[=ClassName],[=ClassName?uncap_first]Profile), HttpStatus.OK);
	}
	</#if>

	// ------------ Update [=ClassName?uncap_first] ------------
	<#if AuthenticationType != "none">
    @PreAuthorize("hasAnyAuthority('[=ClassName?upper_case]ENTITY_UPDATE')")
    </#if>
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<Update[=ClassName]Output> update(@PathVariable String id, <#if FileFieldsMap?? && FileFieldsMap?size gt 0>@ModelAttribute <#else> @RequestBody @Valid</#if> Update[=ClassName]Input [=ClassName?uncap_first]) {

	    <#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?lower_case] =_[=ClassName?uncap_first]AppService.parse[=ClassName]Key(id);

		if([=IdClass?lower_case] == null) {
			throw new EntityNotFoundException(String.format("Invalid id=%s", id));
		}

		<#if AuthenticationType == "database" && ClassName == AuthenticationTable>
		<#if AuthenticationFields??>
		<#list AuthenticationFields as authKey,authValue>
		<#if authKey== "UserName">
		Find[=ClassName]By[=authValue.fieldName?cap_first]Output found[=ClassName] = _[=ClassName?uncap_first]AppService.findBy[=authValue.fieldName?cap_first]([=ClassName?uncap_first].get[=authValue.fieldName?cap_first]());

	    if (found[=ClassName] != null &&
		<#list PrimaryKeys as fieldName,fieldType><#if fieldType == "String">!found[=ClassName].get[=fieldName?cap_first]().equals([=ClassName?uncap_first].get[=fieldName?cap_first]())<#else>found[=ClassName].get[=fieldName?cap_first]() != [=ClassName?uncap_first].get[=fieldName?cap_first]()</#if> <#sep>&& </#list>)
		{
	    	logHelper.getLogger().error("There already exists a [=ClassName?uncap_first] with a [=authValue.fieldName?cap_first]='{}'", [=ClassName?uncap_first].get[=authValue.fieldName?cap_first]());
	        throw new EntityExistsException(
	        	String.format("There already exists a [=ClassName?uncap_first] with [=authValue.fieldName?cap_first] =%s", [=ClassName?uncap_first].get[=authValue.fieldName?cap_first]()));
	    }
	    </#if>
	    </#list>
		found[=ClassName] = _[=ClassName?uncap_first]AppService.findBy[=AuthenticationFields.EmailAddress.fieldName?cap_first]([=ClassName?uncap_first].get[=AuthenticationFields.EmailAddress.fieldName?cap_first]());

	    if (found[=ClassName] != null &&
		<#list PrimaryKeys as fieldName,fieldType><#if fieldType == "String"> !found[=ClassName].get[=fieldName?cap_first]().equals([=ClassName?uncap_first].get[=fieldName?cap_first]())<#else>found[=ClassName].get[=fieldName?cap_first]() != [=ClassName?uncap_first].get[=fieldName?cap_first]()</#if> <#sep>&& </#list>)
		{
	    	logHelper.getLogger().error("There already exists a [=ClassName?uncap_first] with a email ='{}'", [=ClassName?uncap_first].get[=AuthenticationFields.EmailAddress.fieldName?cap_first]());
	        throw new EntityExistsException(
	        	String.format("There already exists a [=ClassName?uncap_first] with email =%s", [=ClassName?uncap_first].get[=AuthenticationFields.EmailAddress.fieldName?cap_first]()));
	    }

		Find[=ClassName]WithAllFieldsByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findWithAllFieldsById([=IdClass?lower_case]);
		 <#else>
	    Find[=ClassName]ByNameOutput found[=ClassName] = _[=ClassName?uncap_first]AppService.findByUserName([=ClassName?uncap_first].getUserName());

	    if (found[=ClassName] != null &&
		<#list PrimaryKeys as fieldName,fieldType> found[=ClassName].get[=fieldName?cap_first]() != [=ClassName?uncap_first].get[=fieldName?cap_first]() <#sep>&& </#list>)
		{
	    	logHelper.getLogger().error("There already exists a [=ClassName?uncap_first] with a userName='{}'", [=ClassName?uncap_first].getUserName());
	        throw new EntityExistsException(
	        	String.format("There already exists a [=ClassName?uncap_first] with userName =%s", [=ClassName?uncap_first].getUserName()));
	    }

	    found[=ClassName] = _[=ClassName?uncap_first]AppService.findByEmailAddress([=ClassName?uncap_first].getEmailAddress());

	    if (found[=ClassName] != null &&
		<#list PrimaryKeys as fieldName,fieldType> found[=ClassName].get[=fieldName?cap_first]() != [=ClassName?uncap_first].get[=fieldName?cap_first]() <#sep>&& </#list>)
		{
	    	logHelper.getLogger().error("There already exists a [=ClassName?uncap_first] with a email ='{}'", [=ClassName?uncap_first].getEmailAddress());
	        throw new EntityExistsException(
	        	String.format("There already exists a [=ClassName?uncap_first] with email =%s", [=ClassName?uncap_first].getEmailAddress()));
	    }

		Find[=ClassName]WithAllFieldsByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findWithAllFieldsById([=IdClass?lower_case]);

	    </#if>
		<#else>
		Find[=ClassName]ByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findById([=IdClass?lower_case]);
		</#if>
		<#else>
	    <#list Fields as key,value>
	    <#if value.isPrimaryKey!false>
	    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "float"  || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double">
	    <#if AuthenticationType == "database" && ClassName == AuthenticationTable>
	    Find[=ClassName]WithAllFieldsByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findWithAllFieldsById([=value.fieldType?cap_first].valueOf(id));
		<#else>
	    Find[=ClassName]ByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findById([=value.fieldType?cap_first].valueOf(id));
		</#if>
	    <#elseif value.fieldType?lower_case == "string">
	    <#if AuthenticationType == "database" && ClassName == AuthenticationTable>
	    Find[=ClassName]WithAllFieldsByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findWithAllFieldsById(id);
		<#else>
	    Find[=ClassName]ByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findById(id);
		</#if>
		<#elseif value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal">
	    <#if AuthenticationType == "database" && ClassName == AuthenticationTable>
	    Find[=ClassName]WithAllFieldsByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findWithAllFieldsById(new [=value.fieldType](id));
		<#else>
	    Find[=ClassName]ByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findById(new [=value.fieldType](id));
		</#if>
		<#elseif value.fieldType?lower_case == "date" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">
	    <#if AuthenticationType == "database" && ClassName == AuthenticationTable>
	    Find[=ClassName]WithAllFieldsByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findWithAllFieldsById(SearchUtils.stringTo[=value.fieldType](id));
		<#else>
	    Find[=ClassName]ByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findById(SearchUtils.stringTo[=value.fieldType](id));
		</#if>
		<#elseif value.fieldType?lower_case == "java.sql.time">
	    <#if AuthenticationType == "database" && ClassName == AuthenticationTable>
	    Find[=ClassName]WithAllFieldsByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findWithAllFieldsById(SearchUtils.stringToTime(id));
		<#else>
	    Find[=ClassName]ByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findById(SearchUtils.stringToTime(id));
		</#if>
	    </#if>
	    </#if>
	    </#list>
	    </#if>
		if(current[=ClassName] == null) {
			throw new EntityNotFoundException(String.format("Unable to update. [=ClassName] with id=%s not found.", id));
		}
		<#if (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
		<#if AuthenticationFields??>
        <#if AuthenticationType == "database">
	    [=ClassName?uncap_first].set[=AuthenticationFields.Password.fieldName?cap_first](pEncoder.encode(current[=ClassName].get[=AuthenticationFields.Password.fieldName?cap_first]()));
	    </#if>
	    if(current[=ClassName].get[=AuthenticationFields.IsActive.fieldName?cap_first]() && ![=ClassName?uncap_first].get[=AuthenticationFields.IsActive.fieldName?cap_first]()) {
           _jwtAppService.deleteAllUserTokens(current[=ClassName].get[=AuthenticationFields.UserName.fieldName?cap_first]());
        }
        <#else>
         <#if AuthenticationType == "database">
	    [=ClassName?uncap_first].setPassword(pEncoder.encode(current[=ClassName].getPassword()));
	    [=ClassName?uncap_first].setIsEmailConfirmed(current[=ClassName].getIsEmailConfirmed());
	    </#if>
	    if(current[=ClassName].getIsActive() && ![=ClassName?uncap_first].getIsActive()) {
           _jwtAppService.deleteAllUserTokens(current[=ClassName].getUserName());
        }
        </#if>
		</#if>

		[=ClassName?uncap_first].setVersiono(current[=ClassName].getVersiono());
    	<#if ClassName == "Rolepermission" &&  (AuthenticationType == "database" || UserOnly)>
		_[=ClassName?uncap_first]AppService.deleteUserTokens(rolepermissionid.getRoleId());
		</#if>
		<#if (ClassName == AuthenticationTable +"permission" || ClassName == AuthenticationTable +"role") && AuthenticationType != "oidc">
		Find[=AuthenticationTable]ByIdOutput found[=AuthenticationTable] =_[=AuthenticationTable?uncap_first]AppService.findById(<#if (AuthenticationType!="none" && !UserInput??)>current[=ClassName].get[=AuthenticationTable]Id()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>new [=AuthenticationTable]Id(</#if></#if><#list AuthPrimaryKeys as key,value><#if key_has_next>[=IdClass?lower_case].get[=AuthenticationTable][=key?cap_first](),<#else>[=IdClass?lower_case].get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>)</#if></#if>);
		_jwtAppService.deleteAllUserTokens(found[=AuthenticationTable].get<#if AuthenticationType!= "none"><#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName">[=authValue.fieldName?cap_first]</#if></#list><#else>UserName</#if></#if>());

		</#if>
		<#if CompositeKeyClasses?seq_contains(ClassName)>
		Update[=ClassName]Output output = _[=ClassName?uncap_first]AppService.update([=IdClass?lower_case],[=ClassName?uncap_first]);
	    <#else>
		<#list Fields as key,value>
	    <#if value.isPrimaryKey!false>
	    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float">
	    Update[=ClassName]Output output = _[=ClassName?uncap_first]AppService.update([=value.fieldType?cap_first].valueOf(id),[=ClassName?uncap_first]);
	    <#elseif value.fieldType?lower_case == "string">
	    Update[=ClassName]Output output = _[=ClassName?uncap_first]AppService.update(id,[=ClassName?uncap_first]);
	   	<#elseif value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal">
	    Update[=ClassName]Output output = _[=ClassName?uncap_first]AppService.update(new [=value.fieldType](id),[=ClassName?uncap_first]);
	   	<#elseif value.fieldType?lower_case == "date" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">
	  	Update[=ClassName]Output output = _[=ClassName?uncap_first]AppService.update(SearchUtils.stringTo[=value.fieldType](id),[=ClassName?uncap_first]);
	   	<#elseif value.fieldType?lower_case == "java.sql.time">
	  	Update[=ClassName]Output output = _[=ClassName?uncap_first]AppService.update(SearchUtils.stringToTime(id),[=ClassName?uncap_first]);
	   	</#if>
	    </#if>
	    </#list>
	    </#if>
	    <#assign ex="false">
		<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
        <#assign i=relationValue.joinDetails?size>
        <#if ex="false">
        <#if i==1>
	  	<#list relationValue.joinDetails as joinDetails>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
		<#if joinDetails.isJoinColumnOptional==false>
		if(output == null) {
    		throw new EntityNotFoundException("No record found");
    	}
    	<#assign ex="true">
		<#break>
		</#if>
        </#if>
        </#if>
        </#list>
        <#else>
        if(output == null) {
    		throw new EntityNotFoundException("No record found");
    	}
    	<#assign ex="true">
		<#break>
		</#if>
		</#if>
		</#if>
        </#if>
		</#list>
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
    </#if>
    
    <#if FileFieldsMap?? && FileFieldsMap?size gt 0>
	@GetMapping("/download/{id:.+}/{fieldName}")
    public ResponseEntity downloadFromDB(@PathVariable String id, @PathVariable String fieldName) {
    <#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?lower_case] =_[=ClassName?uncap_first]AppService.parse[=ClassName]Key(id);
		if([=IdClass?lower_case] == null) {
			throw new EntityNotFoundException(String.format("Invalid id=%s", id));
    }
		byte[] output = _[=ClassName?uncap_first]AppService.downloadFile([=IdClass?lower_case],fieldName);
	<#else>
    <#list Fields as key,value>
    <#if value.isPrimaryKey!false>
    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean">
    	byte[] output = _[=ClassName?uncap_first]AppService.downloadFile([=value.fieldType?cap_first].valueOf(id),fieldName);
    <#elseif value.fieldType?lower_case == "string">
  		byte[] output = _[=ClassName?uncap_first]AppService.downloadFile(id,fieldName);
  	<#elseif value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal">
  		byte[] output = _[=ClassName?uncap_first]AppService.downloadFile(new [=value.fieldType](id),fieldName);
    <#elseif value.fieldType?lower_case == "date" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">
  		byte[] output = _[=ClassName?uncap_first]AppService.downloadFile(SearchUtils.stringTo[=value.fieldType](id),fieldName);
    <#elseif value.fieldType?lower_case == "java.sql.time">
  		byte[] output = _[=ClassName?uncap_first]AppService.downloadFile(SearchUtils.stringToTime(id),fieldName);
    </#if>
    </#if>
    </#list>
    </#if>
    	if(output == null) {
    		throw new EntityNotFoundException("Not found");
    	}
    	
      return ResponseEntity.ok()
              .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + fieldName + "\"")
            .header(HttpHeaders.ACCESS_CONTROL_EXPOSE_HEADERS, HttpHeaders.CONTENT_DISPOSITION)
              .body(output);
    }
	</#if>
    <#if AuthenticationType != "none" && ClassName == AuthenticationTable>
	@RequestMapping(value = "/getProfile",method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<[=ClassName]Profile> getProfile() {

		[=ClassName] [=ClassName?uncap_first] = _[=ClassName?uncap_first]AppService.get[=AuthenticationTable]();
		<#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?uncap_first] = new [=IdClass](<#list PrimaryKeys as fieldName,fieldType> [=ClassName?uncap_first].get[=fieldName?cap_first]() <#sep>,</#list>);
		</#if>

		Find[=ClassName]ByIdOutput current[=ClassName] = _[=ClassName?uncap_first]AppService.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else><#list PrimaryKeys as fieldName,fieldType>[=ClassName?uncap_first].get[=fieldName?cap_first]()</#list></#if>);
		return new ResponseEntity<>(_[=ClassName?uncap_first]AppService.getProfile(current[=ClassName]), HttpStatus.OK);
	}

    @RequestMapping(value = "/updateTheme", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<HashMap<String,String>> updateTheme(@RequestParam @Valid String theme) {

		[=ClassName] [=ClassName?uncap_first] = _[=ClassName?uncap_first]AppService.get[=AuthenticationTable]();
		_[=ClassName?uncap_first]AppService.updateTheme([=ClassName?uncap_first], theme);

		String msg = "Theme updated successfully !";
		HashMap resultMap = new HashMap<String,String>();
		resultMap.put("message", msg);
		return new ResponseEntity<>(resultMap, HttpStatus.OK);
	}

	@RequestMapping(value = "/updateLanguage", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<HashMap<String,String>> updateLanguage(@RequestParam @Valid String language) {

		[=ClassName] [=ClassName?uncap_first] = _[=ClassName?uncap_first]AppService.get[=AuthenticationTable]();
		_[=ClassName?uncap_first]AppService.updateLanguage([=ClassName?uncap_first], language);

		String msg = "Language updated successfully !";
		HashMap resultMap = new HashMap<String,String>();
		resultMap.put("message", msg);
		return new ResponseEntity<>(resultMap, HttpStatus.OK);
	}
	</#if>

    <#if AuthenticationType != "none">
    @PreAuthorize("hasAnyAuthority('[=ClassName?upper_case]ENTITY_READ')")
    </#if>
	@RequestMapping(value = "/{id}", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<Find[=ClassName]ByIdOutput> findById(@PathVariable String id) {

    <#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?lower_case] =_[=ClassName?uncap_first]AppService.parse[=ClassName]Key(id);
		if([=IdClass?lower_case] == null) {
			throw new EntityNotFoundException(String.format("Invalid id=%s", id));
		}	

		Find[=ClassName]ByIdOutput output = _[=ClassName?uncap_first]AppService.findById([=IdClass?lower_case]);
	<#else>
    <#list Fields as key,value>
    <#if value.isPrimaryKey!false>
    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean">
    	Find[=ClassName]ByIdOutput output = _[=ClassName?uncap_first]AppService.findById([=value.fieldType?cap_first].valueOf(id));
    <#elseif value.fieldType?lower_case == "string">
  		Find[=ClassName]ByIdOutput output = _[=ClassName?uncap_first]AppService.findById(id);
  	<#elseif value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal">
  		Find[=ClassName]ByIdOutput output = _[=ClassName?uncap_first]AppService.findById(new [=value.fieldType](id));	
    <#elseif value.fieldType?lower_case == "date" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">
  		Find[=ClassName]ByIdOutput output = _[=ClassName?uncap_first]AppService.findById(SearchUtils.stringTo[=value.fieldType](id));
    <#elseif value.fieldType?lower_case == "java.sql.time">
  		Find[=ClassName]ByIdOutput output = _[=ClassName?uncap_first]AppService.findById(SearchUtils.stringToTime(id));
    </#if>
    </#if>
    </#list>
    </#if>
        if(output == null) {
    		throw new EntityNotFoundException("Not found");
    	}
    	
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
    <#if AuthenticationType != "none">
    @PreAuthorize("hasAnyAuthority('[=ClassName?upper_case]ENTITY_READ')")
    </#if>
	@RequestMapping(method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<Find[=ClassName]ByIdOutput>> find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws EntityNotFoundException, MalformedURLException {

		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		<#if SortFields?? && SortFields[ClassName]??>
		if(sort == null || sort.isEmpty()) {
			sort = Sort.by(Sort.Direction.ASC, "[=SortFields[ClassName]]");
		}
		
		</#if>
		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);

		return new ResponseEntity<>(_[=ClassName?uncap_first]AppService.find(searchCriteria,Pageable), HttpStatus.OK);
	}
	
    <#assign vList = []/>
	<#list Relationship as relationKey,relationValue>
	<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == "JwtEntity" || relationValue.eName == AuthenticationTable+"preference"))>
	<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
    <#if AuthenticationType != "none">
    @PreAuthorize("hasAnyAuthority('[=ClassName?upper_case]ENTITY_READ')")
    </#if>
	@RequestMapping(value = "/{id}/[=relationValue.fName?uncap_first]", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<Get[=relationValue.eName]Output> get[=relationValue.fName?cap_first](@PathVariable String id) {
	<#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?lower_case] =_[=ClassName?uncap_first]AppService.parse[=ClassName]Key(id);
		if([=IdClass?lower_case] == null) {
			throw new EntityNotFoundException(String.format("Invalid id=%s",id));
		}

		Get[=relationValue.eName]Output output= _[=ClassName?uncap_first]AppService.get[=relationValue.fName?cap_first]([=IdClass?lower_case]);
	<#else>
	<#list Fields as key,value>
    <#if value.isPrimaryKey>
    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean">
    	Get[=relationValue.eName]Output output= _[=ClassName?uncap_first]AppService.get[=relationValue.fName?cap_first]([=value.fieldType?cap_first].valueOf(id));
    <#elseif value.fieldType?lower_case == "string">
   	    Get[=relationValue.eName]Output output= _[=ClassName?uncap_first]AppService.get[=relationValue.fName?cap_first](id);
    <#elseif value.fieldType?lower_case == "biginteger" || value.fieldType?lower_case == "bigdecimal">
   	    Get[=relationValue.eName]Output output= _[=ClassName?uncap_first]AppService.get[=relationValue.fName?cap_first](new [=value.fieldType](id));
    <#elseif value.fieldType?lower_case == "date" || value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">
   	    Get[=relationValue.eName]Output output= _[=ClassName?uncap_first]AppService.get[=relationValue.fName?cap_first](SearchUtils.stringTo[=value.fieldType](id));
    <#elseif value.fieldType?lower_case == "java.sql.time">
   	    Get[=relationValue.eName]Output output= _[=ClassName?uncap_first]AppService.get[=relationValue.fName?cap_first](SearchUtils.stringToTime(id));
    </#if>
    </#if>
    </#list>
    </#if>
		if(output ==null) {
			throw new EntityNotFoundException("Not found");
	    }		

		return new ResponseEntity<>(output, HttpStatus.OK);
	}
    <#elseif relationValue.relation == "OneToMany">
    <#if !BackendExcludedEntityList?seq_contains(relationValue.eName)>
    <#if !vList?seq_contains(relationValue.fName)>
    <#if AuthenticationType != "none">
    @PreAuthorize("hasAnyAuthority('[=ClassName?upper_case]ENTITY_READ')")
    </#if>
	@RequestMapping(value = "/{id}/[=relationValue.fName?uncap_first]", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<Find[=relationValue.eName]ByIdOutput>> get[=relationValue.fName?cap_first](@PathVariable String id, @RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws EntityNotFoundException, MalformedURLException {
   		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		<#if SortFields?? && SortFields[relationValue.eName]??>
		if(sort == null || sort.isEmpty()) {
			sort = Sort.by(Sort.Direction.ASC, "[=SortFields[relationValue.eName]]");
		}
		
		</#if>
		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);

		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
		Map<String,String> joinColDetails=_[=ClassName?uncap_first]AppService.parse[=relationValue.fName?cap_first]JoinColumn(id);
		if(joinColDetails == null) {
			throw new EntityNotFoundException("Invalid join column");
		}

		searchCriteria.setJoinColumns(joinColDetails);

    	List<Find[=relationValue.eName]ByIdOutput> output = _[=relationValue.eName?uncap_first]AppService.find(searchCriteria,pageable);
    	
    	if(output == null) {
			throw new EntityNotFoundException("Not found");
		}
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
	<#assign vList = vList + [relationValue.fName]/>
	</#if>
    </#if>
    </#if>
    </#if>
    </#list>
}

