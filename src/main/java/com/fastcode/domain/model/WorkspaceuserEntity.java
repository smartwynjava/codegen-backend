package com.fastcode.domain.model;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.Id;
import javax.persistence.IdClass;
import javax.persistence.JoinColumn;
import javax.persistence.ManyToOne;
import javax.persistence.Table;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "Workspaceuser", schema = "sample")
@IdClass(WorkspaceuserId.class)
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class WorkspaceuserEntity extends AbstractEntity {
	
	@Override
	public int hashCode() {
		final int prime = 31;
		int result = super.hashCode();
		result = prime * result + ((userId == null) ? 0 : userId.hashCode());
		result = prime * result + ((workspaceId == null) ? 0 : workspaceId.hashCode());
		return result;
	}

	@Override
    public boolean equals(Object o) {
        if (this == o) return true;
 
        if (!(o instanceof WorkspaceuserEntity))
            return false;
 
       WorkspaceuserEntity other = (WorkspaceuserEntity) o;
 
        return workspaceId  != null &&
        		workspaceId .equals(other.getWorkspaceId ()) &&
        				userId  != null &&
                		userId .equals(other.getUserId ());
    }
	
	@Id
	@EqualsAndHashCode.Include()
  	@Column(name = "workspaceId", nullable = false)
	private Long workspaceId;
	
	@Id
	@EqualsAndHashCode.Include()
  	@Column(name = "userId", nullable = false)
  	private Long userId;


  	@ManyToOne
  	@JoinColumn(name = "workspaceId", insertable=false, updatable=false)
  	private WorkspaceEntity workspace;
 
  	
  	@ManyToOne
  	@JoinColumn(name = "userId", insertable=false, updatable=false)
  	private UserEntity user;
  
}
