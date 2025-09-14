DROP SCHEMA IF EXISTS petclinic CASCADE;
CREATE SCHEMA IF NOT EXISTS petclinic;

CREATE SEQUENCE petclinic.vets_seq increment 1 start 1;

CREATE TABLE IF NOT EXISTS petclinic.vets (
  id INT   NOT NULL DEFAULT NEXTVAL ('petclinic.vets_seq') PRIMARY KEY,
  first_name VARCHAR(30),
  last_name VARCHAR(30)
) ;

CREATE SEQUENCE petclinic.specialties_seq increment 1 start 1;

CREATE TABLE IF NOT EXISTS petclinic.specialties (
  id INT   NOT NULL DEFAULT NEXTVAL ('petclinic.specialties_seq') PRIMARY KEY,
  name VARCHAR(80)
) ;


CREATE TABLE petclinic.vet_specialties
(
    specialty_id integer NOT NULL,
    vet_id integer NOT NULL,
    CONSTRAINT vet_specialties_pkey PRIMARY KEY (specialty_id, vet_id),
    CONSTRAINT fk35uiboyrpfn1bndrr5jorcj0m FOREIGN KEY (specialty_id)
        REFERENCES petclinic.specialties (id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION,
    CONSTRAINT fkby1c0fbaa0byaifi63vt18sx9 FOREIGN KEY (vet_id)
        REFERENCES petclinic.vets (id)
        ON UPDATE NO ACTION
        ON DELETE NO ACTION
);

CREATE SEQUENCE petclinic.types_seq increment 1 start 1;

CREATE TABLE IF NOT EXISTS petclinic.types (
  id INT   NOT NULL DEFAULT NEXTVAL ('petclinic.types_seq') PRIMARY KEY,
  name VARCHAR(80)
) ;


CREATE SEQUENCE petclinic.owners_seq increment 1 start 1;

CREATE TABLE IF NOT EXISTS petclinic.owners (
  id INT   NOT NULL DEFAULT NEXTVAL ('petclinic.owners_seq') PRIMARY KEY,
  first_name VARCHAR(30),
  last_name VARCHAR(30),
  address VARCHAR(255),
  city VARCHAR(80),
  telephone VARCHAR(20)
) ;


CREATE SEQUENCE petclinic.pets_seq increment 1 start 1;

CREATE TABLE IF NOT EXISTS petclinic.pets (
  id INT   NOT NULL DEFAULT NEXTVAL ('petclinic.pets_seq') PRIMARY KEY,
  name VARCHAR(30),
  birth_date DATE,
  type_id INT NOT NULL,
  owner_id INT NOT NULL,
  FOREIGN KEY (owner_id) REFERENCES petclinic.owners(id),
  FOREIGN KEY (type_id) REFERENCES petclinic.types(id)
) ;

CREATE SEQUENCE petclinic.visits_seq increment 1 start 1;

CREATE TABLE IF NOT EXISTS petclinic.visits (
  id INT   NOT NULL DEFAULT NEXTVAL ('petclinic.visits_seq') PRIMARY KEY,
  pet_id INT NOT NULL,
  visit_date DATE,
  description VARCHAR(255),
  FOREIGN KEY (pet_id) REFERENCES petclinic.pets(id)
);

CREATE TABLE petclinic.users
(
    username  VARCHAR(30) NOT NULL PRIMARY KEY,
    password  VARCHAR(30) NOT NULL,
    enabled BIT NOT NULL DEFAULT true,
    emailaddress  VARCHAR(30) NOT NULL
);