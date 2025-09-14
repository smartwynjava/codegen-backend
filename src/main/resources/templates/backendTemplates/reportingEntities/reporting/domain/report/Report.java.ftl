package [=PackageName].domain.report;

import [=PackageName].domain.reportversion.Reportversion;
import [=PackageName].domain.dashboardversionreport.Dashboardversionreport;
import [=EntityPackage].domain.core.abstractentity.AbstractEntity;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
<#if IncludeSharing>
import [=PackageName].domain.reportrole.Reportrole;
import [=PackageName].domain.reportuser.Reportuser;
</#if>
import javax.persistence.*;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;

import java.util.HashSet;
import java.util.Set;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter @Setter
@NoArgsConstructor
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@Entity
@Table(name = "report")
public class Report extends AbstractEntity {
	
	private static final long serialVersionUID = 1L;

	@Id
	@EqualsAndHashCode.Include()
  	@GeneratedValue(strategy = GenerationType.IDENTITY)
  	@Column(name = "id", nullable = false)
	private Long id;
  	
  	@Basic
	@Column(name = "is_published", nullable = false)
  	private Boolean isPublished;
  	
  	<#if (AuthenticationType!="none" && !UserInput??)>
    @ManyToOne
	@JoinColumn(name = "owner_id")
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i = PrimaryKeys?size>
	<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)>
	<#if i ==1>
	@ManyToOne
	<#list PrimaryKeys as key,value>
	@JoinColumn(name = "owner_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>")
	<#break>
	</#list>
	<#else>
	@ManyToOne(fetch=FetchType.LAZY, cascade=CascadeType.MERGE)
  	@JoinColumns({
	<#list PrimaryKeys as key,value>
	@JoinColumn(name="owner_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>")<#sep>,
	</#list>})
	</#if>
	<#else>
	<#list PrimaryKeys as key,value>
	@ManyToOne
	@JoinColumn(name = "owner_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>")
	<#break>
	</#list>
	</#if>
	</#if>
	private [=AuthenticationTable] [=AuthenticationTable?uncap_first];
  	
  	@OneToMany(mappedBy = "report", cascade = CascadeType.ALL) 
  	private Set<Reportversion> reportversionSet = new HashSet<Reportversion>(); 
  	
  	@OneToMany(mappedBy = "report", cascade = CascadeType.ALL) 
  	private Set<Dashboardversionreport> reportdashboardSet = new HashSet<Dashboardversionreport>(); 
  	
  	<#if IncludeSharing>
  	@OneToMany(mappedBy = "report", cascade = CascadeType.ALL) 
  	private Set<Reportuser> reportuserSet = new HashSet<Reportuser>(); 
  	
  	@OneToMany(mappedBy = "report", cascade = CascadeType.ALL) 
  	private Set<Reportrole> reportroleSet = new HashSet<Reportrole>(); 
  	
  	public void addReportuser(Reportuser reportUser) {
  		reportuserSet.add(reportUser);
  		reportUser.setReport(this);
	}
  	
  	public void removeReportuser(Reportuser reportUser) {
        reportuserSet.remove(reportUser);
        reportUser.setReport(null);
    }
  
  	public void addReportrole(Reportrole reportRole) {
  		reportroleSet.add(reportRole);
  		reportRole.setReport(this);
	}
  	
  	public void removeReportrole(Reportrole reportRole) {
       reportroleSet.remove(reportRole);
       reportRole.setReport(null);
    }
    </#if>
  	
  	public void addReportversion(Reportversion reportVersion) {
  		reportversionSet.add(reportVersion);
  		reportVersion.setReport(this);
	}
  	
  	public void removeReportversion(Reportversion reportVersion) {
        reportversionSet.remove(reportVersion);
        reportVersion.setReport(null);
    }

  	public void addDashboardversionreport(Dashboardversionreport dashboardversionreport) {
  		reportdashboardSet.add(dashboardversionreport);
  		dashboardversionreport.setReport(this);
	}

	public void removeDashboardversionreport(Dashboardversionreport dashboardversionreport) {
		reportdashboardSet.remove(dashboardversionreport);
		dashboardversionreport.setReport(null);
	}
<#--  	-->
<#--  	@PreRemove-->
<#--  	private void dismissParent() {-->
<#--  		//SYNCHRONIZING THE OTHER SIDE OF RELATIONSHIP-->
<#--  		if(this.[=AuthenticationTable?uncap_first] != null) {-->
<#--  			this.[=AuthenticationTable?uncap_first].removeReports(this);-->
<#--  			this.[=AuthenticationTable?uncap_first] = null;-->
<#--  		}-->
<#--  	}-->

}

  
      


