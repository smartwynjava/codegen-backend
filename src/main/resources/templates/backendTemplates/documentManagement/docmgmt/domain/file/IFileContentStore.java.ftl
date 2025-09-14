package [=DocmgmtPackageName].domain.file;

import [=DocmgmtPackageName].domain.file.File;
import org.springframework.content.commons.repository.ContentStore;
import org.springframework.content.rest.StoreRestResource;

@StoreRestResource(path="file")
public interface IFileContentStore extends ContentStore<File, String> {

}
