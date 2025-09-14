<#if ClassName != "File">
package [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+"preference" || ClassName == "Tokenverification" || ClassName == "JwtEntity")>.authorization</#if>.[=ClassName?lower_case];
<#else>
package [=PackageName].addons.docmgmt.domain.[=ClassName?lower_case];
</#if>
import java.io.Serializable;
import javax.persistence.*;
import java.util.HashSet;
import java.util.Set;
import java.time.*;
import java.math.BigDecimal;
import java.math.BigInteger;
import java.util.Date;
import java.util.List;
import java.util.UUID;
<#if ClassName != "File">
import java.io.File;
</#if>
<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" || ClassName == "Tokenverification" || ClassName == AuthenticationTable+"preference")>.authorization</#if>.<#if ClassName == AuthenticationTable+"preference">[=AuthenticationTable?lower_case]<#else>[=IdClassName?lower_case]</#if>.[=IdClass];
</#if>
<#assign cList = []/>
<#list Relationship as relationKey,relationValue>
<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" ))>
<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne" ||  relationValue.relation == "OneToMany">
<#if !cList?seq_contains(relationValue.eName)>
<#if !(AuthenticationType != "database" && ClassName == AuthenticationTable && relationValue.eName?lower_case == "tokenverification")>
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == AuthenticationTable+"preference")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName];
<#assign cList = cList + [relationValue.eName]/>
</#if>
</#if>
</#if>
</#if>
</#list>
<#if ClassName == AuthenticationTable>
<#if AuthenticationType != "none">
<#if ReportingModule>
import [=PackageName].addons.reporting.domain.report.Report;
import [=PackageName].addons.reporting.domain.reportversion.Reportversion;
import [=PackageName].addons.reporting.domain.dashboard.Dashboard;
import [=PackageName].addons.reporting.domain.dashboardversion.Dashboardversion;
</#if>
</#if>
</#if>
import [=PackageName].domain.core.abstractentity.AbstractEntity;
import [=PackageName].domain.core.ByteArrayConverter;
<#list EnumDetails as key, value> 
<#if value.enumTable?lower_case == ClassName?lower_case>
import [=PackageName].domain.core.[=value.enumName?cap_first];
</#if>	
</#list> 
import lombok.Getter;
import lombok.Setter;
import lombok.EqualsAndHashCode;
import lombok.NoArgsConstructor;
import com.querydsl.core.annotations.Config;
<#if History>
import org.javers.core.metamodel.annotation.ShallowReference;
</#if>
import org.hibernate.annotations.Type;
import org.hibernate.annotations.TypeDef;
import org.hibernate.annotations.TypeDefs;

import com.vladmihalcea.hibernate.type.array.ListArrayType;
import com.vladmihalcea.hibernate.type.basic.PostgreSQLEnumType;

