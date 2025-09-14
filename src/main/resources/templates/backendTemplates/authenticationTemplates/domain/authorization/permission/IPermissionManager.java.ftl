package [=PackageName].domain.authorization.permission;

import com.querydsl.core.types.Predicate;
import org.springframework.stereotype.Component;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import [=PackageName].domain.model.PermissionEntity;

@Component("permissionManager")
public interface IPermissionManager {
    
    public PermissionEntity create(PermissionEntity user);

    public void delete(PermissionEntity user);

    public PermissionEntity update(PermissionEntity user);

    public PermissionEntity findById(Long permissionId);

    public Page<PermissionEntity> findAll(Predicate predicate, Pageable pageable);

    public PermissionEntity findByPermissionName(String permissionName);
}
