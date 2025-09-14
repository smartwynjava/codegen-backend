package com.fastcode.domain.model;

import javax.persistence.Basic;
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
@Table(name = "Applicationuser", schema = "sample")
@IdClass(ApplicationuserId.class)
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class ApplicationuserEntity extends AbstractEntity {
	
	@Id
	@EqualsAndHashCode.Include()
  	@Column(name = "applicationId", nullable = false)
	private Long applicationId;
	
	@Id
  	@Column(name = "userId", nullable = false)
  	private Long userId;
	
  	@Basic
  	@Column(name = "revoked", nullable = false)
  	private Boolean revoked = false;
  	
  	@ManyToOne
  	@JoinColumn(name = "applicationId", insertable=false, updatable=false)
  	private AppsEntity application;
  
  	@ManyToOne
  	@JoinColumn(name = "userId", insertable=false, updatable=false)
  	private UserEntity user;

//	@Override
//	public int hashCode() {
//		final int prime = 31;
//		int result = super.hashCode();
//		result = prime * result + ((applicationId == null) ? 0 : applicationId.hashCode());
//		
//		return result;
//	}
//  	
//	@Override
//    public boolean equals(Object o) {
//        if (this == o) return true;
// 
//        if (!(o instanceof ApplicationuserEntity))
//            return false;
// 
//        ApplicationuserEntity other = (ApplicationuserEntity) o;
// 
//        return applicationId != null &&
//               applicationId.equals(other.getApplicationId());
//    }
 
  	
  
}

