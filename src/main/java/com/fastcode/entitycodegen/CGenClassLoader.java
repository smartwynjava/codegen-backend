package com.fastcode.entitycodegen;

import java.io.*;
import java.net.MalformedURLException;
import java.net.URL;
import java.net.URLClassLoader;
import java.nio.file.*;
import java.nio.file.attribute.BasicFileAttributes;
import java.util.*;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.commons.logging.LoggingHelper;

@Component
public class CGenClassLoader extends ClassLoader {
	
	 @Autowired
	 private LoggingHelper logHelper;
	 
	public  Map<String,String> retrieveClasses(Path rootDir, String packageName) throws IOException{
		Map<String,String> classFiles = new HashMap<String,String>();
		String packagePath =packageName==null? "" : packageName.replace('.', '/');
		Files.walkFileTree(rootDir, new SimpleFileVisitor<Path>() {
			@Override 
			public FileVisitResult visitFile(
					Path file,
					BasicFileAttributes attrs) throws IOException { 

				String filePath = file.toString().replace('\\', '/');
				if(filePath.endsWith(".class") && (packagePath.isEmpty() || filePath.contains(packagePath)))
				{
					
					String qualifiedName =packagePath.isEmpty()? filePath.replace(rootDir.toString().replace('\\', '/') + "/" ,""):
						filePath.substring(filePath.indexOf(packagePath));      
					qualifiedName = qualifiedName.replace(".class","").replace("/",".");  
			
					classFiles.put(qualifiedName,filePath);
				}
			
				return FileVisitResult.CONTINUE;
			}

			@Override
			public FileVisitResult postVisitDirectory(
					Path dir,
					IOException exc) throws IOException {

				return FileVisitResult.CONTINUE;
			}
		});
		return classFiles;
	}
	
	private static URLClassLoader classLoader;
	private String path =".";

	public void setPath(String destinationPath) {
		path = destinationPath;
		
		try {
			classLoader = new URLClassLoader(new URL[]{new File(this.path).toURI().toURL()},Thread.currentThread().getContextClassLoader());
		} catch (MalformedURLException e) {
			logHelper.getLogger().error("Error Occured : ", e.getMessage());
		}
	}

	public ArrayList<Class<?>> findClasses(String packageName) throws ClassNotFoundException {

		try {        
			Map<String,String>  classFiles= retrieveClasses(Paths.get(this.path), packageName);

			ArrayList<Class<?>> classes = new ArrayList<Class<?>>();

			for (Map.Entry<String, String> entry : classFiles.entrySet()) {
				Class<?> cs = classLoader.loadClass( entry.getKey());

				classes.add(cs);
			}
			return classes;
		} catch (NullPointerException x) {
			logHelper.getLogger().error("Null Pointer Exception : ", x.getMessage());
			throw new ClassNotFoundException(packageName + " does not appear to be a valid package (Null pointer exception)");
		} 
		catch (IOException ioex) {
			logHelper.getLogger().error("IO Exception : ", ioex.getMessage());
			throw new ClassNotFoundException("IOException was thrown when trying to get all resources for " + packageName);
		}

	}  

}