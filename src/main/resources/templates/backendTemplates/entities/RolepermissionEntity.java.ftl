package [=PackageName].domain.model;

import java.io.Serializable;

import javax.persistence.*;
import java.util.HashSet;
import java.util.Set;
import java.util.Date;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.EqualsAndHashCode;

@Entity
@Table(name = "Rolepermission")
@IdClass(RolepermissionId.class)
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class RolepermissionEntity extends AbstractEntity {

	@Id
	@EqualsAndHashCode.Include()
  	@Column(name = "permission_id", nullable = false)
  	private Long permissionId;
  	
  	@Id
  	@EqualsAndHashCode.Include()
  	@Column(name = "role_id", nullable = false)
  	private Long roleId;
  
  	public RolepermissionEntity(Long permissionId, Long roleId) {
	  	this.roleId = roleId;
	  	this.permissionId = permissionId;
  	}

  	@ManyToOne
  	@JoinColumn(name = "permission_id", insertable=false, updatable=false)
  	private PermissionEntity permission;
 
  	@ManyToOne
  	@JoinColumn(name = "role_id", insertable=false, updatable=false)
  	private RoleEntity role;
 
}

  
      


