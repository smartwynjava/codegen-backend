package com.fastcode.entitycodegen;

import java.io.*;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.commons.logging.LoggingHelper;

@Component
public class BaseAppGen {
	
    @Autowired
	private LoggingHelper logHelper;
    
    private static ProcessBuilder builder = null;

    public Boolean CompileApplication(String destDirectory)  { 

    	boolean isWindows = System.getProperty("os.name").toLowerCase().startsWith("windows");

    	String[] builderCommand;
    	if (isWindows) {  
    		builderCommand = new String[] { "cmd.exe", "/c", "mvn" + " clean" };
    	} else {
    		builderCommand = new String[] { "sh", "-c", "mvn" + " clean" };
    	}

    	try {
    		if(runProcess(builderCommand, destDirectory,true) == null) {
    			return false;
    		}

    		builderCommand = isWindows ? new String[] { "cmd.exe", "/c", "mvn" + " compile" }
    		: new String[] { "sh", "-c", "mvn" + " compile" };

    		if(runProcess(builderCommand, destDirectory,true) == null) {
    			return false;
    		}
    		return true;
    	}
    	catch(Exception ex){
    		logHelper.getLogger().error("Compilation error ", ex.getMessage());
    		return false;
    	}
    }
    
    public String runProcess(String[] command, String path, Boolean writeOutput) {
    	try {
			if (builder == null)
				builder = new ProcessBuilder();

			File cmdDirectory = new File(path);
			
			builder.command(command);
			builder.directory(cmdDirectory);
			builder.redirectErrorStream(true);
			Process process=builder.start(); 
			
			StringBuilder outputValue = new StringBuilder();
			BufferedReader br;
			br = new BufferedReader(new InputStreamReader(process.getInputStream()));

			String line;
			boolean failed = false;
			while ((line = br.readLine()) != null) {
				if(line.startsWith("[ERROR]")) {
					failed = true;
				}
				if (writeOutput) {
					System.out.println(line);
				}
				outputValue.append(line);
				outputValue.append("\n");
			}
			int exitCode = 0;
			exitCode = process.waitFor();
			assert exitCode == 0;
			if(failed) {
				return null;
			}
			return outputValue.toString().trim();
			
		} catch (IOException e) {
			logHelper.getLogger().error("Error while executing command ", e.getMessage());
			throw new InternalError(e);
		} catch (InterruptedException e) {
			logHelper.getLogger().error("Interrupted Exception : ", e.getMessage());
			throw new InternalError(e);
		}

    } 

//    /*
//     * dir="/Users/getachew/fc/exer" a="sdemo" g="com.nfinity" d="web,data-jpa"
//     */
//    public Boolean CreateBaseApplication(String directory, String appName, String groupId, String dependency,
//            boolean overRide, String otherOptions) {
//       
//    	boolean isWindows = System.getProperty("os.name").toLowerCase().startsWith("windows");
//        String cliCommand = " -b=2.2.5.RELEASE " + "-packaging=war "+"-a=" + appName + " -g=" + groupId + " -d=" + dependency + " " + otherOptions + " "
//                + appName;
//        System.out.println("Command " + cliCommand);
//        String[] builderCommand;
//        if (isWindows) {
//            builderCommand = new String[] { "cmd.exe", "/c", "spring" + " init" + cliCommand };
//        } else {
//            builderCommand = new String[] { "sh", "-c", "spring" + " init" + cliCommand };
//        }
//        String cmdDirectory;
//        if (!directory.isEmpty()) {
//            cmdDirectory = directory;
//        } else {
//            cmdDirectory = System.getProperty("user.home");
//        }
//
//        try {
//            File destDir = new File(cmdDirectory + "/" + appName);
//         
//            if (destDir.exists() && overRide)
//            {
//                FileSystemUtils.deleteRecursively(destDir);
//            }
//
//            commandUtils.runProcess(builderCommand, cmdDirectory,true);
//
//           return CompileApplication(destDir.getPath());
//            
//          
//
//        } catch (Exception e) {
//        	logHelper.getLogger().error("Unable to generate base application ", e.getMessage());
//        	return false;
//        }
//
//    }

}