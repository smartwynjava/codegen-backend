package [=PackageName].application.mail;

import java.util.List;
import java.util.Map;

import [=DocmgmtPackageName].domain.file.File;

public interface IEmailService {

    <#if Email>
	void sendMessage(String to, String cc, String bcc, String subject, String htmlContent, List<File> inlineImages, List<File> attachments,Map<Long,byte[]> imageDataSourceMap);

	</#if>
}
