DROP SCHEMA IF EXISTS dvdrental CASCADE;
CREATE SCHEMA IF NOT EXISTS dvdrental;

CREATE TABLE dvdrental.actor (
    actor_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(45) NOT NULL,
    last_name VARCHAR(45) NOT NULL
);

CREATE TABLE dvdrental.category (
    category_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(25) NOT NULL
);

CREATE TABLE dvdrental.country (
    country_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    country VARCHAR(50) NOT NULL
);

CREATE TABLE dvdrental.city (
    city_id integer NOT NULL AUTO_INCREMENT PRIMARY KEY,
    city VARCHAR(50) NOT NULL,
    country_id smallint NOT NULL,
    FOREIGN KEY (country_id) REFERENCES dvdrental.country(country_id)
);

CREATE TABLE dvdrental.address (
    address_id integer AUTO_INCREMENT PRIMARY KEY,
    address VARCHAR(50) NOT NULL,
    address2 VARCHAR(50),
    district VARCHAR(20) NOT NULL,
    city_id smallint NOT NULL,
    postal_code VARCHAR(10),
    phone VARCHAR(20) NOT NULL,
    FOREIGN KEY (city_id) REFERENCES dvdrental.city(city_id)
);

CREATE TABLE dvdrental.store (
    store_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    address_id smallint NOT NULL,
    FOREIGN KEY (address_id) REFERENCES dvdrental.address(address_id),
);

CREATE TABLE dvdrental.customer (
    customer_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    store_id smallint NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(50),
    address_id smallint NOT NULL,
    active boolean DEFAULT true NOT NULL,
    FOREIGN KEY (address_id) REFERENCES dvdrental.address(address_id),
    FOREIGN KEY (store_id) REFERENCES dvdrental.store(store_id)
 
);

CREATE TABLE dvdrental.language (
    language_id integer AUTO_INCREMENT PRIMARY KEY,
    name character(20) NOT NULL
);

CREATE TABLE dvdrental.film (
    film_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description text,
    release_year integer,
    language_id smallint NOT NULL,
    rental_duration smallint DEFAULT 3 NOT NULL,
    rental_rate numeric(4,2) DEFAULT 4.99 NOT NULL,
    length smallint,
    replacement_cost numeric(5,2) DEFAULT 19.99 NOT NULL,
    rating VARCHAR(255),
    FOREIGN KEY (language_id) REFERENCES dvdrental.language(language_id)
 
);

CREATE TABLE dvdrental.film_actor (
    actor_id int NOT NULL,
    film_id int NOT NULL,
   CONSTRAINT pk_dvdrental_filmactor PRIMARY KEY (actor_id, film_id),
    FOREIGN KEY (actor_id) REFERENCES dvdrental.actor(actor_id),
    FOREIGN KEY (film_id) REFERENCES dvdrental.film(film_id)
 
);

CREATE TABLE dvdrental.film_category (
    film_id int NOT NULL,
    category_id int NOT NULL,
    CONSTRAINT pk_dvdrental_filmcategory PRIMARY KEY (category_id, film_id),
    FOREIGN KEY (film_id) REFERENCES dvdrental.film(film_id),
    FOREIGN KEY (category_id) REFERENCES dvdrental.category(category_id)
);

CREATE TABLE dvdrental.inventory (
    inventory_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    film_id smallint NOT NULL,
    store_id smallint NOT NULL,
    FOREIGN KEY (film_id) REFERENCES dvdrental.film(film_id),
    FOREIGN KEY (store_id) REFERENCES dvdrental.store(store_id)
);

CREATE TABLE dvdrental.staff (
    staff_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(45) NOT NULL,
    last_name VARCHAR(45) NOT NULL,
    address_id smallint NOT NULL,
    email VARCHAR(50),
    active boolean DEFAULT true NOT NULL,
    store_id smallint NOT NULL,
    username VARCHAR(16) NOT NULL,
    password VARCHAR(40),
    FOREIGN KEY (address_id) REFERENCES dvdrental.address(address_id),
    FOREIGN KEY (store_id) REFERENCES dvdrental.store(store_id)
 
);

CREATE TABLE dvdrental.rental (
    rental_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    rental_date DATE DEFAULT now(),
    inventory_id integer NOT NULL,
    customer_id smallint NOT NULL,
    return_date DATE DEFAULT now(),
    staff_id smallint NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES dvdrental.customer(customer_id),
    FOREIGN KEY (staff_id) REFERENCES dvdrental.staff(staff_id),
    FOREIGN KEY (inventory_id) REFERENCES dvdrental.inventory(inventory_id)
);

CREATE TABLE dvdrental.payment (
    payment_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    customer_id smallint NOT NULL,
    staff_id smallint NOT NULL,
    rental_id integer NOT NULL,
    amount numeric(5,2) NOT NULL,
    payment_date DATE,
    FOREIGN KEY (staff_id) REFERENCES dvdrental.staff(staff_id),
    FOREIGN KEY (customer_id) REFERENCES dvdrental.customer(customer_id),
    FOREIGN KEY (rental_id) REFERENCES dvdrental.rental(rental_id)
);
