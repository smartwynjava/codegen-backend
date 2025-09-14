package com.fastcode.domain.model;

import javax.persistence.*;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.Date;
import java.util.HashSet;
import java.util.Set;

@Entity
@Table(name = "workspace", schema = "sample")
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class WorkspaceEntity extends AbstractEntity {
	
	
	
//	@Override
//	public int hashCode() {
//		final int prime = 31;
//		int result = super.hashCode();
//		result = prime * result + ((id == null) ? 0 : id.hashCode());
//		return result;
//	}
//
//	@Override
//    public boolean equals(Object o) {
//        if (this == o) return true;
// 
//        if (!(o instanceof WorkspaceEntity))
//            return false;
// 
//        WorkspaceEntity other = (WorkspaceEntity) o;
// 
//        return id != null &&
//               id.equals(other.getId());
//    }
	
	@Id
	@EqualsAndHashCode.Include()
	@Column(name = "id", nullable = false)
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Long id;
	
	@Basic
	@Column(name = "name", nullable = false,unique = true, length =255)
	private String name;
	
	@Basic
	@Column(name = "description", nullable = true, length =255)
	private String description;
	
	@Basic
	@Column(name = "createdDate", nullable = false)
	private Date createdDate;

	@ManyToOne
	@JoinColumn(name = "creatorId")
	private UserEntity user;

	@ManyToOne
	@JoinColumn(name = "tenantId")
	private OrganizationEntity organization;

	@OneToMany(mappedBy = "workspace", cascade = CascadeType.ALL)
	private Set<AppsEntity> appsSet = new HashSet<AppsEntity>();

	@OneToMany(mappedBy = "workspace", cascade = CascadeType.ALL)
	private Set<WorkspaceuserEntity> workspaceuserSet = new HashSet<WorkspaceuserEntity>(); 
	
	public void addApps(AppsEntity appsEntity) {
		appsSet.add(appsEntity);
		appsEntity.setWorkspace(this);
	}

	public void removeApps(AppsEntity appsEntity) {
		appsSet.remove(appsEntity);
		appsEntity.setWorkspace(null);
	}

	public void addWorkspaceuser(WorkspaceuserEntity workspaceuser) {
		workspaceuserSet.add(workspaceuser);
		workspaceuser.setWorkspace(this);
	}

	public void removeWorkspaceuser(WorkspaceuserEntity workspaceuser) {
		workspaceuserSet.remove(workspaceuser);
		workspaceuser.setWorkspace(null);
	}
}





