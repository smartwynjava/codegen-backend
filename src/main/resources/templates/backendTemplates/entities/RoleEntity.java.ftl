package [=PackageName].domain.model;

<#if ReportingModule && IncludeSharing>
import [=PackageName].reporting.domain.model.DashboardroleEntity;
import [=PackageName].reporting.domain.model.ReportroleEntity;
</#if>
import javax.persistence.*;
import java.io.Serializable;
import java.util.HashSet;
import java.util.Set;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.EqualsAndHashCode;

@Entity
@Table(name = "Role")
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class RoleEntity extends AbstractEntity {

	@Id
	@EqualsAndHashCode.Include()
    @Column(name = "id", nullable = false)
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Basic
    @Column(name = "display_name", nullable = false, length = 128)
    private String displayName;
    
    @Basic
    @Column(name = "name", nullable = false, length = 128)
    private String name;
    
    <#if (AuthenticationType == "oidc" && !UserOnly)>
    @Basic
    @Column(name = "scim_id", nullable = false, length = 36, unique = true)
    private String scimId;
    </#if>

    @OneToMany(mappedBy = "role", cascade = CascadeType.ALL) 
    private Set<RolepermissionEntity> rolepermissionsSet = new HashSet<RolepermissionEntity>(); 
    
    public void addRolepermissions(RolepermissionEntity rolepermission) {
        rolepermissionsSet.add(rolepermission);
        rolepermission.setRole(this);
    }
 
    public void removeRolepermissions(RolepermissionEntity rolepermission) {
    	rolepermissionsSet.remove(rolepermission);
        rolepermission.setRole(null);
    }
  
<#if AuthenticationType == "database" || (AuthenticationType != "database" && UserOnly)>
    @OneToMany(mappedBy = "role", cascade = CascadeType.ALL) 
    private Set<[=AuthenticationTable]roleEntity> [=AuthenticationTable?uncap_first]rolesSet = new HashSet<[=AuthenticationTable]roleEntity>();
    
    public void add[=AuthenticationTable]roles([=AuthenticationTable]roleEntity [=AuthenticationTable?uncap_first]role) {
        [=AuthenticationTable?uncap_first]rolesSet.add([=AuthenticationTable?uncap_first]role);
        [=AuthenticationTable?uncap_first]role.setRole(this);
    }
 
    public void remove[=AuthenticationTable]roles([=AuthenticationTable]roleEntity [=AuthenticationTable?uncap_first]role) {
    	[=AuthenticationTable?uncap_first]rolesSet.remove([=AuthenticationTable?uncap_first]role);
        [=AuthenticationTable?uncap_first]role.setRole(null);
    } 
</#if>

<#if ReportingModule && IncludeSharing>
	@OneToMany(mappedBy = "role", cascade = CascadeType.ALL) 
  	private Set<ReportroleEntity> reportrolesSet = new HashSet<ReportroleEntity>(); 
  	
  	@OneToMany(mappedBy = "role", cascade = CascadeType.ALL) 
  	private Set<DashboardroleEntity> dashboardrolesSet = new HashSet<DashboardroleEntity>(); 
  	
    public void addDashboardroles(DashboardroleEntity dashboardrole) {
        dashboardrolesSet.add(dashboardrole);
        dashboardrole.setRole(this);
    }
 
    public void removeDashboardroles(DashboardroleEntity dashboardrole) {
    	dashboardrolesSet.remove(dashboardrole);
        dashboardrole.setRole(null);
    }
    
    public void addReportroles(ReportroleEntity reportrole) {
        reportrolesSet.add(reportrole);
        reportrole.setRole(this);
    }
 
    public void removeReportroles(ReportroleEntity reportrole) {
    	reportrolesSet.remove(reportrole);
        reportrole.setRole(null);
    }
</#if>

}
