package com.fastcode.entitycodegen;

import java.util.ArrayList;
import java.util.List;

import org.springframework.stereotype.Component;

import lombok.Getter;
import lombok.Setter;

@Component
@Getter @Setter
public class RelationDetails {

	private String cName;
	private String relation;
	private String joinTable;
	private String joinTableAnno;
	private String eName;
	private String eModuleName;
	private String fName;
//	String joinColSetFieldNamet;
//	String joinEntityField;
	private Boolean isParent=false;
	private List<JoinDetails> joinDetails = new ArrayList<JoinDetails>();
	private List<FieldDetails> fDetails = new ArrayList<>();

	public String getcName() {
		return cName;
	}

	public void setcName(String cName) {
		this.cName = cName;
	}

	public String geteName() {
		return eName;
	}

	public void seteName(String eName) {
		this.eName = eName;
	}

	public String getfName() {
		return fName;
	}

	public void setfName(String fName) {
		this.fName = fName;
	}

	public List<FieldDetails> getfDetails() {
		return fDetails;
	}

	public void setfDetails(List<FieldDetails> fDetails) {
		this.fDetails = fDetails;
	}

	public String geteModuleName() {
		return eModuleName; 
	}

	public void seteModuleName(String eModuleName) {
		this.eModuleName = eModuleName;
	}

	public RelationDetails() {
		
	}
	
	public RelationDetails(String cName, String relation, String joinTableAnno, String eName, String eModuleName,
			String fName, Boolean isParent, List<JoinDetails> joinDetails, List<FieldDetails> fDetails) {
		super();
		this.cName = cName;
		this.relation = relation;
		this.joinTableAnno = joinTableAnno;
		this.eName = eName;
		this.eModuleName = eModuleName;
		this.fName = fName;
		this.isParent = isParent;
		this.joinDetails = joinDetails;
		this.fDetails = fDetails;
	}

}
