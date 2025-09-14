package [=PackageName].domain.dashboardversion;

import [=PackageName].domain.dashboard.Dashboard;
import [=PackageName].domain.dashboardversionreport.Dashboardversionreport;
import [=EntityPackage].domain.core.abstractentity.AbstractEntity;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import java.util.HashSet;
import java.util.Set;

import javax.persistence.*;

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
@Table(name = "dashboardversion")
@IdClass(DashboardversionId.class)
public class Dashboardversion extends AbstractEntity {
	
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
  	@Column(name = "dashboard_id", nullable = false)
  	private Long dashboardId;
  	
  	@Id
  	@EqualsAndHashCode.Include()
  	@Column(name = "dashboard_version", nullable = false, length =255)
  	private String dashboardVersion;
	
	@Basic
  	@Column(name = "description", nullable = true, length =255)
	private String description;
	
  	@Basic
  	@Column(name = "title", nullable = false, length =255)
  	private String title;
  	
  	@Basic
	@Column(name = "is_refreshed", nullable = true)
	private Boolean isRefreshed;
  	
  	@ManyToOne
  	@JoinColumn(name = "dashboard_id", insertable = false, updatable = false)
  	private Dashboard dashboard;

  	<#if (AuthenticationType!="none" && !UserInput??)>
    @ManyToOne
	@JoinColumn(name = "user_id",referencedColumnName="id", insertable=false, updatable=false)
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i = PrimaryKeys?size>
	<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)>
	<#if i ==1>
	@ManyToOne
	<#list PrimaryKeys as key,value>
	@JoinColumn(name = "user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>",referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]]<#else>[=key]</#if>", insertable=false, updatable=false)
	<#break>
	</#list>
	<#else>
	@ManyToOne(fetch=FetchType.LAZY, cascade=CascadeType.MERGE)
  	@JoinColumns({
	<#list PrimaryKeys as key,value>
	@JoinColumn(name="user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", columnDefinition="[=value]", referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]]<#else>[=key]</#if>", insertable=false, updatable=false)<#sep>,
	</#list>})
	</#if>
	<#else>
	@ManyToOne
	<#list PrimaryKeys as key,value>
	@JoinColumn(name = "user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>",referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]]<#else>[=key]</#if>", insertable=false, updatable=false)
	<#break>
	</#list>
	</#if>
	</#if>
	private [=AuthenticationTable] [=AuthenticationTable?uncap_first];
  	
  	@OneToMany(mappedBy = "dashboardversionEntity", cascade = CascadeType.ALL) 
  	private Set<Dashboardversionreport> dashboardversionreportSet = new HashSet<Dashboardversionreport>(); 
  	
  	public void addDashboardversionreport(Dashboardversionreport dashboardversionreport) {
  		dashboardversionreportSet.add(dashboardversionreport);
  		dashboardversionreport.setDashboardversionEntity(this);
	}

	public void removeDashboardversionreport(Dashboardversionreport dashboardversionreport) {
		dashboardversionreportSet.remove(dashboardversionreport);
		dashboardversionreport.setDashboardversionEntity(null);
	}
<#--  	@PreRemove-->
<#--  	private void dismissParent() {-->
<#--  		//SYNCHRONIZING THE OTHER SIDE OF RELATIONSHIP-->
<#--  		if(this.[=AuthenticationTable?uncap_first] != null) {-->
<#--  			this.[=AuthenticationTable?uncap_first].removeDashboardversions(this);-->
<#--  			this.[=AuthenticationTable?uncap_first] = null;-->
<#--  		}-->
<#--  		if(this.dashboard != null) {-->
<#--  			this.dashboard.removeDashboardversion(this);-->
<#--  			this.dashboard = null;-->
<#--  		}-->
<#--  	}-->

}
