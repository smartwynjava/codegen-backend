package [=PackageName].domain.dashboard;

<#if IncludeSharing>
import [=PackageName].domain.dashboardrole.Dashboardrole;
import [=PackageName].domain.dashboarduser.Dashboarduser;
</#if>
import [=PackageName].domain.dashboardversion.Dashboardversion;
import [=EntityPackage].domain.core.abstractentity.AbstractEntity;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import javax.persistence.*;
import java.util.HashSet;
import java.util.Set;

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
@Table(name = "dashboard")
public class Dashboard extends AbstractEntity {

	private static final long serialVersionUID = 1L;

	@Id
	@EqualsAndHashCode.Include()
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "id", nullable = false)
	private Long id;

	@Basic
	@Column(name = "is_published", nullable = false)
	private Boolean isPublished;
    <#if IncludeSharing>
    
	@Basic
	@Column(name = "is_shareable", nullable = false)
	private Boolean isShareable;
	</#if>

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
	@JoinColumn(name="owner_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]]<#else>[=key]</#if>")<#sep>,
	</#list>})
	</#if>
	<#else>
	@ManyToOne
	<#list PrimaryKeys as key,value>
	@JoinColumn(name = "owner_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>")
	<#break>
	</#list>
	</#if>
	</#if>
	private [=AuthenticationTable] [=AuthenticationTable?uncap_first];

	@OneToMany(mappedBy = "dashboard", cascade = CascadeType.ALL) 
	private Set<Dashboardversion> dashboardversionSet = new HashSet<Dashboardversion>(); 

	<#if IncludeSharing>
	@OneToMany(mappedBy = "dashboard", cascade = CascadeType.ALL) 
	private Set<Dashboarduser> dashboarduserSet = new HashSet<Dashboarduser>(); 

	@OneToMany(mappedBy = "dashboard", cascade = CascadeType.ALL) 
	private Set<Dashboardrole> dashboardroleSet = new HashSet<Dashboardrole>(); 

	public void addDashboardrole(Dashboardrole dashboardrole) {
		dashboardroleSet.add(dashboardrole);
		dashboardrole.setDashboard(this);
	}

	public void removeDashboardrole(Dashboardrole dashboardrole) {
		dashboardroleSet.remove(dashboardrole);
		dashboardrole.setDashboard(null);
	}

	public void addDashboarduser(Dashboarduser dashboarduser) {
		dashboarduserSet.add(dashboarduser);
		dashboarduser.setDashboard(this);
	}

	public void removeDashboarduser(Dashboarduser dashboarduser) {
		dashboarduserSet.remove(dashboarduser);
		dashboarduser.setDashboard(null);
	}
	
	</#if>
	public void addDashboardversion(Dashboardversion dashboardversion) {
		dashboardversionSet.add(dashboardversion);
		dashboardversion.setDashboard(this);
	}
	
	public void removeDashboardversion(Dashboardversion dashboardversion) {
		dashboardversionSet.remove(dashboardversion);
		dashboardversion.setDashboard(null);
	}
<#--	@PreRemove-->
<#--	private void dismissParent() {-->
<#--		//SYNCHRONIZING THE OTHER SIDE OF RELATIONSHIP-->
<#--		if(this.[=AuthenticationTable?uncap_first] != null) {-->
<#--			this.[=AuthenticationTable?uncap_first].removeDashboards(this);-->
<#--			this.[=AuthenticationTable?uncap_first] = null;-->

<#--		}-->
<#--	}-->

}





