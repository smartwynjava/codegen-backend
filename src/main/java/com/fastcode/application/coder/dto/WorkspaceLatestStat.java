package com.fastcode.application.coder.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class WorkspaceLatestStat {
    String container_status;
    Long cpu_total;
    Long cpu_usage;
    Long disk_total;
    Long disk_used;
    String last_online;
    Long memory_total;
    Long memory_usage;
    String reason;
    String stat_error;
    String time;
  }
