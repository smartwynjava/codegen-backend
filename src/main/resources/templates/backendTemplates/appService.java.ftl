package [=PackageName]<#if ClassName == "File">.addons.docmgmt.application<#else>.application.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case];

import lombok.NonNull;
import lombok.RequiredArgsConstructor;
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.application<#else>.application.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+"preference" || ClassName == "Tokenverification")>.authorization</#if>.[=ClassName?lower_case].dto.*;
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+"preference" || ClassName == "Tokenverification")>.authorization</#if>.[=ClassName?lower_case].I[=ClassName]Repository;
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+"preference" || ClassName == "Tokenverification")>.authorization</#if>.[=ClassName?lower_case].Q[=EntityClassName];
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+"preference" || ClassName == "Tokenverification")>.authorization</#if>.[=ClassName?lower_case].[=EntityClassName];
<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+"preference" || ClassName == "Tokenverification")>.authorization</#if>.[=IdClassName?lower_case].[=IdClass];
</#if>
<#assign vList = []/>
<#assign xList = []/>
<#list Relationship as relationKey,relationValue>
<#if relationValue.relation == "OneToOne" || relationValue.relation == "ManyToOne">
<#if !vList?seq_contains(relationValue.eName)>
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == AuthenticationTable+"preference" || relationValue.eName == "Tokenverification")>.authorization</#if>.[=relationValue.eName?lower_case].I[=relationValue.eName]Repository;
<#assign vList = vList + [relationValue.eName]/>
</#if>
</#if>
<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
<#if !xList?seq_contains(relationValue.eName)>
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable+"preference")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName];
<#if CompositeKeyClasses?seq_contains(relationValue.eName) && relationValue.relation != "OneToOne" >
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == AuthenticationTable+"preference" || relationValue.eName == "Tokenverification")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName]Id;
</#if>
<#assign xList = xList + [relationValue.eName]/>
</#if>
</#if>
</#list>
<#if ProcessManagement && (ClassName == AuthenticationTable || ClassName == AuthenticationTable + "permission" || ClassName == AuthenticationTable + "role")>
import [=PackageName].domain.processmanagement.users.ActIdUserEntity;
import [=PackageName].application.processmanagement.ActIdUserMapper;
import [=PackageName].application.processmanagement.FlowableIdentityService;
</#if>
<#if ClassName == "Rolepermission" && (AuthenticationType == "database" || AuthenticationType == "ldap")>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleRepository;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]role.[=AuthenticationTable]role;
<#if AuthenticationType != "oidc">
import [=PackageName].security.JWTAppService;
</#if>
</#if>

<#if AuthenticationType != "none" && ClassName == AuthenticationTable>
<#if ReportingModule>
<#if IncludeSharing>
import [=PackageName].addons.reporting.domain.dashboarduser.*;
import [=PackageName].addons.reporting.domain.reportuser.*;
</#if>
import [=PackageName].addons.reporting.domain.dashboardversion.*;
import [=PackageName].addons.reporting.domain.dashboardversionreport.*;
import [=PackageName].addons.reporting.domain.reportversion.*;
</#if>
</#if>
<#if AuthenticationType != "none" && (AuthenticationType == "database" || AuthenticationType == "ldap") && ClassName == AuthenticationTable>
import [=PackageName].security.SecurityUtils; 
</#if>
<#if FileFieldsMap?? && FileFieldsMap?size gt 0>
import org.apache.commons.beanutils.PropertyUtils;
import javax.persistence.EntityNotFoundException;
import java.lang.reflect.InvocationTargetException;
</#if>

import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.data.domain.Page; 
import org.springframework.data.domain.Pageable; 
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.math.NumberUtils;
import [=CommonModulePackage].search.*;
import [=CommonModulePackage].logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;
import java.net.MalformedURLException;
import java.math.BigDecimal;
import java.math.BigInteger;
import java.time.*;
import java.util.*;
import javax.persistence.EntityNotFoundException;

@Service("[=ClassName?uncap_first]AppService")
@RequiredArgsConstructor
public class [=ClassName]AppService implements I[=ClassName]AppService {
	<#if ClassName == "Rolepermission" && (AuthenticationType == "database" || (UserOnly && AuthenticationType == "ldap"))>
	@NonNull protected final JWTAppService _jwtAppService;
	
	@Qualifier("[=AuthenticationTable?uncap_first]roleRepository")
	@NonNull protected final I[=AuthenticationTable]roleRepository _[=AuthenticationTable?uncap_first]roleRepository;
    </#if>
    
	<#if AuthenticationType != "none" && ClassName == AuthenticationTable>
	<#if ReportingModule>
	<#if IncludeSharing>
	@NonNull protected final IDashboarduserRepository _dashboarduserRepository;

	@NonNull protected final IReportuserRepository _reportuserRepository;

	</#if>
	@Qualifier("dashboardversionRepository")
	@NonNull protected final IDashboardversionRepository _dashboardversionRepository;

	@Qualifier("reportversionRepository")
	@NonNull protected final IReportversionRepository _reportversionRepository;

	@Qualifier("dashboardversionreportRepository")
	@NonNull protected final IDashboardversionreportRepository _reportDashboardRepository;

	</#if>
    </#if>
	<#if (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
	public static final long PASSWORD_TOKEN_EXPIRATION_TIME = 3_600_000; // 1 hour

    </#if>
	@Qualifier("[=ClassName?uncap_first]Repository")
	@NonNull protected final I[=ClassName]Repository _[=ClassName?uncap_first]Repository;

	<#if AuthenticationType != "none"  && ClassName == AuthenticationTable>
 	<#if ProcessManagement>
	@NonNull protected final ActIdUserMapper actIdUserMapper;

	@NonNull protected final FlowableIdentityService idmIdentityService;

    </#if>
	</#if>
	
    <#assign mList = []/>
	<#list Relationship as relationKey,relationValue>
	<#if !mList?seq_contains(relationValue.eName)>
    <#if ClassName != relationValue.eName && relationValue.relation !="OneToMany">
    @Qualifier("[=relationValue.eName?uncap_first]Repository")
	@NonNull protected final I[=relationValue.eName]Repository _[=relationValue.eName?uncap_first]Repository;

	<#assign mList = mList + [relationValue.eName]/>
    </#if>
    </#if>
    </#list>
	@Qualifier("I[=ClassName]MapperImpl")
	@NonNull protected final I[=ClassName]Mapper mapper;

	@NonNull protected final LoggingHelper logHelper;

