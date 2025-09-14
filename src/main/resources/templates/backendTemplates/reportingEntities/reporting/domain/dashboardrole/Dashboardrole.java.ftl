package [=PackageName].domain.dashboardrole;

import [=PackageName].domain.dashboard.Dashboard;
import [=EntityPackage].domain.core.abstractentity.AbstractEntity;
import [=EntityPackage].domain.core.authorization.role.Role;
import javax.persistence.*;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter @Setter
@NoArgsConstructor
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@Entity
@Table(name = "dashboardrole")
@IdClass(DashboardroleId.class)
public class Dashboardrole extends AbstractEntity{
	
	private static final long serialVersionUID = 1L;
	
	@Id
	@EqualsAndHashCode.Include()
  	@Column(name = "dashboard_id", nullable = false)
	private Long dashboardId;
	
	@Id
	@EqualsAndHashCode.Include()
  	@Column(name = "role_id", nullable = false)
	private Long roleId;
	
	@Basic
	@Column(name = "editable", nullable = false)
	private Boolean editable;
	
	@Basic
	@Column(name = "owner_sharing_status", nullable = false)
	private Boolean ownerSharingStatus;
	
	@ManyToOne
  	@JoinColumn(name = "dashboard_id", insertable=false, updatable=false)
  	private Dashboard dashboard;
  	
  	@ManyToOne
  	@JoinColumn(name = "role_id", insertable=false, updatable=false)
  	private Role role;
  	
<#--@PreRemove
  	private void dismissParent() {
  	//SYNCHRONIZING THE OTHER SIDE OF RELATIONSHIP
  	if(this.dashboard != null) {
  	this.dashboard.removeDashboardrole(this);
  	this.dashboard = null;
  	}

  	if(this.role != null) {
  	this.role.removeDashboardrole(this);
  	this.role = null;
  	}

  	}  -->

}
