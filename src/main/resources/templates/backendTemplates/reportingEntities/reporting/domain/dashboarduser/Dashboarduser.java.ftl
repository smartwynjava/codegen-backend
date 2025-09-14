package [=PackageName].domain.dashboarduser;

import [=PackageName].domain.dashboard.Dashboard;
import [=EntityPackage].domain.core.abstractentity.AbstractEntity;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import javax.persistence.*;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter @Setter
@NoArgsConstructor
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@Entity
@Table(name = "dashboarduser")
@IdClass(DashboarduserId.class)
public class Dashboarduser extends AbstractEntity {
	
	private static final long serialVersionUID = 1L;
	
	@Id
	@EqualsAndHashCode.Include()
  	@Column(name = "dashboard_id", nullable = false)
	private Long dashboardId;
  	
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
  	@Basic
	@Column(name = "editable", nullable = false)
  	private Boolean editable;
	
	@Basic
	@Column(name = "is_resetted", nullable = false)
	private Boolean isResetted;

	@Basic
	@Column(name = "is_refreshed", nullable = false)
	private Boolean isRefreshed;

	@Basic
	@Column(name = "owner_sharing_status", nullable = false)
	private Boolean ownerSharingStatus;

	@Basic
	@Column(name = "recipient_sharing_status", nullable = false)
	private Boolean recipientSharingStatus;

	@Basic
	@Column(name = "is_assigned_by_role", nullable = false)
	private Boolean isAssignedByRole;
	
	@ManyToOne
  	@JoinColumn(name = "dashboard_id", insertable=false, updatable=false)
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
  	
<#--@PreRemove
  	private void dismissParent() {
  	//SYNCHRONIZING THE OTHER SIDE OF RELATIONSHIP
  	if(this.[=AuthenticationTable?uncap_first] != null) {
  	this.[=AuthenticationTable?uncap_first].removeDashboarduser(this);
  	this.[=AuthenticationTable?uncap_first] = null;
  	}

  	if(this.dashboard != null) {
  	this.dashboard.removeDashboarduser(this);
  	this.dashboard = null;
  	}

  	}  -->  	
	
}
