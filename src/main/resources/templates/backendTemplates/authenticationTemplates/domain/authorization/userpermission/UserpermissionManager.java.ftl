package [=PackageName].domain.authorization.[=AuthenticationTable?lower_case]permission;

import java.util.Optional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;
import [=PackageName].domain.model.[=AuthenticationTable]permissionEntity;
import [=PackageName].domain.model.[=AuthenticationTable]permissionId;
import [=PackageName].domain.irepository.I[=AuthenticationTable]Repository;
import [=PackageName].domain.model.[=AuthenticationTable]Entity;
import [=PackageName].domain.irepository.IPermissionRepository;
import [=PackageName].domain.model.PermissionEntity;

import [=PackageName].domain.irepository.I[=AuthenticationTable]permissionRepository;
import com.querydsl.core.types.Predicate;

@Component("[=AuthenticationTable?uncap_first]permissionManager")
public class [=AuthenticationTable]permissionManager implements I[=AuthenticationTable]permissionManager {

    @Autowired
    @Qualifier("[=AuthenticationTable?uncap_first]permissionRepository")
    private I[=AuthenticationTable]permissionRepository  _[=AuthenticationTable?uncap_first]permissionRepository;
    
	public [=AuthenticationTable]permissionEntity create([=AuthenticationTable]permissionEntity [=AuthenticationTable?uncap_first]permission) {

		return _[=AuthenticationTable?uncap_first]permissionRepository.save([=AuthenticationTable?uncap_first]permission);
	}

	public void delete([=AuthenticationTable]permissionEntity [=AuthenticationTable?uncap_first]permission) {

		_[=AuthenticationTable?uncap_first]permissionRepository.delete([=AuthenticationTable?uncap_first]permission);	
	}

	public [=AuthenticationTable]permissionEntity update([=AuthenticationTable]permissionEntity [=AuthenticationTable?uncap_first]permission) {

		return _[=AuthenticationTable?uncap_first]permissionRepository.save([=AuthenticationTable?uncap_first]permission);
	}

	public [=AuthenticationTable]permissionEntity findById([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId ) {
    
    Optional<[=AuthenticationTable]permissionEntity> db[=AuthenticationTable]permission= _[=AuthenticationTable?uncap_first]permissionRepository.findById([=AuthenticationTable?uncap_first]permissionId);
		if(db[=AuthenticationTable]permission.isPresent()) {
			[=AuthenticationTable]permissionEntity existing[=AuthenticationTable]permission = db[=AuthenticationTable]permission.get();
		    return existing[=AuthenticationTable]permission;
		} else {
		    return null;
		}
    
	}

	public Page<[=AuthenticationTable]permissionEntity> findAll(Predicate predicate, Pageable pageable) {

		return _[=AuthenticationTable?uncap_first]permissionRepository.findAll(predicate,pageable);
	}

    //[=AuthenticationTable]
	public [=AuthenticationTable]Entity get[=AuthenticationTable]([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId) {
		
		Optional<[=AuthenticationTable]permissionEntity> db[=AuthenticationTable]permission= _[=AuthenticationTable?uncap_first]permissionRepository.findById([=AuthenticationTable?uncap_first]permissionId);
		if(db[=AuthenticationTable]permission.isPresent()) {
			[=AuthenticationTable]permissionEntity existing[=AuthenticationTable]permission = db[=AuthenticationTable]permission.get();
		    return existing[=AuthenticationTable]permission.get[=AuthenticationTable]();
		} else {
		    return null;
		}

	}
	
   //Permission
	public PermissionEntity getPermission([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId) {
		
		Optional<[=AuthenticationTable]permissionEntity> db[=AuthenticationTable]permission= _[=AuthenticationTable?uncap_first]permissionRepository.findById([=AuthenticationTable?uncap_first]permissionId);
		if(db[=AuthenticationTable]permission.isPresent()) {
			[=AuthenticationTable]permissionEntity existing[=AuthenticationTable]permission = db[=AuthenticationTable]permission.get();
		    return existing[=AuthenticationTable]permission.getPermission();
		} else {
		    return null;
		}
	}
	
}
