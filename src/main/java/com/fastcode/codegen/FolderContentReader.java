package com.fastcode.codegen;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.JarURLConnection;
import java.net.URI;
import java.net.URISyntaxException;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.security.CodeSource;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Enumeration;
import java.util.List;
import java.util.jar.JarEntry;
import java.util.jar.JarFile;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;

import org.jboss.vfs.VirtualFile;

import org.apache.commons.io.FileUtils;
import org.apache.commons.io.IOUtils;
import org.apache.commons.io.filefilter.DirectoryFileFilter;
import org.apache.commons.io.filefilter.RegexFileFilter;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.commons.logging.LoggingHelper;

@Component
public class FolderContentReader {

	@Autowired
	private LoggingHelper logHelper;

	public List<String> getFilesFromFolder(String folderPath) {

		try {
			URI uri = FolderContentReader.class.getResource(folderPath+("/")).toURI();
						List<String> list = new ArrayList<String>();
		
			if (uri.getScheme().equals("jar")) {
				list = getFilesFromJar(folderPath); 
			} else {
				Collection<File> files = getFilesFromFileSystem(new File(System.getProperty("user.dir").replace("\\", "/") + "/src/main/resources/"+ folderPath));
				for(File file:files) {
					if(file.isFile())
						list.add(file.getAbsolutePath());
				}
			} 
			return list;

		}
		catch (URISyntaxException e) {
			logHelper.getLogger().error("URI syntax is not valid", e.getMessage());
		}
		return null;
	}

	public Collection<File> getFilesFromFileSystem(File path){
		Collection<File> files = FileUtils.listFilesAndDirs(
				path,
				new RegexFileFilter("^(.*?)"), 
				DirectoryFileFilter.DIRECTORY
				);

		return files;
	}

	public void copyFileFromJar(String fileName , String destinationPath)
	{
		try {
			URI uri;

			uri = FolderContentReader.class.getResource("/" + fileName).toURI();
			if (uri.getScheme().equals("jar")) {
				InputStream inputStream = FolderContentReader.class.getClassLoader().getResourceAsStream("classpath:/"+ fileName); 
				if(inputStream != null)
				{
					Files.copy(inputStream,Paths.get(destinationPath), StandardCopyOption.REPLACE_EXISTING);
				}
			}
			else 
			{
				Files.copy(Paths.get(uri), Paths.get(destinationPath), StandardCopyOption.REPLACE_EXISTING);

			}

		} catch (IOException e) {

			e.printStackTrace();
		}
		catch (URISyntaxException e) {
			logHelper.getLogger().error("URI syntax is not valid", e.getMessage());
		}
	}
	
	public void copyJarResourceToFolder(JarURLConnection jarConnection, File destDir) {

	    try {
	        JarFile jarFile = jarConnection.getJarFile();
           
	        /**
	         * Iterate all entries in the jar file.
	         */
	        for (Enumeration<JarEntry> e = jarFile.entries(); e.hasMoreElements();) {

	            JarEntry jarEntry = e.nextElement();
	            String jarEntryName = jarEntry.getName();
	            String jarConnectionEntryName = jarConnection.getEntryName();

	            /**
	             * Extract files only if they match the path.
	             */
	            if (jarEntryName.startsWith(jarConnectionEntryName)) {

	                String filename = jarEntryName.startsWith(jarConnectionEntryName) ? jarEntryName.substring(jarConnectionEntryName.length()) : jarEntryName;
	                File currentFile = new File(destDir, filename);

	                if (jarEntry.isDirectory()) {
	                    currentFile.mkdirs();
	                } else {
	                    InputStream is = jarFile.getInputStream(jarEntry);
	                    OutputStream out = FileUtils.openOutputStream(currentFile);
	                    IOUtils.copy(is, out);
	                    is.close();
	                    out.close();
	                }
	            }
	        }
	    } catch (IOException e) {
	        e.printStackTrace();
	    }
	}
	
	public void copyFromWarToFolder(VirtualFile virtualFileOrFolder, File targetFolder) throws IOException {
        if (virtualFileOrFolder.isDirectory() && !virtualFileOrFolder.getName().contains(".")) {
            if (targetFolder.getName().equalsIgnoreCase(virtualFileOrFolder.getName())) {
                for (VirtualFile innerFileOrFolder : virtualFileOrFolder.getChildren()) {
                    copyFromWarToFolder(innerFileOrFolder, targetFolder);
                }
            } else {
                File innerTargetFolder = new File(targetFolder, virtualFileOrFolder.getName());
                innerTargetFolder.mkdir();
                for (VirtualFile innerFileOrFolder : virtualFileOrFolder.getChildren()) {
                    copyFromWarToFolder(innerFileOrFolder, innerTargetFolder);
                }
            }
        } else {
            File targetFile = new File(targetFolder, virtualFileOrFolder.getName());
            if (!targetFile.exists() || targetFile.length() != virtualFileOrFolder.getSize()) {
                FileUtils.copyURLToFile(virtualFileOrFolder.asFileURL(), targetFile);
            }
        }
    }
	
	public List<String> getFilesFromJar(String path) {
		CodeSource src = this.getClass().getProtectionDomain().getCodeSource();
		List<String> list = new ArrayList<String>();
		if( src != null ) {
			java.net.URL jar = src.getLocation();
			ZipInputStream zip =null;
			try {
				zip = new ZipInputStream(jar.openStream());
				ZipEntry ze = null;

				while( ( ze = zip.getNextEntry() ) != null ) {
					String entryName = ze.getName();

					if( (entryName.startsWith("BOOT-INF/classes" + path + "/") || entryName.startsWith("WEB-INF/classes" + path + "/")) && entryName.endsWith(".ftl") ) {
						entryName = entryName.replace( "WEB-INF/classes" + path, "");
						list.add(entryName);
					}
				}
			} catch (IOException e) {
				logHelper.getLogger().error("IO Exception Occured while reading files ", e.getMessage());
			} finally
			{
				try {
					zip.close();
				} catch (IOException e) {
					logHelper.getLogger().error("IO Exception Occured while closing stream ", e.getMessage());
					e.printStackTrace();
				}
			}
			
		}
		return list;
	}

}