@Entity
@Config(defaultVariableName = "[=EntityClassName?uncap_first]Entity")
@Table(<#if TableName??>name = "[=TableName]"</#if>)
<#list CompositeKeyClasses as compositeClass>
<#if ClassName == compositeClass>
@IdClass([=IdClass].class)
</#if>
</#list>
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
@TypeDefs({
<#list Fields as key,value>
    <#if !value.isByteField && (value.fieldType == "List<String>" || value.fieldType == "List<Integer>" || value.fieldType == "List<Long>" || value.fieldType == "List<Double>" || value.fieldType == "List<Boolean>")>
   	@TypeDef(
		name = "list-array",
		typeClass = ListArrayType.class
		),
    <#break>
    </#if>
</#list>  
}) 
public class [=ClassName] extends AbstractEntity {

    <#assign fList = []/>
    <#list Fields as key,value>
    <#assign fieldType = value.fieldType?lower_case/>
    <#if fieldType = "char[]" || fieldType == "byte[]" || value.fieldType == "List<Double>" || value.fieldType == "List<Long>" || value.fieldType == "List<String>" || value.fieldType == "List<Integer>" || value.fieldType == "List<Boolean>"|| value.fieldType == "UUID" || value.fieldType == "List<UUID>" || fieldType == "long" || fieldType == "integer" || fieldType == "biginteger" || fieldType == "short" || fieldType == "bigdecimal" || fieldType == "double" || fieldType == "float" || fieldType == "boolean">
    <#if value.isPrimaryKey>
    @Id
    @EqualsAndHashCode.Include() 
    <#else>
    @Basic
    </#if>
    <#if value.isAutogenerated>
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    </#if>
    <#if value.isByteField && value.fieldType?lower_case != "byte[]">
     @Convert(converter= ByteArrayConverter.class)
    </#if>
    <#if value.arrayType??>
    @Type(type = "[=value.arrayType]")
    </#if>
    @Column(name = <#if value.annoColName??>"[=value.annoColName]"<#else>"[=key]"</#if>, nullable = [=value.isNullable?string('true','false')])
    private [=value.fieldType] [=value.fieldName];
    
    <#elseif value.fieldType?lower_case == "date">
    <#if value.isPrimaryKey>
    @Id
    @EqualsAndHashCode.Include()
    <#else>
    @Basic
    </#if>
    @Column(name = <#if value.annoColName??>"[=value.annoColName]"<#else>"[=key]"</#if>, nullable = [=value.isNullable?string('true','false')])
    <#if value.temporalType?? && value.temporalType?lower_case == "date">
    @Temporal(TemporalType.DATE)
    private Date [=value.fieldName];
    <#else>
    private Date [=value.fieldName];
    </#if>

    <#elseif value.fieldType?lower_case == "java.sql.time">
    <#if value.isPrimaryKey>
    @Id
    @EqualsAndHashCode.Include()
    <#else>
    @Basic
    </#if>
    @Column(name = <#if value.annoColName??>"[=value.annoColName]"<#else>"[=key]"</#if>, nullable = [=value.isNullable?string('true','false')])
    private java.sql.Time [=value.fieldName];
    
    <#elseif value.fieldType?lower_case == "localdate" || value.fieldType?lower_case == "localdatetime" || value.fieldType?lower_case == "localtime" || value.fieldType?lower_case == "offsetdatetime" || value.fieldType?lower_case == "offsettime">
    <#if value.isPrimaryKey>
    @Id
    @EqualsAndHashCode.Include()
    <#else>
    @Basic
    </#if>
    @Column(name = <#if value.annoColName??>"[=value.annoColName]"<#else>"[=key]"</#if>, nullable = [=value.isNullable?string('true','false')])
    private [=value.fieldType] [=value.fieldName];

    <#elseif value.fieldType?lower_case == "string">
    <#if value.isPrimaryKey>
    @Id
    @EqualsAndHashCode.Include()
    <#else>
    @Basic
    </#if>
    <#if value.isByteField && value.fieldType?lower_case != "byte[]">
    @Convert(converter= ByteArrayConverter.class)
    </#if>
    @Column(name = <#if value.annoColName??>"[=value.annoColName]"<#else>"[=key]"</#if>, nullable = [=value.isNullable?string('true','false')]<#if value.length !=0 >,length =[=value.length?c]</#if>)
    private String [=value.fieldName];

    </#if>
    <#list EnumDetails as ekey, eval>
    <#if eval.enumName?lower_case == value.fieldType?lower_case && value.fieldName?lower_case == eval.enumColumn?lower_case>
    @Convert(converter = [=eval.enumName?cap_first].Converter.class)
    @Column(name = <#if value.annoColName??>"[=value.annoColName]"<#else>"[=key]"</#if>, nullable = [=value.isNullable?string('true','false')]<#if value.length !=0 >,length =[=value.length?c]</#if>)
    private [=eval.enumName?cap_first] [=value.fieldName];
    
    </#if>
    </#list>
    </#list>
    <#list Fields as key,value>
    <#list Relationship as relationKey, relationValue>
    <#if !(AuthenticationType != "database" && ClassName == AuthenticationTable && relationValue.eName?lower_case == "tokenverification")>
    <#if value.fieldType == relationValue.eName>
    <#if !fList?seq_contains(relationValue.fName)>
    <#if relationValue.relation == "ManyToOne">
    <#assign i=relationValue.joinDetails?size>
    <#if i==1>
    <#list relationValue.joinDetails as joinDetails>
    <#if joinDetails.joinEntityName == relationValue.eName>
    <#if joinDetails.joinColumn??>
    @ManyToOne(fetch=FetchType.LAZY)
    @JoinColumn(name = "[=joinDetails.annoJoinColumn]"<#assign x= PrimaryKeys?size><#if CompositeKeyClasses?seq_contains(ClassName) && x !=1>, insertable=false, updatable=false</#if>)
    private [=relationValue.eName] [=relationValue.fName];

    </#if>
    </#if>
    <#break>
    </#list>
    <#else>
    @ManyToOne(fetch=FetchType.LAZY, cascade=CascadeType.MERGE)
    @JoinColumns({<#list relationValue.joinDetails as joinDetails><#if joinDetails_has_next>@JoinColumn(name="[=joinDetails.annoJoinColumn]"<#if joinDetails.joinColumnDefinition??>, columnDefinition="[=joinDetails.joinColumnDefinition]"</#if>, referencedColumnName="[=joinDetails.annoReferenceCol]"<#assign x= PrimaryKeys?size><#if CompositeKeyClasses?seq_contains(ClassName) && x !=1>, insertable=false, updatable=false</#if>),<#else>@JoinColumn(name="[=joinDetails.annoJoinColumn]"<#if joinDetails.joinColumnDefinition??>, columnDefinition="[=joinDetails.joinColumnDefinition]"</#if>, referencedColumnName="[=joinDetails.annoReferenceCol]"<#if CompositeKeyClasses?seq_contains(ClassName)>, insertable=false, updatable=false</#if>)</#if></#list>})
    private [=relationValue.eName] [=relationValue.fName];

    </#if>
    <#elseif relationValue.relation == "OneToMany">
    <#assign dList = []/>
    <#list relationValue.joinDetails as joinDetails>
    <#if !dList?seq_contains(relationValue.fName)>
    <#if joinDetails.mappedBy??>
    <#if History>
	@ShallowReference
	</#if>
    @OneToMany(mappedBy = "[=joinDetails.mappedBy?uncap_first]", cascade = CascadeType.ALL, orphanRemoval = true)
    <#else>
    <#if History>
	@ShallowReference
	</#if>
    @OneToMany(mappedBy = "[=ClassName?uncap_first]", cascade = CascadeType.ALL, orphanRemoval = true)
    </#if>
    private Set<[=relationValue.eName]> [=relationValue.fName]Set = new HashSet<[=relationValue.eName]>();
    
    public void add[=relationValue.fName?cap_first]([=relationValue.eName] [=relationValue.fName?uncap_first]) {        
    	[=relationValue.fName?uncap_first]Set.add([=relationValue.fName?uncap_first]);

        <#if joinDetails.mappedBy??>
        [=relationValue.fName?uncap_first].set[=joinDetails.mappedBy?cap_first](this);
        <#else>
        [=relationValue.fName?uncap_first].set[=ClassName](this);
        </#if>
    }
    public void remove[=relationValue.fName?cap_first]([=relationValue.eName] [=relationValue.fName?uncap_first]) {
        [=relationValue.fName?uncap_first]Set.remove([=relationValue.fName?uncap_first]);
        
        <#if joinDetails.mappedBy??>
        [=relationValue.fName?uncap_first].set[=joinDetails.mappedBy?cap_first](null);

        <#else>
        [=relationValue.fName?uncap_first].set[=ClassName](null);
        </#if>
    }
    
    <#assign dList = dList + [relationValue.fName]/>
    </#if>
    </#list>
    <#elseif relationValue.relation == "OneToOne">
    <#assign i=relationValue.joinDetails?size>
    <#if i==1>
    <#list relationValue.joinDetails as joinDetails>
    <#if joinDetails.joinEntityName == relationValue.eName>
    <#if relationValue.isParent== false>
    <#if joinDetails.joinColumn??>
    @OneToOne(fetch=FetchType.LAZY)
    @JoinColumn(name = "[=joinDetails.annoJoinColumn]"<#assign x= PrimaryKeys?size><#if CompositeKeyClasses?seq_contains(ClassName) && x !=1>, insertable=false, updatable=false</#if>)
    private [=relationValue.eName] [=relationValue.fName];

    </#if>
    </#if>
    </#if>
    <#break>
    </#list>
    <#else>
    <#if relationValue.isParent== false>
    @OneToOne(fetch=FetchType.LAZY, cascade=CascadeType.MERGE, orphanRemoval = true)
    @JoinColumns({<#list relationValue.joinDetails as joinDetails><#if joinDetails_has_next>@JoinColumn(name="[=joinDetails.annoJoinColumn]"<#if joinDetails.joinColumnDefinition??>, columnDefinition="[=joinDetails.joinColumnDefinition]"</#if>, referencedColumnName="[=joinDetails.annoReferenceCol]"<#assign x= PrimaryKeys?size><#if CompositeKeyClasses?seq_contains(ClassName) && x !=1>, insertable=false, updatable=false</#if>),<#else>@JoinColumn(name="[=joinDetails.annoJoinColumn]"<#if joinDetails.joinColumnDefinition??>, columnDefinition="[=joinDetails.joinColumnDefinition]"</#if>, referencedColumnName="[=joinDetails.annoReferenceCol]"<#if CompositeKeyClasses?seq_contains(ClassName)>, insertable=false, updatable=false</#if>)</#if></#list>})
    private [=relationValue.eName] [=relationValue.fName];

    </#if>
    </#if>
    <#if relationValue.isParent== true>
    <#assign qList = []/>
    <#list relationValue.joinDetails as joinDetails>
    <#if !qList?seq_contains(relationValue.fName)>
    <#if History>
	@ShallowReference
	</#if>

    @OneToOne(mappedBy = "<#if joinDetails.mappedBy??>[=joinDetails.mappedBy?uncap_first]<#else>[=ClassName?uncap_first]</#if>", <#assign i=relationValue.joinDetails?size/><#if i==1>cascade=CascadeType.MERGE)<#else>cascade=CascadeType.ALL, orphanRemoval = true)</#if>
    private [=relationValue.eName] [=relationValue.fName];

    public void set[=relationValue.fName?cap_first]([=relationValue.eName] [=relationValue.fName]) {
    	if ([=relationValue.fName] == null) {
            if (this.[=relationValue.fName] != null) {
                this.[=relationValue.fName].set[=ClassName](null);
            }
        }
        else {
            [=relationValue.fName].set[=ClassName](this);
        }
        this.[=relationValue.fName] = [=relationValue.fName];
    }
    
    <#assign qList = qList + [relationValue.fName]/>
    </#if>
    </#list>
    </#if>
    </#if>
    <#assign fList = fList + [relationValue.fName]/>
    </#if>
    </#if>
    </#if>
    </#list>
    </#list>
<#--    <#if ClassName == "Rolepermission">-->
<#--    public RolepermissionEntity(Long permissionId, Long roleId) {-->
<#--        this.roleId = roleId;-->
<#--        this.permissionId = permissionId;-->
<#--    }-->
<#--    -->
<#--    </#if>-->
<#--<#if ClassName == AuthenticationTable>-->
<#--<#if ReportingModule>-->
<#--@OneToMany(mappedBy = "[=AuthenticationTable?uncap_first]", cascade = CascadeType.ALL)-->
<#--private Set<DashboardEntity> dashboardsSet = new HashSet<DashboardEntity>();-->

<#--@OneToMany(mappedBy = "[=AuthenticationTable?uncap_first]",cascade = CascadeType.ALL)-->
<#--private Set<DashboardversionEntity> dashboardversionsSet = new HashSet<DashboardversionEntity>();-->

<#--@OneToMany(mappedBy = "[=AuthenticationTable?uncap_first]", cascade = CascadeType.ALL)-->
<#--private Set<ReportEntity> reportsSet = new HashSet<ReportEntity>();-->

<#--@OneToMany(mappedBy = "[=AuthenticationTable?uncap_first]", cascade = CascadeType.ALL)-->
<#--private Set<ReportversionEntity> reportversionsSet = new HashSet<ReportversionEntity>();-->
<#--<#if IncludeSharing>-->

<#--@OneToMany(mappedBy = "[=AuthenticationTable?uncap_first]", cascade = CascadeType.ALL)-->
<#--private Set<ReportuserEntity> reportusersSet = new HashSet<ReportuserEntity>();-->

<#--@OneToMany(mappedBy = "[=AuthenticationTable?uncap_first]", cascade = CascadeType.ALL)-->
<#--private Set<DashboarduserEntity> dashboardusersSet = new HashSet<DashboarduserEntity>();-->

<#--</#if>-->
<#--public void addReportversions(ReportversionEntity reportVersion) {-->
<#--reportversionsSet.add(reportVersion);-->
<#--reportVersion.set[=AuthenticationTable](this);-->
<#--}-->

<#--public void removeReportversions(ReportversionEntity reportVersion) {-->
<#--reportversionsSet.remove(reportVersion);-->
<#--reportVersion.set[=AuthenticationTable](null);-->
<#--}-->

<#--public void addReports(ReportEntity report) {-->
<#--reportsSet.add(report);-->
<#--report.set[=AuthenticationTable](this);-->
<#--}-->

<#--public void removeReports(ReportEntity report) {-->
<#--reportsSet.remove(report);-->
<#--report.set[=AuthenticationTable](null);-->
<#--}-->

<#--<#if IncludeSharing>-->
<#--public void addReportusers(ReportuserEntity reportUser) {-->
<#--reportusersSet.add(reportUser);-->
<#--reportUser.set[=AuthenticationTable](this);-->
<#--}-->

<#--public void removeReportusers(ReportuserEntity reportUser) {-->
<#--reportusersSet.remove(reportUser);-->
<#--reportUser.set[=AuthenticationTable](null);-->
<#--}-->

<#--public void addDashboardusers(DashboarduserEntity dashboarduser) {-->
<#--dashboardusersSet.add(dashboarduser);-->
<#--dashboarduser.set[=AuthenticationTable](this);-->
<#--}-->

<#--public void removeDashboardusers(DashboarduserEntity dashboarduser) {-->
<#--dashboardusersSet.remove(dashboarduser);-->
<#--dashboarduser.set[=AuthenticationTable](null);-->
<#--}-->

<#--</#if>-->
<#--public void addDashboardversions(DashboardversionEntity dashboardVersion) {-->
<#--dashboardversionsSet.add(dashboardVersion);-->
<#--dashboardVersion.set[=AuthenticationTable](this);-->
<#--}-->

<#--public void removeDashboardversions(DashboardversionEntity dashboardVersion) {-->
<#--dashboardversionsSet.remove(dashboardVersion);-->
<#--dashboardVersion.set[=AuthenticationTable](null);-->
<#--}-->

<#--public void addDashboards(DashboardEntity dashboard) {-->
<#--dashboardsSet.add(dashboard);-->
<#--dashboard.set[=AuthenticationTable](this);-->
<#--}-->

<#--public void removeDashboards(DashboardEntity dashboard) {-->
<#--dashboardsSet.remove(dashboard);-->
<#--dashboard.set[=AuthenticationTable](null);-->
<#--}-->

<#--</#if>-->
<#--</#if>-->

}


