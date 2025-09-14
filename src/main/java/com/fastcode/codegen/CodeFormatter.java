package com.fastcode.codegen;

import java.io.File;
import java.io.FileNotFoundException;
import java.io.PrintWriter;
import java.nio.charset.StandardCharsets;
import java.util.Collection;

import org.apache.commons.io.FileUtils;
import org.apache.commons.io.filefilter.DirectoryFileFilter;
import org.apache.commons.io.filefilter.RegexFileFilter;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.commons.logging.LoggingHelper;
import com.google.googlejavaformat.java.RemoveUnusedImports;

@Component
public class CodeFormatter {
	
	@Autowired
	private CommandUtils commandUtils;
	
	@Autowired
	private LoggingHelper logHelper;

	public void formatCode(GenerationInfo info) throws Exception {
		String destinationPath = info.getDestinationPath() + "/" + info.getName();
		String frontendPath = destinationPath + "/" + info.getArtifactId() + "Client";
		String backendPath = destinationPath + "/" + info.getArtifactId() + "/src";
		if (info.getGenerationType().equalsIgnoreCase("all")) {
			formatFrontend(frontendPath);
		}
		formatBackend(backendPath);
	}

	public void formatFrontend(String destination) {
//		if (!dependenciesIdentifier.isPrettierInstalled()) {
//			String command = "npm install prettier -g";
//			String result = commandUtils.runProcess(command, destination);
//		}
		
		String command = "prettier ./ -w --single-quote --jsx-bracket-same-line --print-width=120";
		String result = commandUtils.runProcess(command, destination);
	}

	public void formatBackend(String destination) {
//		if (!dependenciesIdentifier.isPrettierJavaPluginInstalled()) {
//			String command = "npm install prettier-plugin-java -g";
//			String result = commandUtils.runProcess(command, destination);
//		}
		removeExtraImports(destination);
		String command = "prettier ./ -w --print-width=120 --tab-width=4";
		String result = commandUtils.runProcess(command, destination);
	}
	
	public void removeExtraImports(String destination) {
		Collection<File> fileList = FileUtils.listFilesAndDirs(
				new File(destination),
				new RegexFileFilter("^(.*(java))"), 
				DirectoryFileFilter.DIRECTORY
				);
		
		for(File file: fileList) {
			if (file.isFile()) {
				try {
					String content = FileUtils.readFileToString(file, StandardCharsets.UTF_8);
					content = RemoveUnusedImports.removeUnusedImports(content);
					try (PrintWriter writer = new PrintWriter(file)) {
						writer.println(content);
					} catch (FileNotFoundException e) {
						logHelper.getLogger().error("File Not Found Exception " + file.getName() +": ", e.getMessage());
					}
		
				} catch (Exception e) {
					logHelper.getLogger().error("Unable to read File " + file.getName() +" : ", e.getMessage());
				}
			}
		}
	}
}
