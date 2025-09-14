package com.fastcode.application.coder.dto;

import java.util.List;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CoderWorkspaceOutput {
	
	  int auto_off_threshold;
	  Boolean autostart_enabled;
	  int cpu_cores;
	  String created_at;
	  int disk_gb;
	  int gpus;
	  String id;
	  String image_digest;
	  String image_id;
	  String image_tag;
	  String last_built_at;
	  String last_connection_at;
	  String last_opened_at;
	  WorkspaceLatestStat latest_stat;
	  int memory_gb;
	  String name;
	  String namespace;
	  String organization_id;
	  List<WorkspaceRebuildMessage> rebuild_messages;
	  String resource_pool_id;
	  String state;
	  String template_version_id;
	  String updated_at;
	  Boolean updating;
	  Boolean use_container_vm;
	  String user_id;
	  String username;

}
