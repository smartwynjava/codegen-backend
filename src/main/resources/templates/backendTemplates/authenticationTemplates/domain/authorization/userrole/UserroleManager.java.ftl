package [=PackageName].domain.authorization.[=AuthenticationTable?lower_case]role;

import java.util.Optional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;
import [=PackageName].domain.model.[=AuthenticationTable]roleEntity;
import [=PackageName].domain.model.[=AuthenticationTable]roleId;
import [=PackageName].domain.irepository.I[=AuthenticationTable]Repository;
import [=PackageName].domain.model.[=AuthenticationTable]Entity;
import [=PackageName].domain.irepository.IRoleRepository;
import [=PackageName].domain.model.RoleEntity;
import [=PackageName].domain.irepository.I[=AuthenticationTable]roleRepository;
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.model.[=AuthenticationTable]Id;
</#if>
import com.querydsl.core.types.Predicate;

import java.util.List;

@Component("[=AuthenticationTable?uncap_first]roleManager")
public class [=AuthenticationTable]roleManager implements I[=AuthenticationTable]roleManager {

    @Autowired
    @Qualifier("[=AuthenticationTable?uncap_first]roleRepository")
    private I[=AuthenticationTable]roleRepository  _[=AuthenticationTable?uncap_first]roleRepository;
    
	public [=AuthenticationTable]roleEntity create([=AuthenticationTable]roleEntity [=AuthenticationTable?uncap_first]role) {

		return _[=AuthenticationTable?uncap_first]roleRepository.save([=AuthenticationTable?uncap_first]role);
	}

	public void delete([=AuthenticationTable]roleEntity [=AuthenticationTable?uncap_first]role) {

		_[=AuthenticationTable?uncap_first]roleRepository.delete([=AuthenticationTable?uncap_first]role);	
	}

	public [=AuthenticationTable]roleEntity update([=AuthenticationTable]roleEntity [=AuthenticationTable?uncap_first]role) {

		return _[=AuthenticationTable?uncap_first]roleRepository.save([=AuthenticationTable?uncap_first]role);
	}

	public [=AuthenticationTable]roleEntity findById([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId) {
    	Optional<[=AuthenticationTable]roleEntity> db[=AuthenticationTable]role= _[=AuthenticationTable?uncap_first]roleRepository.findById([=AuthenticationTable?uncap_first]roleId);
		if(db[=AuthenticationTable]role.isPresent()) {
			[=AuthenticationTable]roleEntity existing[=AuthenticationTable]role = db[=AuthenticationTable]role.get();
		    return existing[=AuthenticationTable]role;
		} else {
		    return null;
		}

	}
	
	public List<[=AuthenticationTable]roleEntity> findByRoleId(Long roleId){
		 return _[=AuthenticationTable?uncap_first]roleRepository.findByRoleId(roleId);
	 }
	
	<#if (AuthenticationType!="none" && !UserInput??)>
	public List<[=AuthenticationTable]roleEntity> findBy[=AuthenticationTable]Id(Long [=AuthenticationTable?uncap_first]Id)
	{
		return _[=AuthenticationTable?uncap_first]roleRepository.findBy[=AuthenticationTable]Id([=AuthenticationTable?uncap_first]Id);
	}
	<#elseif AuthenticationType!="none" && UserInput??>
	public List<[=AuthenticationTable]roleEntity> findBy[=AuthenticationTable]Id(<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)>[=AuthenticationTable]Id [=AuthenticationTable?uncap_first]Id<#else><#list PrimaryKeys as key,value><#if key_has_next>[=value?cap_first] [=key?uncap_first],<#else>[=value?cap_first] [=key?uncap_first]</#if></#list></#if>)
	{
	    return _[=AuthenticationTable?uncap_first]roleRepository.findBy[=AuthenticationTable]Id(<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)><#list PrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?uncap_first]Id.get[=key?cap_first](),<#else>[=AuthenticationTable?uncap_first]Id.get[=key?cap_first]()</#if></#list><#else><#list PrimaryKeys as key,value><#if key_has_next>[=key?uncap_first],<#else>[=key?uncap_first]</#if></#list></#if>);
	}
	</#if>

	public Page<[=AuthenticationTable]roleEntity> findAll(Predicate predicate, Pageable pageable) {

		return _[=AuthenticationTable?uncap_first]roleRepository.findAll(predicate,pageable);
	}
  
   //[=AuthenticationTable]
	public [=AuthenticationTable]Entity get[=AuthenticationTable]([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId) {
		
		Optional<[=AuthenticationTable]roleEntity> db[=AuthenticationTable]role= _[=AuthenticationTable?uncap_first]roleRepository.findById([=AuthenticationTable?uncap_first]roleId);
		if(db[=AuthenticationTable]role.isPresent()) {
			[=AuthenticationTable]roleEntity existing[=AuthenticationTable]role = db[=AuthenticationTable]role.get();
		    return existing[=AuthenticationTable]role.get[=AuthenticationTable]();
		} else {
		    return null;
		}
	}
  
   //Role
	public RoleEntity getRole([=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleId) {
		
		Optional<[=AuthenticationTable]roleEntity> db[=AuthenticationTable]role= _[=AuthenticationTable?uncap_first]roleRepository.findById([=AuthenticationTable?uncap_first]roleId);
		if(db[=AuthenticationTable]role.isPresent()) {
			[=AuthenticationTable]roleEntity existing[=AuthenticationTable]role = db[=AuthenticationTable]role.get();
		    return existing[=AuthenticationTable]role.getRole();
		} else {
		    return null;
		}
	}
}
