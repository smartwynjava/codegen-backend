package com.fastcode.application.coder.dto;

import java.util.List;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CoderImageTag {
	String created_at;
	String hash_last_updated_at;
	String image_id;
	String latest_hash;
	CoderOsRelease os_release;
    String tag;
    String updated_at;
    List<CoderWorkspaceOutput> workspaces;
}
