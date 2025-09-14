package com.fastcode.domain.model;

import javax.persistence.*;

import org.json.simple.JSONObject;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "task", schema = "sample")
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class TaskEntity extends AbstractEntity{
	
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
//        if (!(o instanceof TaskEntity))
//            return false;
// 
//        TaskEntity other = (TaskEntity) o;
// 
//        return id != null &&
//               id.equals(other.getId());
//    }

	@Basic
	@Column(name = "description", nullable = true, length =256)
	private String description;
	
	@Id
	@EqualsAndHashCode.Include()
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "id", nullable = false)
	private Long id;
	
	@Basic
	@Column(name = "status", nullable = true, length =256)
	private String status;
	
	@Basic
	@Column(name = "type", nullable = true, length =256)
	private String type;
	
	@Basic
	@Column(name = "subType", nullable = true, length =256)
	private String subType;
	
	@Basic
	@Column(name = "stepName", nullable = true, length =256)
	private String stepName;
	
	@Column(columnDefinition = "TEXT",name = "data", nullable = true)
	@Convert(converter= JSONObjectConverter.class)
	private JSONObject dataObj;
	
	@Column(columnDefinition = "TEXT",name = "response", nullable = true)
	@Convert(converter= JSONObjectConverter.class)
	private JSONObject responseObj;

	@ManyToOne
	@JoinColumn(name = "appId")
	private AppsEntity apps;

	@ManyToOne
	@JoinColumn(name = "tenantId")
	private OrganizationEntity organization;
}





