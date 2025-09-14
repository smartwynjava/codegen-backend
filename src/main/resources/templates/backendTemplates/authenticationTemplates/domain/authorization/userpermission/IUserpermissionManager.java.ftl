package [=PackageName].domain.authorization.[=AuthenticationTable?lower_case]permission;

import com.querydsl.core.types.Predicate;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import javax.validation.constraints.Positive;
import [=PackageName].domain.model.[=AuthenticationTable]permissionEntity;
import [=PackageName].domain.model.[=AuthenticationTable]permissionId;
import [=PackageName].domain.model.[=AuthenticationTable]Entity;
import [=PackageName].domain.model.PermissionEntity;
import org.springframework.stereotype.Component;

@Component("[=AuthenticationTable?uncap_first]permissionManager")
public interface I[=AuthenticationTable]permissionManager {

    public [=AuthenticationTable]permissionEntity create([=AuthenticationTable]permissionEntity [=AuthenticationTable?uncap_first]permission);

    public void delete([=AuthenticationTable]permissionEntity [=AuthenticationTable?uncap_first]permission);

    public [=AuthenticationTable]permissionEntity update([=AuthenticationTable]permissionEntity [=AuthenticationTable?uncap_first]permission);

    public [=AuthenticationTable]permissionEntity findById([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId );

    public Page<[=AuthenticationTable]permissionEntity> findAll(Predicate predicate, Pageable pageable);
   
    public [=AuthenticationTable]Entity get[=AuthenticationTable]([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId );
  
    public PermissionEntity getPermission([=AuthenticationTable]permissionId [=AuthenticationTable?uncap_first]permissionId );
  
}
