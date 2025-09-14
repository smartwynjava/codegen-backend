DROP SCHEMA IF EXISTS timesheet CASCADE;
CREATE SCHEMA IF NOT EXISTS timesheet;

CREATE TABLE timesheet.customer (
    customerid bigint NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name character varying(255) NOT NULL,
    description character varying(255),
    isactive boolean NOT NULL
);

CREATE TABLE timesheet.project (
    id bigint NOT NULL AUTO_INCREMENT PRIMARY KEY,
    customerid bigint NOT NULL,
    name character varying(255) NOT NULL,
    description character varying(255),
    startdate date NOT NULL,
    enddate date NOT NULL,
    FOREIGN KEY (customerid) REFERENCES timesheet.customer(customerid)
);

CREATE TABLE timesheet.task (
    id bigint NOT NULL AUTO_INCREMENT PRIMARY KEY,
    projectid bigint,
    name character varying(255) NOT NULL,
    description character varying(255),
    isactive boolean NOT NULL,
    FOREIGN KEY (projectid) REFERENCES timesheet.project(id)
);

CREATE TABLE timesheet.timeofftype (
    id bigint NOT NULL AUTO_INCREMENT PRIMARY KEY,
    typename character varying(255) NOT NULL
);

CREATE TABLE timesheet.timesheetstatus (
    id bigint NOT NULL AUTO_INCREMENT PRIMARY KEY,
    statusname character varying(255) NOT NULL
);

CREATE TABLE timesheet.users (
    id bigint NOT NULL AUTO_INCREMENT PRIMARY KEY,
    emailaddress character varying(255) NOT NULL,
    firstname character varying(255) NOT NULL,
    isactive boolean NOT NULL,
    lastname character varying(255) NOT NULL,
    password character varying(255) NOT NULL,
    username character varying(255) NOT NULL,
    join_date date
);

CREATE TABLE timesheet.timesheet (
    id bigint NOT NULL AUTO_INCREMENT PRIMARY KEY,
    userid bigint NOT NULL,
    timesheetstatusid bigint NOT NULL,
    periodendingdate date NOT NULL,
    notes character varying(255),
    periodstartingdate date NOT NULL,
    FOREIGN KEY (timesheetstatusid) REFERENCES timesheet.timesheetstatus(id),
    FOREIGN KEY (userid) REFERENCES timesheet.users(id)
);

CREATE TABLE timesheet.timesheetdetails (
    id bigint NOT NULL AUTO_INCREMENT PRIMARY KEY,
    taskid bigint,
    timesheetid bigint NOT NULL,
    timeofftypeid bigint,
    workdate date NOT NULL,
    hours numeric,
    notes character varying(255),
    FOREIGN KEY (taskid) REFERENCES timesheet.task(id),
    FOREIGN KEY (timeofftypeid) REFERENCES timesheet.timeofftype(id),
    FOREIGN KEY (timesheetid) REFERENCES timesheet.timesheet(id)
);

CREATE TABLE timesheet.usertask (
    userid bigint NOT NULL,
    taskid bigint NOT NULL,
    CONSTRAINT pk_timesheet_usertask PRIMARY KEY (userid, taskid),
    FOREIGN KEY (userid) REFERENCES timesheet.users(id),
    FOREIGN KEY (taskid) REFERENCES timesheet.task(id)
);
