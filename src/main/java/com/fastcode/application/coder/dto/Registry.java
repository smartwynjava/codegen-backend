package com.fastcode.application.coder.dto;

import java.util.Date;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class Registry {
	String id;
    String organization_id;
    String friendly_name;
    String registry;
    Date created_at;
    Date updated_at;
}
