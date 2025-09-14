package [=PackageName].domain.reportversion;

import [=PackageName].domain.report.Report;
import [=EntityPackage].domain.core.abstractentity.AbstractEntity;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import javax.persistence.*;

import org.json.simple.JSONObject;
import [=PackageName].JSONObjectConverter;

import java.time.*;
import java.math.BigInteger;
import java.math.BigDecimal;
import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter @Setter
@NoArgsConstructor
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@Entity
@Table(name = "reportversion")
@IdClass(ReportversionId.class)
public class Reportversion extends AbstractEntity {
	
	private static final long serialVersionUID = 1L;
	
	<#if (AuthenticationType!="none" && !UserInput??)>
    @Id
  	@EqualsAndHashCode.Include()
  	@Column(name = "user_id", nullable = false)
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
	@Id
  	@EqualsAndHashCode.Include()
  	@Column(name = "user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", nullable = false)
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>
	
	@Id
	@EqualsAndHashCode.Include()
  	@Column(name = "report_id", nullable = false)
	private Long reportId;
	
	@Basic
  	@Column(name = "ctype", nullable = true, length =255)
  	private String ctype;
	
	@Basic
  	@Column(name = "description", nullable = true, length =255)
  	private String description;

  	@Column(columnDefinition = "TEXT",name = "query", nullable = true, length =255)
  	@Convert(converter= JSONObjectConverter.class)
  	private JSONObject query;
	
	@Basic
  	@Column(name = "report_type", nullable = true, length =255)
  	private String reportType;
	
	@Basic
  	@Column(name = "title", nullable = false, length =255)
  	private String title;
  	
  	@Basic
	@Column(name = "is_refreshed", nullable = true)
	private Boolean isRefreshed;
  	
  	@Id
  	@Column(name = "report_version", nullable = false, length =255)
  	private String reportVersion;
  	
  	<#if IncludeSharing>
  	@Basic
	@Column(name = "is_assigned_by_dashboard" , nullable= false)
  	private Boolean isAssignedByDashboard;
    </#if>

  	@ManyToOne
  	@JoinColumn(name = "report_id", referencedColumnName = "id", insertable = false, updatable = false)
  	private Report report;
  	
    <#if (AuthenticationType!="none" && !UserInput??)>
    @ManyToOne
	@JoinColumn(name = "user_id",referencedColumnName="id", insertable=false, updatable=false)
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i = PrimaryKeys?size>
	<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)>
	<#if i ==1>
	@ManyToOne
	<#list PrimaryKeys as key,value>
	@JoinColumn(name = "user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>",referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", insertable=false, updatable=false)
	<#break>
	</#list>
	<#else>
	@ManyToOne(fetch=FetchType.LAZY, cascade=CascadeType.MERGE)
  	@JoinColumns({
	<#list PrimaryKeys as key,value>
	@JoinColumn(name="user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", columnDefinition="[=value]", referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", insertable=false, updatable=false)<#sep>,
	</#list>})
	</#if>
	<#else>
	@ManyToOne
	<#list PrimaryKeys as key,value>
	@JoinColumn(name = "user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>",referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", insertable=false, updatable=false)
	<#break>
	</#list>
	</#if>
	</#if>
	private [=AuthenticationTable] [=AuthenticationTable?uncap_first];

<#--  	@PreRemove-->
<#--    private void dismissParent() {-->
<#--  		//SYNCHRONIZING THE OTHER SIDE OF RELATIONSHIP-->
<#--  		if(this.[=AuthenticationTable?uncap_first] != null) {-->
<#--  			this.[=AuthenticationTable?uncap_first].removeReportversions(this);-->
<#--  	        this.[=AuthenticationTable?uncap_first] = null;	-->
<#--  		}-->
<#--  		-->
<#--  		if(this.report != null) {-->
<#--  			this.report.removeReportversion(this);-->
<#--  	        this.report = null;	-->
<#--  		}-->
<#--        -->
<#--    }-->

}
