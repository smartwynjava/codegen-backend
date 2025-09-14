package com.fastcode.application.applicationuser;

import java.util.List;
import java.util.Map;

import com.fastcode.domain.model.ApplicationuserId;
import com.fastcode.domain.model.QApplicationuserEntity;
import com.querydsl.core.BooleanBuilder;

import org.springframework.data.domain.Pageable;
import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchFields;
import com.fastcode.application.applicationuser.dto.*;

public interface IApplicationuserAppService {

	public CreateApplicationuserOutput create(CreateApplicationuserInput applicationuser);
	
	public Boolean grantAccess(CreateApplicationuserInput input) throws Exception;
	
	public String grantApplicationAccessToUsers(List<CreateApplicationuserInput> input) throws Exception;
    
    public void delete(ApplicationuserId applicationuserId );
    
    public Boolean revokeAccess(CreateApplicationuserInput input) throws Exception;
    
    public String revokeApplicationAccessToUsers(List<CreateApplicationuserInput> input) throws Exception;

    public UpdateApplicationuserOutput update(ApplicationuserId applicationuserId , UpdateApplicationuserInput input);

    public FindApplicationuserByIdOutput findById(ApplicationuserId applicationuserId );

    public List<FindApplicationuserByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception;
	
    public GetUserOutput getUser(ApplicationuserId applicationuserId );
    
    public GetApplicationOutput getApplication(ApplicationuserId applicationuserId );
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;
    
    public BooleanBuilder searchAllProperties(QApplicationuserEntity applicationuser,String value,String operator);
    
    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchSpecificProperty(QApplicationuserEntity applicationuser,List<String> list,String value,String operator);
    
    public BooleanBuilder searchKeyValuePair(QApplicationuserEntity applicationuser, Map<String,SearchFields> map,Map<String,String> joinColumns);

    public ApplicationuserId parseApplicationuserKey(String keysString);
    
}
