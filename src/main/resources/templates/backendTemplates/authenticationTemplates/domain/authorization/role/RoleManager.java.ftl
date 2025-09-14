package [=PackageName].domain.authorization.role;

import java.util.Optional;
import [=PackageName].domain.model.RoleEntity;
import [=PackageName].domain.irepository.IRolepermissionRepository;
import [=PackageName].domain.irepository.IRoleRepository;
import com.querydsl.core.types.Predicate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;

@Component("roleManager")
public class RoleManager implements IRoleManager {

    @Autowired
    @Qualifier("roleRepository")
    private IRoleRepository  _roleRepository;
    
	public RoleEntity create(RoleEntity role) {

		return _roleRepository.save(role);
	}

	public void delete(RoleEntity role) {

		_roleRepository.delete(role);	
	}

	public RoleEntity update(RoleEntity role) {

		return _roleRepository.save(role);
	}
	
	// Internal Operations
	public RoleEntity findByRoleName(String roleName) {
		return _roleRepository.findByRoleName(roleName);
	}

	public RoleEntity findById(Long  roleId)
    {
    	Optional<RoleEntity> dbRole= _roleRepository.findById(roleId);
		if(dbRole.isPresent()) {
			RoleEntity existingRole = dbRole.get();
		    return existingRole;
		} else {
		    return null;
		}
	}

	public Page<RoleEntity> findAll(Predicate predicate, Pageable pageable) {

		return _roleRepository.findAll(predicate,pageable);
	}

}
