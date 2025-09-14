package com.fastcode.application.coder.dto;

import java.util.List;

import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CoderUserCreateInput {
	  String email;
	  String login_type;
	  String name;
	  List<String> organizations;
	  String password;
	  Boolean temporary_password;
	  String username;
}
