package [=PackageName].domain.authorization.role;

import [=PackageName].domain.model.RoleEntity;
import com.querydsl.core.types.Predicate;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;
import [=CommonModulePackage].search.SearchFields;

import javax.validation.constraints.Positive;

@Component("roleManager")
public interface IRoleManager {

    public RoleEntity create(RoleEntity role);

    public void delete(RoleEntity role);

    public RoleEntity update(RoleEntity role);

    public RoleEntity findById(@Positive(message ="Id should be a positive value") Long roleId);

    public RoleEntity findByRoleName(String roleName);
    
    public Page<RoleEntity> findAll(Predicate predicate, Pageable pageable);

}

