package [=PackageName].domain.emailattachments;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import [=PackageName].domain.emailattachments.EmailAttachments;

@Repository
public interface EmailAttachmentsRepository extends JpaRepository<EmailAttachments, Long> {

}
