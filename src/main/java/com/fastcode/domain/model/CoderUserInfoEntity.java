package com.fastcode.domain.model;

import javax.persistence.Basic;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.ManyToOne;
import javax.persistence.OneToOne;
import javax.persistence.Table;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "coder_user_info", schema = "sample")
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class CoderUserInfoEntity extends AbstractEntity{

	@Basic
	@Column(name = "coder_user_token", length = 64)
	private String coderUserToken;

	@Basic
	@Column(name = "coder_user_id", length = 64)
	private String coderUserId;
	
	@Basic
	@Column(name = "coder_workspace_id", length = 64)
	private String coderWorkspaceId;

	@Id
	@EqualsAndHashCode.Include()
	@Basic
	@Column(name = "userId", nullable = false)
	private Long userId;

	@OneToOne
	@JoinColumn(name = "userId", insertable = false, updatable = false)
	private UserEntity user;
	
	@ManyToOne
	@JoinColumn(name = "tenantId")
	private OrganizationEntity organization;

}
