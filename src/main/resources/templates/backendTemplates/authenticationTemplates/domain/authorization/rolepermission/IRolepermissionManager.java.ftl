package [=PackageName].domain.authorization.rolepermission;

import com.querydsl.core.types.Predicate;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;
import [=PackageName].domain.model.RolepermissionEntity;
import [=PackageName].domain.model.RolepermissionId;
import [=PackageName].domain.model.PermissionEntity;
import [=PackageName].domain.model.RoleEntity;

@Component("rolepermissionManager")
public interface IRolepermissionManager {

    public RolepermissionEntity create(RolepermissionEntity rolepermission);

    public void delete(RolepermissionEntity rolepermission);

    public RolepermissionEntity update(RolepermissionEntity rolepermission);

    public RolepermissionEntity findById(RolepermissionId rolepermissionId );

    public Page<RolepermissionEntity> findAll(Predicate predicate, Pageable pageable);
   
    public PermissionEntity getPermission(RolepermissionId rolepermissionId );

    public RoleEntity getRole(RolepermissionId rolepermissionId );
  
}
