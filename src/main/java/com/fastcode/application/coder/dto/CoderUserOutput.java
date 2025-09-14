package com.fastcode.application.coder.dto;

import java.util.Date;
import java.util.List;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CoderUserOutput {
    String id;
    String name;
    String username;
    String email;
    String dotfiles_git_uri;
    List<String> roles;
    String status;
    String decomissioned;
    String avatar_hash;
    Date key_regenerated_at;
    Date created_at;
    Date updated_at;
    Boolean temporary_password;
    String login_type;
    Date relatime;
}