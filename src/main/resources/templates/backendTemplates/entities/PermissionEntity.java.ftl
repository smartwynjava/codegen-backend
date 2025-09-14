package [=PackageName].domain.model;

import [=PackageName].domain.model.RoleEntity;
import javax.persistence.*;
import java.io.Serializable;
import java.util.HashSet;
import java.util.Set;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.EqualsAndHashCode;

@Entity
@Table(name = "Permission")
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class PermissionEntity extends AbstractEntity {
    
    @Id
    @EqualsAndHashCode.Include()
    @Column(name = "id", nullable = false)
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Basic
    @Column(name = "name", nullable = false, length = 128,unique = true)
    private String name;
    
    @Basic
    @Column(name = "display_name", nullable = false, length = 128)
    private String displayName;
    
    @OneToMany(mappedBy = "permission", cascade = CascadeType.ALL) 
    private Set<RolepermissionEntity> rolepermissionsSet = new HashSet<RolepermissionEntity>();
    
    public void addRolepermissions(RolepermissionEntity rolepermission) {
		rolepermissionsSet.add(rolepermission);
		rolepermission.setPermission(this);
	}

	public void removeRolepermissions(RolepermissionEntity rolepermission) {
		rolepermissionsSet.remove(rolepermission);
		rolepermission.setPermission(null);
	} 
    <#if AuthenticationType == "database" || (AuthenticationType != "database" && UserOnly)>
    
    @OneToMany(mappedBy = "permission", cascade = CascadeType.ALL) 
    private Set<[=AuthenticationTable]permissionEntity> [=AuthenticationTable?uncap_first]permissionsSet = new HashSet<[=AuthenticationTable]permissionEntity>(); 

	public void add[=AuthenticationTable]permissions([=AuthenticationTable]permissionEntity [=AuthenticationTable?uncap_first]permission) {
		[=AuthenticationTable?uncap_first]permissionsSet.add([=AuthenticationTable?uncap_first]permission);
		[=AuthenticationTable?uncap_first]permission.setPermission(this);
	}

	public void remove[=AuthenticationTable]permissions([=AuthenticationTable]permissionEntity [=AuthenticationTable?uncap_first]permission) {
		[=AuthenticationTable?uncap_first]permissionsSet.remove([=AuthenticationTable?uncap_first]permission);
		[=AuthenticationTable?uncap_first]permission.setPermission(null);
	}
    </#if>
	
	public PermissionEntity(String name, String displayName) {
    	this.name = name;
    	this.displayName = displayName;
    }
}
