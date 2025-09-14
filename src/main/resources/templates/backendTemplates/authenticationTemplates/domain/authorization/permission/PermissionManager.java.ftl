package [=PackageName].domain.authorization.permission;

import [=PackageName].domain.irepository.IPermissionRepository;
import [=PackageName].domain.model.PermissionEntity;
import com.querydsl.core.types.Predicate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;
import java.util.Optional;

@Component("permissionManager")
public class PermissionManager implements IPermissionManager {

    @Autowired
    @Qualifier("permissionRepository")
    private IPermissionRepository  _permissionRepository;
   
	public PermissionEntity create(PermissionEntity permission) {

		return _permissionRepository.save(permission);
	}

	public void delete(PermissionEntity permission) {

		_permissionRepository.delete(permission);	
	}

	public PermissionEntity update(PermissionEntity permission) {

		return _permissionRepository.save(permission);
	}

	public PermissionEntity findById(Long  permissionId)
    {
    	Optional<PermissionEntity> dbPermission= _permissionRepository.findById(permissionId);
		if(dbPermission.isPresent()) {
			PermissionEntity existingPermission = dbPermission.get();
		    return existingPermission;
		} else {
		    return null;
		}
     //  return _permissionRepository.findById(permissionId.longValue());

	}

	public Page<PermissionEntity> findAll(Predicate predicate, Pageable pageable) {

		return _permissionRepository.findAll(predicate,pageable);
	}

    public PermissionEntity findByPermissionName(String permissionName) {
        return _permissionRepository.findByPermissionName(permissionName);
 
    }
}