    @Transactional(propagation = Propagation.REQUIRED)
	public Create[=ClassName]Output create(Create[=ClassName]Input input) {

		[=EntityClassName] [=ClassName?uncap_first] = mapper.create[=ClassName]InputTo[=EntityClassName](input);
		<#assign oList = [] />
		<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
		<#if !oList?seq_contains(relationValue.eName)>
		[=relationValue.eName] found[=relationValue.eName] = null;
		<#assign oList = oList + [relationValue.eName]/>
		</#if>
		</#if>
		</#if>
		</#list>
		<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
        <#assign i=relationValue.joinDetails?size> 
        <#if !CompositeKeyClasses?seq_contains(relationValue.eName)>
	  	<#list relationValue.joinDetails as joinDetails>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn??>
	  	if(input.get[=joinDetails.joinColumn?cap_first]()!=null) {
	  	    <#if joinDetails.referenceColumnType?? && joinDetails.referenceColumnType != joinDetails.joinColumnType>
	  	    <#if joinDetails.referenceColumnType == "String">
	  	    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](input.get[=joinDetails.joinColumn?cap_first]()).orElse(null);
		    <#elseif joinDetails.referenceColumnType == "BigInteger" || joinDetails.referenceColumnType == "BigDecimal">
		    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](new [=joinDetails.referenceColumnType](input.get[=joinDetails.joinColumn?cap_first]().toString())).orElse(null);
		    <#elseif joinDetails.referenceColumnType == "Integer">
		    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](Integer.parseInt(input.get[=joinDetails.joinColumn?cap_first]().toString())).orElse(null);
		    <#elseif joinDetails.referenceColumnType == "Date">
		    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](SearchUtils.stringToDate(input.get[=joinDetails.joinColumn?cap_first]().toString())).orElse(null);
		    <#elseif joinDetails.referenceColumnType == "java.sql.Time">
		    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](SearchUtils.stringToTime(input.get[=joinDetails.joinColumn?cap_first]().toString())).orElse(null);
		    <#elseif joinDetails.referenceColumnType == "LocalDate" || joinDetails.referenceColumnType == "LocalDateTime" || joinDetails.referenceColumnType == "LocalTime" || joinDetails.referenceColumnType == "OffsetTime" || joinDetails.referenceColumnType == "OffsetDateTime">
		    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](SearchUtils.stringTo[=joinDetails.referenceColumnType?cap_first](input.get[=joinDetails.joinColumn?cap_first]().toString())).orElse(null);
		    <#elseif joinDetails.referenceColumnType == "Double" || joinDetails.referenceColumnType == "Short" || joinDetails.referenceColumnType == "Long" || joinDetails.referenceColumnType == "Float">
		    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first]([=joinDetails.referenceColumnType?cap_first].parse[=joinDetails.referenceColumnType?cap_first](input.get[=joinDetails.joinColumn?cap_first]().toString())).orElse(null);
		    </#if>
			<#else>
			found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](input.get[=joinDetails.joinColumn?cap_first]()).orElse(null);
			</#if>
			
			<#if !(ClassName == "Rolepermission" || ClassName == AuthenticationTable + "role" || ClassName == AuthenticationTable + "permission")>
			if(found[=relationValue.eName]!=null) {
				<#if relationValue.relation == "ManyToOne">
				found[=relationValue.eName].add[=joinDetails.joinColSetFieldName?cap_first]([=ClassName?uncap_first]);
				<#elseif relationValue.relation == "OneToOne">
				found[=relationValue.eName].set[=joinDetails.joinColSetFieldName?cap_first]([=ClassName?uncap_first]);
				</#if>
				<#-- //[=ClassName?uncap_first].set[=relationValue.eName](found[=relationValue.eName]); -->
			}
			<#if joinDetails.isJoinColumnOptional==false>
			else {
				return null;
			}
			</#if>
			</#if>
		}
		<#if joinDetails.isJoinColumnOptional==false>
		else {
			return null;
		}
		</#if>
        </#if>
        </#if>
        </#list>
        <#else>
        <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">if(<#list relationValue.joinDetails as joinDetails><#assign methodName=joinDetails.methodName><#if joinDetails_has_next>input.get[=joinDetails.joinColumn?cap_first]()!=null &&<#else> input.get[=joinDetails.joinColumn?cap_first]()!=null</#if></#list>) {
         found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=methodName?cap_first](new [=relationValue.eName]Id(<#list relationValue.joinDetails as joinDetails><#if joinDetails.referenceColumnType?? && joinDetails.referenceColumnType != joinDetails.joinColumnType><#if joinDetails.referenceColumnType == "String">input.get[=joinDetails.joinColumn?cap_first]()<#elseif joinDetails.referenceColumnType == "Integer">Integer.parseInt(input.get[=joinDetails.joinColumn?cap_first]().toString())<#elseif joinDetails.referenceColumnType == "Date" || joinDetails.referenceColumnType == "LocalDate" || joinDetails.referenceColumnType == "LocalDateTime" || joinDetails.referenceColumnType == "LocalTime" || joinDetails.referenceColumnType == "OffsetTime" || joinDetails.referenceColumnType == "OffsetDateTime">SearchUtils.stringTo[=joinDetails.referenceColumnType](input.get[=joinDetails.joinColumn?cap_first]().toString())<#elseif joinDetails.referenceColumnType == "java.sql.Time">SearchUtils.stringToTime(input.get[=joinDetails.joinColumn?cap_first]().toString())<#elseif joinDetails.referenceColumnType == "BigInteger" || joinDetails.referenceColumnType == "BigDecimal">new [=joinDetails.referenceColumnType](input.get[=joinDetails.joinColumn?cap_first]().toString())<#elseif joinDetails.referenceColumnType == "Double" || joinDetails.referenceColumnType == "Short" || joinDetails.referenceColumnType == "Long" || joinDetails.referenceColumnType == "Float">[=joinDetails.referenceColumnType?cap_first].parse[=joinDetails.referenceColumnType?cap_first](input.get[=joinDetails.joinColumn?cap_first]().toString())</#if><#else>input.get[=joinDetails.joinColumn?cap_first]()</#if><#sep>, </#list>)).orElse(null); 
		</#if>
	    <#if !(ClassName == "Rolepermission" || ClassName == AuthenticationTable + "role" || ClassName == AuthenticationTable + "permission")>
		<#list relationValue.joinDetails as joinDetails>
        <#if joinDetails.joinColumn??>
		if(found[=relationValue.eName]!=null) {
			<#if relationValue.relation == "ManyToOne">
			found[=relationValue.eName].add[=joinDetails.joinColSetFieldName?cap_first]([=ClassName?uncap_first]);
			<#elseif relationValue.relation == "OneToOne">
			found[=relationValue.eName].set[=joinDetails.joinColSetFieldName?cap_first]([=ClassName?uncap_first]);
			</#if>
			<#-- //[=ClassName?uncap_first].set[=relationValue.eName](found[=relationValue.eName]); -->
		}
		else {
			return null;
		}
		<#break>
		</#if>
		</#list>
		</#if>
		}
		else {
			return null;
		}
		</#if>
		</#if>
        </#if>
		</#list>
		<#if (ClassName == "Rolepermission")> 
		
		if(foundPermission != null && foundRole != null) {
			if(!checkIfPermissionAlreadyAssigned(foundRole, foundPermission))
			{
				rolepermission.setPermission(foundPermission);
				rolepermission.setRole(foundRole);
			}
		}
		else {
		return null;
		}

		<#elseif ClassName == AuthenticationTable + "permission">
		if(found[=AuthenticationTable] != null || foundPermission != null)
		{			
			if(!checkIfPermissionAlreadyAssigned(found[=AuthenticationTable], foundPermission))
			{
				foundPermission.add[=AuthenticationTable?cap_first]permissions([=AuthenticationTable?uncap_first]permission);
				found[=AuthenticationTable].add[=AuthenticationTable?cap_first]permissions([=AuthenticationTable?uncap_first]permission);
			<#--	
			//	[=AuthenticationTable?uncap_first]permission.setPermission(foundPermission);
			//	[=AuthenticationTable?uncap_first]permission.set[=AuthenticationTable](found[=AuthenticationTable]); -->
			}		
		}
		else {
			return null;
		}
		<#elseif  ClassName == AuthenticationTable + "role">
		if(found[=AuthenticationTable] != null || foundRole != null)
		{			
			if(!checkIfRoleAlreadyAssigned(found[=AuthenticationTable], foundRole))
			{
				foundRole.add[=AuthenticationTable?cap_first]roles([=AuthenticationTable?uncap_first]role);
				found[=AuthenticationTable].add[=AuthenticationTable?cap_first]roles([=AuthenticationTable?uncap_first]role);
		<#--		
			//	[=AuthenticationTable?uncap_first]role.setRole(foundRole);
			//	[=AuthenticationTable?uncap_first]role.set[=AuthenticationTable](found[=AuthenticationTable]); -->
			}
		 }
		 else {
		 	return null;
		 }
		</#if>

		[=EntityClassName] created[=ClassName] = _[=ClassName?uncap_first]Repository.save([=ClassName?uncap_first]);
		<#if AuthenticationType != "none" && ClassName == AuthenticationTable>
		[=ClassName]preference [=ClassName?uncap_first]Preference = createDefault[=ClassName]Preference(created[=ClassName]);
 		<#if ProcessManagement>
 		
 		//Map and create flowable user
 		ActIdUserEntity actIdUser = actIdUserMapper.createUsersEntityToActIdUserEntity(created[=ClassName]);
 		idmIdentityService.createUser(created[=ClassName], actIdUser);
 	    </#if>
	 	</#if>
        <#if ClassName == AuthenticationTable + "permission">
        Create[=AuthenticationTable]permissionOutput output = mapper.[=EntityClassName?uncap_first]ToCreate[=ClassName]Output(created[=ClassName]);

		output.setRevoked(input.getRevoked());
		return output;
        <#else>
		return mapper.[=EntityClassName?uncap_first]ToCreate[=ClassName]Output(created[=ClassName]<#if AuthenticationType != "none" && ClassName == AuthenticationTable>,[=ClassName?uncap_first]Preference</#if>);
        </#if>
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public Update[=ClassName]Output update(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=IdClass?uncap_first]</#if>, Update[=ClassName]Input input) {

		[=EntityClassName] existing = _[=ClassName?uncap_first]Repository.findById([=IdClass?uncap_first]).orElseThrow(() -> new EntityNotFoundException("[=ClassName] not found"));

		[=EntityClassName] [=ClassName?uncap_first] = mapper.update[=ClassName]InputTo[=EntityClassName](input);
		<#assign opList  = [] />
		<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "OneToMany">
		<#if !opList?seq_contains(relationValue.eName)>
		[=ClassName?uncap_first].set[=relationValue.fName?cap_first]Set(existing.get[=relationValue.fName?cap_first]Set());
		<#assign opList = opList + [relationValue.eName]/>
		</#if>
		</#if>
		</#list>
		<#assign osList  = [] />
		<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
		<#if !osList?seq_contains(relationValue.eName)>
		[=relationValue.eName] found[=relationValue.eName] = null;
		<#assign osList = osList + [relationValue.eName]/>
		</#if>
		</#if>
		</#if>
		</#list>
		<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
		<#if relationValue.isParent==false>
        <#assign i=relationValue.joinDetails?size> 
        <#if !CompositeKeyClasses?seq_contains(relationValue.eName)>
	  	<#list relationValue.joinDetails as joinDetails>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn?? >
        
	  	if(input.get[=joinDetails.joinColumn?cap_first]()!=null) { 
			<#if joinDetails.referenceColumnType?? && joinDetails.referenceColumnType != joinDetails.joinColumnType>
	  	    <#if joinDetails.referenceColumnType == "String">
	  	    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](input.get[=joinDetails.joinColumn?cap_first]()).orElse(null);
		    <#elseif joinDetails.referenceColumnType == "BigInteger" || joinDetails.referenceColumnType == "BigDecimal">
		    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](new [=joinDetails.referenceColumnType](input.get[=joinDetails.joinColumn?cap_first]().toString())).orElse(null);
		    <#elseif joinDetails.referenceColumnType == "Integer">
		    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](Integer.parseInt(input.get[=joinDetails.joinColumn?cap_first]().toString())).orElse(null);
		    <#elseif joinDetails.referenceColumnType == "Date">
		    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](SearchUtils.stringToDate(input.get[=joinDetails.joinColumn?cap_first]().toString())).orElse(null);
		    <#elseif joinDetails.referenceColumnType == "java.sql.Time">
		    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](SearchUtils.stringToTime(input.get[=joinDetails.joinColumn?cap_first]().toString())).orElse(null);
		    <#elseif joinDetails.referenceColumnType == "LocalDate" || joinDetails.referenceColumnType == "LocalDateTime" || joinDetails.referenceColumnType == "LocalTime" || joinDetails.referenceColumnType == "OffsetTime" || joinDetails.referenceColumnType == "OffsetDateTime">
		    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](SearchUtils.stringTo[=joinDetails.referenceColumnType?cap_first](input.get[=joinDetails.joinColumn?cap_first]().toString())).orElse(null);
		    <#elseif joinDetails.referenceColumnType == "Double" || joinDetails.referenceColumnType == "Short" || joinDetails.referenceColumnType == "Long" || joinDetails.referenceColumnType == "Float">
		    found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first]([=joinDetails.referenceColumnType?cap_first].parse[=joinDetails.referenceColumnType?cap_first](input.get[=joinDetails.joinColumn?cap_first]().toString())).orElse(null);
		    </#if>
			<#else>
			found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](input.get[=joinDetails.joinColumn?cap_first]()).orElse(null);
			</#if>
			<#if !(ClassName == "Rolepermission" || ClassName == AuthenticationTable + "role" || ClassName == AuthenticationTable + "permission")>
		
			if(found[=relationValue.eName]!=null) {
				<#if relationValue.relation == "ManyToOne">
				found[=relationValue.eName].add[=joinDetails.joinColSetFieldName?cap_first]([=ClassName?uncap_first]);
				<#elseif relationValue.relation == "OneToOne">
				found[=relationValue.eName].set[=joinDetails.joinColSetFieldName?cap_first]([=ClassName?uncap_first]);
				</#if>
			<#--//	[=ClassName?uncap_first].set[=relationValue.eName](found[=relationValue.eName]); -->
			}
		<#if joinDetails.isJoinColumnOptional==false>
			else {
				return null;
			}
		</#if>
		</#if>
		}
		<#if joinDetails.isJoinColumnOptional==false>
		else {
			return null;
		}
		</#if>
        </#if>
        </#if>
        </#list>
        <#else>
        <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">if(<#list relationValue.joinDetails as joinDetails><#assign methodName=joinDetails.methodName><#if joinDetails_has_next>input.get[=joinDetails.joinColumn?cap_first]()!=null &&<#else> input.get[=joinDetails.joinColumn?cap_first]()!=null</#if></#list>) {
         found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=methodName?cap_first](new [=relationValue.eName]Id(<#list relationValue.joinDetails as joinDetails><#if joinDetails.referenceColumnType?? && joinDetails.referenceColumnType != joinDetails.joinColumnType><#if joinDetails.referenceColumnType == "String">input.get[=joinDetails.joinColumn?cap_first]()<#elseif joinDetails.referenceColumnType == "Integer">Integer.parseInt(input.get[=joinDetails.joinColumn?cap_first]().toString())<#elseif joinDetails.referenceColumnType == "Date" || joinDetails.referenceColumnType == "LocalDate" || joinDetails.referenceColumnType == "LocalDateTime" || joinDetails.referenceColumnType == "LocalTime" || joinDetails.referenceColumnType == "OffsetTime" || joinDetails.referenceColumnType == "OffsetDateTime">SearchUtils.stringTo[=joinDetails.referenceColumnType](input.get[=joinDetails.joinColumn?cap_first]().toString())<#elseif joinDetails.referenceColumnType == "java.sql.Time">SearchUtils.stringToTime(input.get[=joinDetails.joinColumn?cap_first]().toString())<#elseif joinDetails.referenceColumnType == "BigInteger" || joinDetails.referenceColumnType == "BigDecimal">new [=joinDetails.referenceColumnType](input.get[=joinDetails.joinColumn?cap_first]().toString())<#elseif joinDetails.referenceColumnType == "Double" || joinDetails.referenceColumnType == "Short" || joinDetails.referenceColumnType == "Long" || joinDetails.referenceColumnType == "Float">[=joinDetails.referenceColumnType?cap_first].parse[=joinDetails.referenceColumnType?cap_first](input.get[=joinDetails.joinColumn?cap_first]().toString())</#if><#else>input.get[=joinDetails.joinColumn?cap_first]()</#if><#sep>, </#list>)).orElse(null); 
		</#if>
	    <#-- 
        <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">if(<#list relationValue.joinDetails as joinDetails><#if joinDetails_has_next>input.get[=joinDetails.joinColumn?cap_first]()!=null &&<#else> input.get[=joinDetails.joinColumn?cap_first]()!=null</#if></#list>) {
        found[=relationValue.eName] = _[=relationValue.eName?uncap_first]Repository.findBy[=joinDetails.methodName?cap_first](new [=relationValue.eName]Id(<#list relationValue.joinDetails as joinDetails><#if joinDetails.referenceColumnType?? && joinDetails.referenceColumnType != joinDetails.joinColumnType><#if joinDetails.referenceColumnType == "String">input.get[=joinDetails.joinColumn?cap_first]()<#elseif joinDetails.referenceColumnType == "Integer">Integer.parseInt(input.get[=joinDetails.joinColumn?cap_first]().toString())<#elseif joinDetails.referenceColumnType == "Date" || joinDetails.referenceColumnType == "LocalDate" || joinDetails.referenceColumnType == "LocalDateTime" || joinDetails.referenceColumnType == "LocalTime" || joinDetails.referenceColumnType == "OffsetTime" || joinDetails.referenceColumnType == "OffsetDateTime">SearchUtils.stringTo[=joinDetails.referenceColumnType](input.get[=joinDetails.joinColumn?cap_first]().toString())<#elseif joinDetails.referenceColumnType == "java.sql.Time">SearchUtils.stringToTime(input.get[=joinDetails.joinColumn?cap_first]().toString())<#elseif joinDetails.referenceColumnType == "BigDecimal" || joinDetails.referenceColumnType == "BigInteger">new [=joinDetails.referenceColumnType](input.get[=joinDetails.joinColumn?cap_first]().toString())<#elseif joinDetails.referenceColumnType == "Double" || joinDetails.referenceColumnType == "Short" || joinDetails.referenceColumnType == "Long" || joinDetails.referenceColumnType == "Float">[=joinDetails.referenceColumnType?cap_first].parse[=joinDetails.referenceColumnType?cap_first](input.get[=joinDetails.joinColumn?cap_first]().toString())</#if><#else>input.get[=joinDetails.joinColumn?cap_first]()</#if><#sep>, </#list>)).orElse(null); 
        </#if> -->
        <#if !(ClassName == "Rolepermission" || ClassName == AuthenticationTable + "role" || ClassName == AuthenticationTable + "permission")>
		<#list relationValue.joinDetails as joinDetails>
        <#if joinDetails.joinColumn??>
		if(found[=relationValue.eName]!=null) {
			<#if relationValue.relation == "ManyToOne">
			found[=relationValue.eName].add[=joinDetails.joinColSetFieldName?cap_first]([=ClassName?uncap_first]);
			<#elseif relationValue.relation == "OneToOne">
			found[=relationValue.eName].set[=joinDetails.joinColSetFieldName?cap_first]([=ClassName?uncap_first]);
			</#if>
			<#-- //[=ClassName?uncap_first].set[=relationValue.eName](found[=relationValue.eName]); -->
		}
		else {
			return null;
		}
		
		</#if>
		</#list>
		</#if>
		}
		else {
			return null;
		}
		</#if>
		</#if>
        </#if>
		</#list>
		<#if (ClassName == "Rolepermission")>
		
		if(foundPermission != null && foundRole != null) {
			if(checkIfPermissionAlreadyAssigned(foundRole, foundPermission))
			{
				foundPermission.addRolepermissions(rolepermission);
				foundRole.addRolepermissions(rolepermission);
			}
		}
		else {
			return null;
		}
		
		Rolepermission updatedRolepermission = _rolepermissionRepository.save(rolepermission);
		return mapper.rolepermissionToUpdateRolepermissionOutput(updatedRolepermission);
		
		<#elseif ClassName == AuthenticationTable + "permission">
		if(found[=AuthenticationTable] != null || foundPermission != null)
		{			
			if(checkIfPermissionAlreadyAssigned(found[=AuthenticationTable], foundPermission))
			{
				[=AuthenticationTable?uncap_first]permission.setRevoked(input.getRevoked());
				foundPermission.add[=AuthenticationTable?cap_first]permissions([=AuthenticationTable?uncap_first]permission);
				found[=AuthenticationTable?cap_first].add[=AuthenticationTable?cap_first]permissions([=AuthenticationTable?uncap_first]permission);
			}		
		}
		else {
			return null;
		}
	    [=AuthenticationTable]permission updated[=AuthenticationTable]permission = _[=AuthenticationTable?uncap_first]permissionRepository.save([=AuthenticationTable?uncap_first]permission);
		<#if ProcessManagement>
 		<#if AuthenticationType!="none" && UserInput??>
 		idmIdentityService.updateUserPrivilegeMapping(updated[=AuthenticationTable]permission.get[=AuthenticationTable]().get[=AuthenticationFields.UserName.fieldName?cap_first](), updated[=AuthenticationTable]permission.getPermission().getName());
 		<#else>
 		idmIdentityService.updateUserPrivilegeMapping(updated[=AuthenticationTable]permission.get[=AuthenticationTable]().getUserName(), updated[=AuthenticationTable]permission.getPermission().getName());
 		</#if>
	 	</#if>
		return mapper.[=AuthenticationTable?uncap_first]permissionToUpdate[=AuthenticationTable]permissionOutput(updated[=AuthenticationTable]permission);
		<#elseif  ClassName == AuthenticationTable + "role">
		if(found[=AuthenticationTable] != null || foundRole != null)
		{			
			if(checkIfRoleAlreadyAssigned(found[=AuthenticationTable], foundRole))
			{
				foundRole.add[=AuthenticationTable?cap_first]roles([=AuthenticationTable?uncap_first]role);
				found[=AuthenticationTable].add[=AuthenticationTable?cap_first]roles([=AuthenticationTable?uncap_first]role);
			}
		 }
		 else {
		 	return null;
		 }
		 	
		[=AuthenticationTable]role updated[=AuthenticationTable]role = _[=AuthenticationTable?uncap_first]roleRepository.save([=AuthenticationTable?uncap_first]role);
		<#if ProcessManagement>
 		<#if AuthenticationType!="none" && UserInput??>
 		idmIdentityService.updateUserGroupMapping(updated[=AuthenticationTable]role.get[=AuthenticationTable?cap_first]().get[=AuthenticationFields.UserName.fieldName?cap_first](), updated[=AuthenticationTable]role.getRole().getName());
 		<#else>
 		idmIdentityService.updateUserGroupMapping(updated[=AuthenticationTable]role.get[=AuthenticationTable]().getUserName(), updated[=AuthenticationTable]role.getRole().getName());
 		</#if>
	 	</#if>
		return mapper.[=AuthenticationTable?uncap_first]roleToUpdate[=AuthenticationTable]roleOutput(updated[=AuthenticationTable]role);
		</#if>
		<#if !(ClassName == "Rolepermission" || ClassName == AuthenticationTable + "role" || ClassName == AuthenticationTable + "permission")>
		
		[=EntityClassName] updated[=ClassName] = _[=ClassName?uncap_first]Repository.save([=ClassName?uncap_first]);
		<#if AuthenticationType != "none"  && ClassName == AuthenticationTable>
 		<#if ProcessManagement>
 		ActIdUserEntity actIdUser = actIdUserMapper.createUsersEntityToActIdUserEntity(updated[=ClassName]);
 		idmIdentityService.updateUser(updated[=ClassName], actIdUser);
 	    </#if>
	 	</#if>
		return mapper.[=EntityClassName?uncap_first]ToUpdate[=ClassName]Output(updated[=ClassName]);
		</#if>
	}
	
	<#if (ClassName == "Rolepermission")>
	protected boolean checkIfPermissionAlreadyAssigned(Role foundRole,Permission foundPermission)
	{
		List<Rolepermission> rolePermissionList = _rolepermissionRepository.findByRoleId(foundRole.getId());

		Iterator pIterator = rolePermissionList.iterator();
			while (pIterator.hasNext()) { 
				Rolepermission pe = (Rolepermission) pIterator.next();
				if (pe.getPermission() == foundPermission ) {
					return true;
				}
			}
			
	return false;
	}
	<#elseif ClassName == AuthenticationTable + "permission">
	public boolean checkIfPermissionAlreadyAssigned([=AuthenticationTable] found[=AuthenticationTable],Permission foundPermission)
	{

		List<[=AuthenticationTable]permission> [=AuthenticationTable?uncap_first]Permission = _[=AuthenticationTable?uncap_first]permissionRepository.findBy<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?cap_first][=key?cap_first]And<#else>[=AuthenticationTable?cap_first][=key?cap_first]</#if></#list></#if>(<#if (AuthenticationType!="none" && !UserInput??)>found[=AuthenticationTable].getId()<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>found[=AuthenticationTable].get[=key?cap_first](),<#else>found[=AuthenticationTable].get[=key?cap_first]()</#if></#list></#if>);

		Iterator pIterator = [=AuthenticationTable?uncap_first]Permission.iterator();
		while (pIterator.hasNext()) {
			[=AuthenticationTable]permission pe = ([=AuthenticationTable]permission) pIterator.next();
			if (pe.getPermission() == foundPermission ) {
				return true;
			}
		}
			
		return false;
	}
	<#elseif ClassName == AuthenticationTable + "role">
	public boolean checkIfRoleAlreadyAssigned([=AuthenticationTable] found[=AuthenticationTable],Role foundRole)
	{
		List<[=AuthenticationTable]role> [=AuthenticationTable?uncap_first]Role = _[=AuthenticationTable?uncap_first]roleRepository.findBy<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?cap_first][=key?cap_first]And<#else>[=AuthenticationTable?cap_first][=key?cap_first]</#if></#list></#if>(<#if (AuthenticationType!="none" && !UserInput??)>found[=AuthenticationTable].getId()<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>found[=AuthenticationTable].get[=key?cap_first](),<#else>found[=AuthenticationTable].get[=key?cap_first]()</#if></#list></#if>);

		Iterator rIterator = [=AuthenticationTable?uncap_first]Role.iterator();
		while (rIterator.hasNext()) {
			[=AuthenticationTable]role ur = ([=AuthenticationTable]role) rIterator.next();
			if (ur.getRole() == foundRole) {
				return true;
			}
		}
			
		return false;
	}
	</#if>
	
	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=IdClass?uncap_first]</#if>) {

		[=EntityClassName] existing = _[=ClassName?uncap_first]Repository.findById([=IdClass?uncap_first]).orElseThrow(() -> new EntityNotFoundException("[=ClassName] not found"));
		<#if AuthenticationType != "none"  && ClassName == AuthenticationTable>	
		<#if ReportingModule>
		
		List<Dashboardversionreport> dvrList = _reportDashboardRepository.findBy[=ClassName]Id(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value>[=IdClass?uncap_first].get[=key?cap_first]()<#sep>,</#list><#else>[=IdClass?uncap_first]</#if></#if>);
		for(Dashboardversionreport dvr : dvrList) {
			_reportDashboardRepository.delete(dvr);
		}
		<#if IncludeSharing>
		
		List<Dashboarduser> duList = _dashboarduserRepository.findBy[=ClassName]Id(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value>[=IdClass?uncap_first].get[=key?cap_first]()<#sep>,</#list><#else>[=IdClass?uncap_first]</#if></#if>);
	    for(Dashboarduser du : duList )
	    {
	    	_dashboarduserRepository.delete(du);
	    }
	    
	    List<Reportuser> ruList = _reportuserRepository.findBy[=ClassName]Id(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value>[=IdClass?uncap_first].get[=key?cap_first]()<#sep>,</#list><#else>[=IdClass?uncap_first]</#if></#if>);
	    for(Reportuser du : ruList )
	    {
	    	_reportuserRepository.delete(du);
	    }
	    </#if>

	    List<Dashboardversion> dvList= _dashboardversionRepository.findBy[=ClassName]Id(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value>[=IdClass?uncap_first].get[=key?cap_first]()<#sep>,</#list><#else>[=IdClass?uncap_first]</#if></#if>);
	    for(Dashboardversion du : dvList )
	    {
	    	_dashboardversionRepository.delete(du);
	    }
	   
	    List<Reportversion> rvList = _reportversionRepository.findBy[=ClassName]Id(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key,value>[=IdClass?uncap_first].get[=key?cap_first]()<#sep>,</#list><#else>[=IdClass?uncap_first]</#if></#if>);
	    for(Reportversion rv : rvList)
	    {
		   _reportversionRepository.delete(rv);
	    }
	    </#if>
		
    	[=ClassName]preference [=ClassName?uncap_first]preference = _[=ClassName?uncap_first]preferenceRepository.findById([=IdClass?uncap_first]).orElse(null);
    	if([=ClassName?uncap_first]preference !=null) {
    		_[=ClassName?uncap_first]preferenceRepository.delete([=ClassName?uncap_first]preference);
    	}
 		<#if ProcessManagement>
 		<#if AuthenticationFields??>
 		<#list AuthenticationFields as authKey,authValue>
 		<#if authKey == "UserName">
 		idmIdentityService.deleteUser(existing.get[=authValue.fieldName?cap_first]());
 		</#if>
 		</#list>
 		</#if>
 		</#if>
	 	</#if>
	 	
	 	<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne">
	  	<#list relationValue.joinDetails as joinDetails>
        <#if joinDetails.joinEntityName == relationValue.eName>
        if(existing.get[=relationValue.fName?cap_first]() !=null)
        {
        existing.get[=relationValue.fName?cap_first]().remove[=joinDetails.joinColSetFieldName?cap_first](existing);
        }
        </#if>
        </#list>
        </#if>
        </#list>
        if(existing !=null) {
			_[=ClassName?uncap_first]Repository.delete(existing);
		}
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Find[=ClassName]ByIdOutput findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=IdClass?uncap_first]</#if>) {

		[=EntityClassName] found[=ClassName] = _[=ClassName?uncap_first]Repository.findById([=IdClass?uncap_first]).orElse(null);
		if (found[=ClassName] == null)  
			return null; 
 	   
 	    <#if AuthenticationType != "none" && ClassName == AuthenticationTable>
		[=ClassName]preference [=ClassName?uncap_first]Preference =_[=ClassName?uncap_first]preferenceRepository.findById([=IdClass?uncap_first]).orElse(null);
		
		</#if>
 	    return mapper.[=EntityClassName?uncap_first]ToFind[=ClassName]ByIdOutput(found[=ClassName]<#if AuthenticationType != "none" && ClassName == AuthenticationTable>,[=ClassName?uncap_first]Preference</#if>);
	}
    <#if FileFieldsMap?? && FileFieldsMap?size gt 0>
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
    public byte[] downloadFile(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=IdClass?uncap_first]</#if>,String fieldName) {

        [=EntityClassName] found[=ClassName] = _[=ClassName?uncap_first]Repository.findById([=IdClass?uncap_first]).orElse(null);
        if (found[=ClassName] == null)
            return null;
        try {
            return (byte[])PropertyUtils.getProperty(found[=ClassName], fieldName);
        } catch (IllegalAccessException | InvocationTargetException | NoSuchMethodException e) {
            // TODO Auto-generated catch block
            e.printStackTrace();
            throw new EntityNotFoundException(String.format("Not found"));
        }
    }
    </#if>

	<#if AuthenticationType != "none" && (ClassName == "Role" || ClassName == "Permission")>
 	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Find[=ClassName]ByNameOutput findBy[=ClassName]Name(String [=ClassName?uncap_first]Name) {

		[=ClassName] found[=ClassName] = _[=ClassName?uncap_first]Repository.findBy[=ClassName]Name([=ClassName?uncap_first]Name);
		if (found[=ClassName] == null) {
			return null;
		}

		return mapper.[=ClassName?uncap_first]ToFind[=ClassName]ByNameOutput(found[=ClassName]);
	}
	
	</#if>
	<#if (AuthenticationType == "database" || UserOnly) && ClassName == "Rolepermission">
	public void deleteUserTokens(Long roleId)
    {
    	Role role =  _roleRepository.findById(roleId).orElse(null);
		List<[=AuthenticationTable]role> userRole = _[=AuthenticationTable?uncap_first]roleRepository.findByRoleId(roleId);

		for ([=AuthenticationTable]role ur : userRole)
		{
			if(ur.get[=AuthenticationTable]() != null)
				_jwtAppService.deleteAllUserTokens(ur.get[=AuthenticationTable]().get<#if AuthenticationFields??>[=AuthenticationFields.UserName.fieldName?cap_first]<#else>UserName</#if>()); 
		}

    }
    
	</#if>
	<#if AuthenticationType != "none" && ClassName == AuthenticationTable>
	@Transactional(propagation = Propagation.REQUIRED)
   	public [=ClassName]preference createDefault[=ClassName]Preference([=ClassName] [=ClassName?uncap_first]) {
    	
    	[=ClassName]preference [=ClassName?uncap_first]preference = new [=ClassName]preference();
    	[=ClassName?uncap_first]preference.setTheme("default-theme");
    	[=ClassName?uncap_first]preference.setLanguage("en");
    	<#if !UserInput??>
    	[=ClassName?uncap_first]preference.setId([=ClassName?uncap_first].getId());
    	<#elseif UserInput??>
    	<#list PrimaryKeys as fieldName,fieldType>
    	[=ClassName?uncap_first]preference.set[=fieldName?cap_first]([=ClassName?uncap_first].get[=fieldName?cap_first]());
    	</#list>
    	</#if>
    	[=ClassName?uncap_first]preference.set[=ClassName?cap_first]([=ClassName?uncap_first]);
   
    	return _[=ClassName?uncap_first]preferenceRepository.save([=ClassName?uncap_first]preference);
    }
    
    @Transactional(propagation = Propagation.REQUIRED)
   	public void updateTheme([=ClassName] [=ClassName?uncap_first], String theme) {
    	
    	<#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?uncap_first] = new [=IdClass](<#list PrimaryKeys as fieldName,fieldType>[=ClassName?uncap_first].get[=fieldName?cap_first]()<#sep>,</#list>);
		</#if>
		
    	[=ClassName]preference [=ClassName?uncap_first]preference = _[=ClassName?uncap_first]preferenceRepository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else>[=ClassName?uncap_first].get<#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldName?cap_first]()</#if></#list></#if>).orElse(null);
    	if([=ClassName?uncap_first]preference != null) {
    		[=ClassName?uncap_first]preference.setTheme(theme);
    	}
    	
    	_[=ClassName?uncap_first]preferenceRepository.save([=ClassName?uncap_first]preference);
    }
    
    @Transactional(propagation = Propagation.REQUIRED)
   	public void updateLanguage([=ClassName] [=ClassName?uncap_first], String language) {
    	<#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?uncap_first] = new [=IdClass](<#list PrimaryKeys as fieldName,fieldType>[=ClassName?uncap_first].get[=fieldName?cap_first]()<#sep>,</#list>);
		</#if>
		
    	[=ClassName]preference [=ClassName?uncap_first]preference = _[=ClassName?uncap_first]preferenceRepository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else>[=ClassName?uncap_first].get<#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldName?cap_first]()</#if></#list></#if>).orElse(null);
    	if([=ClassName?uncap_first]preference != null) {
    		[=ClassName?uncap_first]preference.setLanguage(language);
    	}
    	
    	_[=ClassName?uncap_first]preferenceRepository.save([=ClassName?uncap_first]preference);
    }

	</#if>
	<#if (AuthenticationType == "database" || AuthenticationType == "ldap") && ClassName == AuthenticationTable>
	<#if AuthenticationType == "database">
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Find[=ClassName]WithAllFieldsByIdOutput findWithAllFieldsById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=IdClass?uncap_first]</#if>) {

		[=EntityClassName] found[=ClassName] = _[=ClassName?uncap_first]Repository.findById([=IdClass?uncap_first]).orElse(null);
		if (found[=ClassName] == null)  
			return null ; 
 	   
 	    return mapper.[=EntityClassName?uncap_first]ToFind[=ClassName]WithAllFieldsByIdOutput(found[=ClassName]);
	}
	
	</#if>
	public [=ClassName]Profile getProfile(Find[=ClassName]ByIdOutput user)
	{
		return mapper.find[=ClassName]ByIdOutputTo[=ClassName]Profile(user);
	}
	
	<#if AuthenticationType == "database">
	public [=ClassName]Profile update[=ClassName]Profile(Find[=ClassName]WithAllFieldsByIdOutput [=ClassName?uncap_first], [=ClassName]Profile [=ClassName?uncap_first]Profile)
	{
		Update[=ClassName]Input [=ClassName?uncap_first]Input = mapper.find[=ClassName]WithAllFieldsByIdOutputAnd[=ClassName]ProfileToUpdate[=ClassName]Input([=ClassName?uncap_first], [=ClassName?uncap_first]Profile);
		<#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?uncap_first] = new [=IdClass](<#list PrimaryKeys as fieldName,fieldType>[=ClassName?uncap_first].get[=fieldName?cap_first]()<#sep>,</#list>);
		</#if>
		Update[=ClassName]Output output = update(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else>[=ClassName?uncap_first].get<#list Fields as key,value><#if value.isPrimaryKey!false>[=value.fieldName?cap_first]()</#if></#list></#if>,[=ClassName?uncap_first]Input);
		
		return mapper.update[=ClassName]OutputTo[=ClassName]Profile(output);
	}
	
	</#if>
	<#if AuthenticationFields??>
	<#list AuthenticationFields as authKey,authValue>
	<#if authKey== "UserName">
	@Transactional(readOnly = true)
	public [=ClassName] get[=AuthenticationTable]() {

		return _[=ClassName?uncap_first]Repository.findBy[=authValue.fieldName?cap_first]IgnoreCase(SecurityUtils.getCurrentUserLogin().orElse(null));
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Find[=ClassName]By[=authValue.fieldName?cap_first]Output findBy[=authValue.fieldName?cap_first](String [=authValue.fieldName?uncap_first]) {

		[=EntityClassName] found[=ClassName] = _[=ClassName?uncap_first]Repository.findBy[=authValue.fieldName?cap_first]IgnoreCase([=authValue.fieldName?uncap_first]);
		if (found[=ClassName] == null) {
			return null;
		}

		return  mapper.[=ClassName?uncap_first]ToFind[=ClassName]By[=authValue.fieldName?cap_first]Output(found[=ClassName]);
	}
	
	<#elseif authKey== "EmailAddress">
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Find[=ClassName]By[=AuthenticationFields.UserName.fieldName?cap_first]Output findBy[=authValue.fieldName?cap_first](String emailAddress) {

		[=ClassName] found[=ClassName] = _[=ClassName?uncap_first]Repository.findBy[=authValue.fieldName?cap_first]IgnoreCase(emailAddress);
		if (found[=ClassName] == null) {
			return null;
		}
	
		return  mapper.[=ClassName?uncap_first]ToFind[=ClassName]By[=AuthenticationFields.UserName.fieldName?cap_first]Output(found[=ClassName]);
	}
	
	</#if>
    </#list>
    <#else>
	@Transactional(readOnly = true)
	public [=ClassName] get[=AuthenticationTable]() {

		return _[=ClassName?uncap_first]Repository.findByUserNameIgnoreCase(SecurityUtils.getCurrentUserLogin().orElse(null));
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Find[=ClassName]ByNameOutput findByUserName(String userName) {

		[=EntityClassName] found[=ClassName] = _[=ClassName?uncap_first]Repository.findByUserNameIgnoreCase(userName);
		if (found[=ClassName] == null) {
			return null;
		}

		return  mapper.[=ClassName?uncap_first]ToFind[=ClassName]ByNameOutput(found[=ClassName]);
	}
	
	<#if AuthenticationType == "database">
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Find[=ClassName]ByNameOutput findByEmailAddress(String emailAddress) {

		[=ClassName] found[=ClassName] = _[=ClassName?uncap_first]Repository.findByEmailAddressIgnoreCase(emailAddress);
		if (found[=ClassName] == null) {
			return null;
		}
	
		return  mapper.[=ClassName?uncap_first]ToFind[=ClassName]ByNameOutput(found[=ClassName]);
	}
	
	</#if>
    </#if>
    <#if AuthenticationType == "database">
    @Transactional(propagation = Propagation.REQUIRED)
	public void update[=ClassName]Data(Find[=ClassName]WithAllFieldsByIdOutput [=ClassName?uncap_first])
	{
		[=ClassName] found[=ClassName] = mapper.find[=ClassName]WithAllFieldsByIdOutputTo[=ClassName]([=ClassName?uncap_first]);
		_[=ClassName?uncap_first]Repository.save(found[=ClassName]);
	}
	
	</#if>
	</#if>
	<#list Relationship as relationKey,relationValue>
	<#if !(ClassName == AuthenticationTable && relationValue.eName == AuthenticationTable+ "preference")>
	<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
    //[=relationValue.eName]
	// ReST API Call - GET /[=ClassName?uncap_first]/1/[=relationValue.eName?uncap_first]
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Get[=relationValue.eName]Output get[=relationValue.fName?cap_first](<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=IdClass?uncap_first]</#if>) {

		[=EntityClassName] found[=ClassName] = _[=ClassName?uncap_first]Repository.findById([=IdClass?uncap_first]).orElse(null);
		if (found[=ClassName] == null) {
			logHelper.getLogger().error("There does not exist a [=ClassName?uncap_first] wth a id='{}'", [=IdClass?uncap_first]);
			return null;
		}
		[=relationValue.eName] re = found[=ClassName].get[=relationValue.fName?cap_first]();
		return mapper.[=relationValue.fName?uncap_first]ToGet[=relationValue.eName]Output(re, found[=ClassName]);
	}
	
	</#if>
    </#if>
   </#list>
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<Find[=ClassName]ByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException  {

		Page<[=EntityClassName]> found[=ClassName] = _[=ClassName?uncap_first]Repository.findAll(search(search), pageable);
		List<[=EntityClassName]> [=ClassName?uncap_first]List = found[=ClassName].getContent();
		Iterator<[=EntityClassName]> [=ClassName?uncap_first]Iterator = [=ClassName?uncap_first]List.iterator(); 
		List<Find[=ClassName]ByIdOutput> output = new ArrayList<>();

		while ([=ClassName?uncap_first]Iterator.hasNext()) {
		[=EntityClassName] [=ClassName?uncap_first] = [=ClassName?uncap_first]Iterator.next();
		<#if AuthenticationType != "none" && ClassName == AuthenticationTable>
		<#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?uncap_first] = new [=IdClass](<#list PrimaryKeys as fieldName,fieldType>[=ClassName?uncap_first].get[=fieldName?cap_first]()<#sep>,</#list>);
		</#if>
		[=ClassName]preference [=ClassName?uncap_first]Preference =_[=ClassName?uncap_first]preferenceRepository.findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass?uncap_first]<#else>[=ClassName?uncap_first].get<#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldName?cap_first]()</#if></#list></#if>).orElse(null);
		</#if>
 	    output.add(mapper.[=EntityClassName?uncap_first]ToFind[=ClassName]ByIdOutput([=ClassName?uncap_first]<#if AuthenticationType != "none" && ClassName == AuthenticationTable>,[=ClassName?uncap_first]Preference</#if>));
		}
		return output;
	}
	
	protected BooleanBuilder search(SearchCriteria search) throws MalformedURLException {

		Q[=EntityClassName] [=ClassName?uncap_first]= Q[=EntityClassName].[=EntityClassName?uncap_first]Entity;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			return searchKeyValuePair([=ClassName?uncap_first], map,search.getJoinColumns());
		}
		return null;
	}
	
	protected void checkProperties(List<String> list) throws MalformedURLException  {
		for (int i = 0; i < list.size(); i++) {
			if(!(
			    <#list Relationship as relationKey,relationValue>
			    <#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable + "preference"))>
				<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
				<#if relationValue.isParent==false>
				<#list relationValue.joinDetails as joinDetails>
		        <#if joinDetails.joinEntityName == relationValue.eName>
		        <#if joinDetails.joinColumn??>
		        list.get(i).replace("%20","").trim().equals("[=relationValue.fName?uncap_first]") ||
		        <#if !Fields[joinDetails.joinColumn]?? >
				list.get(i).replace("%20","").trim().equals("[=joinDetails.joinColumn?uncap_first]") ||
				</#if>
		        </#if>
		        </#if>
				</#list>
		        </#if>
        		</#if>
        		</#if>
				</#list>
		        <#list Fields?keys as key>
		        <#if key_has_next>
				list.get(i).replace("%20","").trim().equals("[=Fields[key].fieldName]") ||
				<#else>
				list.get(i).replace("%20","").trim().equals("[=Fields[key].fieldName]")
		        </#if> 
		        </#list>
			)) 
			{
			 throw new MalformedURLException("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}
	
	protected BooleanBuilder searchKeyValuePair(Q[=EntityClassName] [=ClassName?uncap_first], Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();
        
        <#if Fields??>
		Iterator<Map.Entry<String, SearchFields>> iterator = map.entrySet().iterator();
        while (iterator.hasNext()) {
            Map.Entry<String, SearchFields> details = iterator.next();

		<#list Fields as key,value>
        <#if value.fieldType?lower_case == "string" && !value.isByteField>
            if(details.getKey().replace("%20","").trim().equals("[=value.fieldName]")) {
				if(details.getValue().getOperator().equals("contains")) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals")) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].eq(details.getValue().getSearchValue()));
				} else if(details.getValue().getOperator().equals("notEqual")) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].ne(details.getValue().getSearchValue()));
				}
			}
		<#elseif value.fieldType?lower_case == "boolean">
			if(details.getKey().replace("%20","").trim().equals("[=value.fieldName]")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false"))) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false"))) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
				}
			}
		<#elseif value.fieldType?lower_case == "long">
			 if(details.getKey().replace("%20","").trim().equals("[=value.fieldName]")) {
			 	if(details.getValue().getOperator().equals("contains")) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].like(details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].eq(Long.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].ne(Long.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				  	if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].between(Long.valueOf(details.getValue().getStartingValue()), Long.valueOf(details.getValue().getEndingValue())));
                   	} else if(StringUtils.isNumeric(details.getValue().getStartingValue())) {
                	  	builder.and([=ClassName?uncap_first].[=value.fieldName].goe(Long.valueOf(details.getValue().getStartingValue())));
                   	} else if(StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	  	builder.and([=ClassName?uncap_first].[=value.fieldName].loe(Long.valueOf(details.getValue().getEndingValue())));
					}
				}
			}
        <#elseif value.fieldType?lower_case == "integer">
			if(details.getKey().replace("%20","").trim().equals("[=value.fieldName]")) {
				if(details.getValue().getOperator().equals("contains") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].like(details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].eq(Integer.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].ne(Integer.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].between(Integer.valueOf(details.getValue().getStartingValue()), Integer.valueOf(details.getValue().getEndingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getStartingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].goe(Integer.valueOf(details.getValue().getStartingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].loe(Integer.valueOf(details.getValue().getEndingValue())));
				   }
				}
			}
		<#elseif value.fieldType?lower_case == "biginteger">
			if(details.getKey().replace("%20","").trim().equals("[=value.fieldName]")) {
				if(details.getValue().getOperator().equals("contains") && && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].like(details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].eq(new [=value.fieldType](details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].ne(new [=value.fieldType](details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].between(new [=value.fieldType](details.getValue().getStartingValue()), new [=value.fieldType](details.getValue().getEndingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getStartingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].goe(new [=value.fieldType](details.getValue().getStartingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].loe(new [=value.fieldType](details.getValue().getEndingValue())));
				   }
				}
			}	
        <#elseif value.fieldType?lower_case == "short">
			if(details.getKey().replace("%20","").trim().equals("[=value.fieldName]")) {
				if(details.getValue().getOperator().equals("contains") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].like(details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].eq(Short.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].ne(Short.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].between(Short.valueOf(details.getValue().getStartingValue()), Short.valueOf(details.getValue().getEndingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getStartingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].goe(Short.valueOf(details.getValue().getStartingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].loe(Short.valueOf(details.getValue().getEndingValue())));
				   }
				}
			}
		<#elseif value.fieldType?lower_case == "bigdecimal">
			if(details.getKey().replace("%20","").trim().equals("[=value.fieldName]")) {
				if(details.getValue().getOperator().equals("contains") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].like(details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].eq(new [=value.fieldType](details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].ne(new [=value.fieldType](details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   if(NumberUtils.isCreatable(details.getValue().getStartingValue()) && NumberUtils.isCreatable(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].between(new [=value.fieldType](details.getValue().getStartingValue()), new [=value.fieldType](details.getValue().getEndingValue())));
                   } else if(NumberUtils.isCreatable(details.getValue().getStartingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].goe(new [=value.fieldType](details.getValue().getStartingValue())));
                   } else if(NumberUtils.isCreatable(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].loe(new [=value.fieldType](details.getValue().getEndingValue())));
				   }
				}
			}		
        <#elseif value.fieldType?lower_case == "double">
			if(details.getKey().replace("%20","").trim().equals("[=value.fieldName]")) {
				if(details.getValue().getOperator().equals("contains") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].like(details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].eq(Double.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].ne(Double.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   if(NumberUtils.isCreatable(details.getValue().getStartingValue()) && NumberUtils.isCreatable(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].between(Double.valueOf(details.getValue().getStartingValue()), Double.valueOf(details.getValue().getEndingValue())));
                   } else if(NumberUtils.isCreatable(details.getValue().getStartingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].goe(Double.valueOf(details.getValue().getStartingValue())));
                   } else if(NumberUtils.isCreatable(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].loe(Double.valueOf(details.getValue().getEndingValue())));
				   }
				}
			}
		<#elseif value.fieldType?lower_case == "float">
			if(details.getKey().replace("%20","").trim().equals("[=value.fieldName]")) {
				if(details.getValue().getOperator().equals("contains")) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].like(details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].eq(Float.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].ne(Float.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   if(NumberUtils.isCreatable(details.getValue().getStartingValue()) && NumberUtils.isCreatable(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].between(Float.valueOf(details.getValue().getStartingValue()), Float.valueOf(details.getValue().getEndingValue())));
                   } else if(NumberUtils.isCreatable(details.getValue().getStartingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].goe(Float.valueOf(details.getValue().getStartingValue())));
                   } else if(NumberUtils.isCreatable(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].loe(Float.valueOf(details.getValue().getEndingValue())));
				   }
				}
			}
		<#elseif value.fieldType?lower_case == "date">
		<#if (value.temporalType?? && value.temporalType?lower_case == "date") || !value.temporalType??>
			if(details.getKey().replace("%20","").trim().equals("[=value.fieldName]")) {
				if(details.getValue().getOperator().equals("equals") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].eq(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].ne(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   Date startDate= SearchUtils.stringToDate(details.getValue().getStartingValue());
				   Date endDate= SearchUtils.stringToDate(details.getValue().getEndingValue());
				   if(startDate!=null && endDate!=null)	{
					   builder.and([=ClassName?uncap_first].[=value.fieldName].between(startDate,endDate));
				   } else if(endDate!=null) {
					   builder.and([=ClassName?uncap_first].[=value.fieldName].loe(endDate));
                   } else if(startDate!=null) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].goe(startDate));  
                   }
                }    
			}
		</#if>	
		<#elseif value.fieldType?lower_case == "java.sql.time">
			if(details.getKey().replace("%20","").trim().equals("[=value.fieldName]")) {
				if(details.getValue().getOperator().equals("equals") && SearchUtils.stringToTime(details.getValue().getSearchValue()) !=null) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].eq(SearchUtils.stringToTime(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && SearchUtils.stringToTime(details.getValue().getSearchValue()) !=null) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].ne(SearchUtils.stringToTime(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   java.sql.Time startTime= SearchUtils.stringToTime(details.getValue().getStartingValue());
				   java.sql.Time endTime= SearchUtils.stringToTime(details.getValue().getEndingValue());
				   if(startTime!=null && endTime!=null)	{
					   builder.and([=ClassName?uncap_first].[=value.fieldName].between(startTime,endTime));
				   } else if(endTime!=null) {
					   builder.and([=ClassName?uncap_first].[=value.fieldName].loe(endTime));
                   } else if(startTime!=null) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].goe(startTime));  
				   }	                 
                 } 
			}
	    <#elseif value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">
			if(details.getKey().replace("%20","").trim().equals("[=value.fieldName]")) {
				if(details.getValue().getOperator().equals("equals") && SearchUtils.stringTo[=value.fieldType](details.getValue().getSearchValue()) !=null) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].eq(SearchUtils.stringTo[=value.fieldType](details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && SearchUtils.stringTo[=value.fieldType](details.getValue().getSearchValue()) !=null) {
					builder.and([=ClassName?uncap_first].[=value.fieldName].ne(SearchUtils.stringTo[=value.fieldType](details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   [=value.fieldType] start[=value.fieldType]= SearchUtils.stringTo[=value.fieldType](details.getValue().getStartingValue());
				   [=value.fieldType] end[=value.fieldType]= SearchUtils.stringTo[=value.fieldType](details.getValue().getEndingValue());
				   if(start[=value.fieldType]!=null && end[=value.fieldType]!=null) {
					   builder.and([=ClassName?uncap_first].[=value.fieldName].between(start[=value.fieldType],end[=value.fieldType]));
				   } else if(end[=value.fieldType]!=null) {
					   builder.and([=ClassName?uncap_first].[=value.fieldName].loe(end[=value.fieldType]));
                   } else if(start[=value.fieldType]!=null) {
                	   builder.and([=ClassName?uncap_first].[=value.fieldName].goe(start[=value.fieldType]));  
                   }
                }     
			}
	    </#if>
	    </#list>
	    
		<#list Relationship as relationKey,relationValue>
		<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable + "preference"))>
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne" >
		<#if relationValue.isParent==false>
		<#list relationValue.joinDetails as joinDetails>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn?? && joinDetails.referenceColumnType??>
		<#if joinDetails.descriptiveColType?lower_case == "string">
		    if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("contains")) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals")) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(details.getValue().getSearchValue()));
				} else if(details.getValue().getOperator().equals("notEqual")) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].ne(details.getValue().getSearchValue()));
				}
			}
		<#elseif joinDetails.descriptiveColType?lower_case == "long">
		    if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("contains") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].like(details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(Long.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].ne(Long.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].between(Long.valueOf(details.getValue().getStartingValue()), Long.valueOf(details.getValue().getEndingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getStartingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].goe(Long.valueOf(details.getValue().getStartingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].loe(Long.valueOf(details.getValue().getEndingValue())));
				   }
			    }
			}
		<#elseif joinDetails.descriptiveColType?lower_case == "integer">
		     if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("contains") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].like(details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(Integer.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].ne(Integer.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].between(Integer.valueOf(details.getValue().getStartingValue()), Integer.valueOf(details.getValue().getEndingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getStartingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].goe(Integer.valueOf(details.getValue().getStartingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].loe(Integer.valueOf(details.getValue().getEndingValue())));
				   }
				}
			}
		<#elseif joinDetails.descriptiveColType?lower_case == "biginteger">
		     if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("contains") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].like(details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(new [=joinDetails.descriptiveColType](details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].ne(new [=joinDetails.descriptiveColType](details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].between(new [=joinDetails.descriptiveColType](details.getValue().getStartingValue()), new [=joinDetails.descriptiveColType](details.getValue().getEndingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getStartingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].goe(new [=joinDetails.descriptiveColType](details.getValue().getStartingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].loe(new [=joinDetails.descriptiveColType](details.getValue().getEndingValue())));
				   }
				}
			}	
		<#elseif joinDetails.descriptiveColType?lower_case == "bigdecimal">
		     if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("contains") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].like(details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(new [=joinDetails.descriptiveColType](details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].ne(new [=joinDetails.descriptiveColType](details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   if(NumberUtils.isCreatable(details.getValue().getStartingValue()) && NumberUtils.isCreatable(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].between(new [=joinDetails.descriptiveColType](details.getValue().getStartingValue()), new [=joinDetails.descriptiveColType](details.getValue().getEndingValue())));
                   } else if(NumberUtils.isCreatable(details.getValue().getStartingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].goe(new [=joinDetails.descriptiveColType](details.getValue().getStartingValue())));
                   } else if(NumberUtils.isCreatable(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].loe(new [=joinDetails.descriptiveColType](details.getValue().getEndingValue())));
				   }
				}
			}		
		<#elseif joinDetails.descriptiveColType?lower_case == "double">
		    if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("equals") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(Double.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].ne(Double.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   if(NumberUtils.isCreatable(details.getValue().getStartingValue()) && NumberUtils.isCreatable(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].between(Double.valueOf(details.getValue().getStartingValue()), Double.valueOf(details.getValue().getEndingValue())));
                   } else if(NumberUtils.isCreatable(details.getValue().getStartingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].goe(Double.valueOf(details.getValue().getStartingValue())));
                   } else if(NumberUtils.isCreatable(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].loe(Double.valueOf(details.getValue().getEndingValue())));
				   }
				}
			}
		
        <#elseif joinDetails.descriptiveColType?lower_case == "short">
		   if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("contains") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].like(details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(Short.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].ne(Short.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].between(Short.valueOf(details.getValue().getStartingValue()), Short.valueOf(details.getValue().getEndingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getStartingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].goe(Short.valueOf(details.getValue().getStartingValue())));
                   } else if(StringUtils.isNumeric(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].loe(Short.valueOf(details.getValue().getEndingValue())));
				   }
				}
			}
		<#elseif joinDetails.descriptiveColType?lower_case == "float">
			if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("contains") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].like(details.getValue().getSearchValue() + "%"));
				} else if(details.getValue().getOperator().equals("equals") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(Float.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && NumberUtils.isCreatable(details.getValue().getSearchValue())) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].ne(Float.valueOf(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   if(NumberUtils.isCreatable(details.getValue().getStartingValue()) && NumberUtils.isCreatable(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].between(Float.valueOf(details.getValue().getStartingValue()), Float.valueOf(details.getValue().getEndingValue())));
                   } else if(NumberUtils.isCreatable(details.getValue().getStartingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].goe(Float.valueOf(details.getValue().getStartingValue())));
                   } else if(NumberUtils.isCreatable(details.getValue().getEndingValue())) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].loe(Float.valueOf(details.getValue().getEndingValue())));
				   }
				}
			}
	
		<#elseif joinDetails.descriptiveColType?lower_case == "boolean">
			if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false"))) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false"))) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			    }
			}
		
		<#elseif joinDetails.descriptiveColType?lower_case == "date">
			if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("equals") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].ne(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   Date startDate= SearchUtils.stringToDate(details.getValue().getStartingValue());
				   Date endDate= SearchUtils.stringToDate(details.getValue().getEndingValue());
				   if(startDate!=null && endDate!=null)	{
					   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].between(startDate,endDate));
				   } else if(endDate!=null) {
					   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].loe(endDate));
                   } else if(startDate!=null) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].goe(startDate));  
                   }                 
                 }   
			}
			
		<#elseif joinDetails.descriptiveColType?lower_case == "java.sql.time">
			if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("equals") && SearchUtils.stringToTime(details.getValue().getSearchValue()) !=null) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(SearchUtils.stringToTime(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && SearchUtils.stringToTime(details.getValue().getSearchValue()) !=null) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].ne(SearchUtils.stringToTime(details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   java.sql.Time startTime = SearchUtils.stringToTime(details.getValue().getStartingValue());
				   java.sql.Time endTime= SearchUtils.stringToTime(details.getValue().getEndingValue());
				   if(startTime!=null && endTime!=null)	{
					   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].between(startTime,endTime));
				   } else if(endTime!=null) {
					   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].loe(endTime));
                   } else if(startTime!=null) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].goe(startTime));  
                   }
                 } 
			}
			
		 <#elseif joinDetails.descriptiveColType?lower_case == "localdate" || joinDetails.descriptiveColType?lower_case == "localtime" || joinDetails.descriptiveColType?lower_case == "localdatetime" || joinDetails.descriptiveColType?lower_case == "offsetdatetime" || joinDetails.descriptiveColType?lower_case == "offsettime">
			if(details.getKey().replace("%20","").trim().equals("[=relationValue.fName?uncap_first]")) {
				if(details.getValue().getOperator().equals("equals") && SearchUtils.stringTo[=joinDetails.descriptiveColType](details.getValue().getSearchValue()) !=null) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(SearchUtils.stringTo[=joinDetails.descriptiveColType](details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("notEqual") && SearchUtils.stringTo[=joinDetails.descriptiveColType](details.getValue().getSearchValue()) !=null) {
					builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].ne(SearchUtils.stringTo[=joinDetails.descriptiveColType](details.getValue().getSearchValue())));
				} else if(details.getValue().getOperator().equals("range")) {
				   [=joinDetails.descriptiveColType] start[=joinDetails.descriptiveColType] = SearchUtils.stringTo[=joinDetails.descriptiveColType](details.getValue().getStartingValue());
				   [=joinDetails.descriptiveColType] end[=joinDetails.descriptiveColType]= SearchUtils.stringTo[=joinDetails.descriptiveColType](details.getValue().getEndingValue());
				   if(start[=joinDetails.descriptiveColType]!=null && end[=joinDetails.descriptiveColType]!=null) {
					   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].between(start[=joinDetails.descriptiveColType],end[=joinDetails.descriptiveColType]));
				   } else if(end[=joinDetails.descriptiveColType]!=null) {
					   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].loe(end[=joinDetails.descriptiveColType]));
                   } else if(start[=joinDetails.descriptiveColType]!=null) {
                	   builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].goe(start[=joinDetails.descriptiveColType]));  
                }
           	} 
         }      	
        </#if>
		</#if>
        </#if>
		</#list>
		</#if>
        </#if>
        </#if>
		</#list>
		}
		</#if>
		
		<#list Relationship as relationKey,relationValue>
		<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne" >
		<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable + "preference"))>
		<#if relationValue.isParent==false>
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
		<#list relationValue.joinDetails as joinDetails>
        <#if joinDetails.joinEntityName == relationValue.eName>
        <#if joinDetails.joinColumn?? && joinDetails.referenceColumnType??>
		<#if joinDetails.referenceColumnType?lower_case == "string">
		if(joinCol != null && joinCol.getKey().equals("[=joinDetails.joinColumn?uncap_first]")) {
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.referenceColumn].eq(joinCol.getValue()));
		}
		<#elseif joinDetails.referenceColumnType?lower_case == "integer">
		if(joinCol != null && joinCol.getKey().equals("[=joinDetails.joinColumn?uncap_first]")) {
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.referenceColumn].eq(Integer.parseInt(joinCol.getValue())));
		}
		<#elseif joinDetails.referenceColumnType?lower_case == "biginteger" || joinDetails.referenceColumnType?lower_case == "bigdecimal">
		if(joinCol != null && joinCol.getKey().equals("[=joinDetails.joinColumn?uncap_first]")) {
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.referenceColumn].eq(new [=joinDetails.referenceColumnType](joinCol.getValue())));
		}
		<#elseif joinDetails.referenceColumnType?lower_case == "date">
		if(joinCol != null && joinCol.getKey().equals("[=joinDetails.joinColumn?uncap_first]")) {
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.referenceColumn].eq(SearchUtils.stringToDate(joinCol.getValue())));
        }
        <#elseif joinDetails.referenceColumnType?lower_case == "localdate" || joinDetails.referenceColumnType?lower_case == "localtime" || joinDetails.referenceColumnType?lower_case == "localdatetime" || joinDetails.referenceColumnType?lower_case == "offsetdatetime" || joinDetails.referenceColumnType?lower_case == "offsettime">
		if(joinCol != null && joinCol.getKey().equals("[=joinDetails.joinColumn?uncap_first]")) {
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.referenceColumn].eq(SearchUtils.stringTo[=joinDetails.referenceColumnType](joinCol.getValue())));
        }
        <#elseif joinDetails.referenceColumnType?lower_case == "java.sql.time">
		if(joinCol != null && joinCol.getKey().equals("[=joinDetails.joinColumn?uncap_first]")) {
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.referenceColumn].eq(SearchUtils.stringToTime(joinCol.getValue())));
        }
        <#elseif joinDetails.referenceColumnType?lower_case == "short" || joinDetails.referenceColumnType?lower_case == "double" || joinDetails.referenceColumnType?lower_case == "float" || joinDetails.referenceColumnType?lower_case == "long" >
        if(joinCol != null && joinCol.getKey().equals("[=joinDetails.joinColumn?uncap_first]")) {
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.referenceColumn].eq([=joinDetails.referenceColumnType].parse[=joinDetails.referenceColumnType](joinCol.getValue())));
        }
        </#if>
        
		<#if joinDetails.joinColumn != joinDetails.descriptiveCol>
		if(joinCol != null && joinCol.getKey().equals("[=relationValue.fName?uncap_first]")) {
		<#if joinDetails.descriptiveColType == "String">
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(joinCol.getValue()));
		<#elseif joinDetails.descriptiveColType == "Long">
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(Long.parseLong(joinCol.getValue())));
		<#elseif joinDetails.descriptiveColType == "Integer">
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(Integer.parseInt(joinCol.getValue())));
		<#elseif joinDetails.descriptiveColType == "BigInteger" || joinDetails.descriptiveColType == "BigDecimal">
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(new [=joinDetails.descriptiveColType](joinCol.getValue())));
		<#elseif joinDetails.descriptiveColType == "Double">
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(Double.parseDouble(joinCol.getValue())));
        <#elseif joinDetails.descriptiveColType == "Float">
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(Float.parseFloat(joinCol.getValue())));
        <#elseif joinDetails.descriptiveColType == "Short">
		    builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(Short.parseShort(joinCol.getValue())));
        <#elseif joinDetails.descriptiveColType?lower_case == "date">
		 	builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(SearchUtils.stringToDate(joinCol.getValue())));
        <#elseif joinDetails.descriptiveColType?lower_case == "localdate" || joinDetails.descriptiveColType?lower_case == "localtime" || joinDetails.descriptiveColType?lower_case == "localdatetime" || joinDetails.descriptiveColType?lower_case == "offsetdatetime" || joinDetails.descriptiveColType?lower_case == "offsettime">
			builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(SearchUtils.stringTo[=joinDetails.descriptiveColType?cap_first](joinCol.getValue())));
        <#elseif joinDetails.descriptiveColType?lower_case == "java.sql.time">
			builder.and([=ClassName?uncap_first].[=relationValue.fName?uncap_first].[=joinDetails.descriptiveCol].eq(SearchUtils.stringToTime(joinCol.getValue())));
        </#if>
        }
		</#if>
		</#if>
        </#if>
		</#list>
        }
		</#if>
        </#if>
        </#if>
		</#list>
		return builder;
	}
	
	<#if CompositeKeyClasses?seq_contains(ClassName)>
	public [=IdClass] parse[=ClassName]Key(String keysString) {
		
		String[] keyEntries = keysString.split(",");
		[=IdClass] [=IdClass?uncap_first] = new [=IdClass]();
		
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
			String[] keyEntryArr = keysString.split("=");
			if(keyEntryArr.length > 1) {
				keyMap.put(keyEntryArr[0], keyEntryArr[1]);					
			}
			else {
				return null;
			}
		}
		
		<#list PrimaryKeys as fieldName,fieldType>
		<#if fieldType?lower_case == "string" >
		[=IdClass?uncap_first].set[=fieldName?cap_first](keyMap.get("[=fieldName]"));
		<#elseif fieldType?lower_case == "biginteger" || fieldType?lower_case == "bigdecimal">
		[=IdClass?uncap_first].set[=fieldName?cap_first](new [=fieldType](keyMap.get("[=fieldName]")));
		<#elseif fieldType?lower_case == "boolean" || fieldType?lower_case == "long" || fieldType?lower_case == "integer" || fieldType?lower_case == "short" || fieldType?lower_case == "double" || fieldType?lower_case == "float">
		[=IdClass?uncap_first].set[=fieldName?cap_first]([=fieldType].valueOf(keyMap.get("[=fieldName]")));
		<#elseif fieldType?lower_case == "date" || fieldType?lower_case == "localdate" || fieldType?lower_case == "localtime" || fieldType?lower_case == "localdatetime" || fieldType?lower_case == "offsetdatetime" || fieldType?lower_case == "offsettime">
		[=IdClass?uncap_first].set[=fieldName?cap_first](SearchUtils.stringTo[=fieldType](keyMap.get("[=fieldName]")));
        <#elseif fieldType?lower_case == "java.sql.time">
		[=IdClass?uncap_first].set[=fieldName?cap_first](SearchUtils.stringToTime(keyMap.get("[=fieldName]")));
		</#if>
		</#list>
		return [=IdClass?uncap_first];
		
	}	
	</#if>
	<#list Relationship as relationKey,relationValue>
	<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable + "preference"))>
	<#if relationValue.relation == "OneToMany">
	public Map<String,String> parse[=relationValue.fName?cap_first]JoinColumn(String keysString) {
		<#list relationValue.joinDetails as joinDetails>
		<#assign i=relationValue.joinDetails?size>
        <#if i!=1>
		String[] keyEntries = keysString.split(",");
		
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
		</#if>
		<#break>
		</#list>
		
		Map<String,String> joinColumnMap = new HashMap<String,String>();
		<#list relationValue.joinDetails as joinDetails>
		<#if joinDetails.joinColumn??>
		<#assign i=relationValue.joinDetails?size>
        <#if i==1>
		joinColumnMap.put("[=joinDetails.joinColumn?uncap_first]", keysString);
<#--		<#if joinDetails.descriptiveCol?? && joinDetails.joinColumn != joinDetails.descriptiveCol>-->
<#--		joinColumnMap.put("[=joinDetails.descriptiveCol]", keysString);-->
<#--		</#if>-->
		<#else>
		joinColumnMap.put("[=joinDetails.joinColumn?uncap_first]", keyMap.get("[=joinDetails.referenceColumn]"));
<#--		<#if joinDetails.descriptiveCol?? && joinDetails.joinColumn != joinDetails.descriptiveCol>-->
<#--		joinColumnMap.put("[=joinDetails.descriptiveCol]", keyMap.get("[=joinDetails.descriptiveCol]"));-->
<#--		</#if>-->
		</#if>
		</#if>
		</#list>
		  
		return joinColumnMap;
	}
    </#if>
    </#if>
    
    </#list>
}


