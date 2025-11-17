/* ============================
   CREATE DATABASE & USE IT
   ============================ */
CREATE DATABASE company;
GO

USE company;
GO

/* ============================
   MASTER TABLES (NO DEPENDENCIES)
   ============================ */

-- Regions
CREATE TABLE regions (
    region_id INT PRIMARY KEY,
    region_name VARCHAR(50) NOT NULL
);
GO

-- Countries (depends on regions)
CREATE TABLE country (
    country_id VARCHAR(2) PRIMARY KEY,
    country_name VARCHAR(50) NOT NULL,
    region_id INT NOT NULL CHECK (region_id > 0),
    CONSTRAINT fk_country_region
        FOREIGN KEY (region_id) REFERENCES regions(region_id)
);
GO

/* ============================
   LOCATIONS
   ============================ */

-- Locations (depends on country)
CREATE TABLE locations (
    location_ID INT PRIMARY KEY CHECK (location_ID >= 1000),
    street_address NVARCHAR(100),
    postal_code VARCHAR(20),
    city NVARCHAR(100) NOT NULL,
    state_province NVARCHAR(50),
    country_id VARCHAR(2),
    CONSTRAINT fk_locations_country
        FOREIGN KEY (country_id) REFERENCES country(country_id)
);
GO

/* ============================
   JOBS
   ============================ */

CREATE TABLE job (
    job_ID VARCHAR(50) PRIMARY KEY,
    job_title VARCHAR(50) NOT NULL,
    min_salary DECIMAL(10,2),
    max_salary DECIMAL(10,2)
);
GO

/* ============================
   DEPARTMENTS
   ============================ */

-- Departments (depends on locations only here;
-- manager FK will be added AFTER employees table exists)
CREATE TABLE department (
    department_ID INT PRIMARY KEY,
    department_Name NVARCHAR(100) NOT NULL,
    manager_ID INT NULL,
    location_ID INT NOT NULL,
    CONSTRAINT fk_department_location
        FOREIGN KEY (location_ID) REFERENCES locations(location_ID)
);
GO

/* ============================
   EMPLOYEES
   ============================ */

-- Employees (depends on department, job, and itself for manager)
CREATE TABLE employees (
    employee_ID INT PRIMARY KEY,
    first_Name NVARCHAR(50) NOT NULL,
    last_Name NVARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone_number CHAR(10)
        CHECK (phone_number LIKE '09[1234]_______'),
    hire_date DATE,
    job_ID VARCHAR(50),
    salary DECIMAL(10,2),
    commission_pct DECIMAL(5,2),
    manager_ID INT NULL,
    department_ID INT,
    CONSTRAINT fk_employees_department
        FOREIGN KEY (department_ID) REFERENCES department(department_ID),
    CONSTRAINT fk_employees_job
        FOREIGN KEY (job_ID) REFERENCES job(job_ID),
    CONSTRAINT fk_employees_manager
        FOREIGN KEY (manager_ID) REFERENCES employees(employee_ID)
);
GO

/* Now that employees exists, we can safely add
   the FK from department.manager_ID -> employees.employee_ID
*/
ALTER TABLE department
ADD CONSTRAINT fk_department_manager
FOREIGN KEY (manager_ID)
REFERENCES employees(employee_ID);
GO

/* ============================
   JOB HISTORY
   ============================ */

CREATE TABLE job_history (
    employee_ID INT NOT NULL,
    start_datee DATE NOT NULL,
    end_date DATE NOT NULL,
    job_ID VARCHAR(50) NOT NULL,
    department_ID INT,
    CONSTRAINT pk_job_history PRIMARY KEY (employee_ID, start_datee),
    CONSTRAINT fk_jh_employee
        FOREIGN KEY (employee_ID) REFERENCES employees(employee_ID),
    CONSTRAINT fk_jh_job
        FOREIGN KEY (job_ID) REFERENCES job(job_ID),
    CONSTRAINT fk_jh_department
        FOREIGN KEY (department_ID) REFERENCES department(department_ID)
);
GO

/* ==========================================================
   INSERT DATA
   (Order adjusted only to satisfy FK constraints)
   ========================================================== */

-- 1) regions
INSERT INTO regions (region_id, region_name)
VALUES 
(1, 'Europe'),
(2, 'Americas'),
(3, 'Asia'),
(4, 'Middle East and Africa');
GO

-- 2) country
INSERT INTO country (country_id, country_name, region_id)
VALUES 
('IT', 'Italy', 1),              -- Europe
('JP', 'Japan', 3),              -- Asia
('US', 'United States', 2),      -- Americas
('CA', 'Canada', 2),             -- Americas
('IN', 'India', 3),              -- Asia
('CN', 'China', 3),              -- Asia
('SG', 'Singapore', 3),          -- Asia
('UK', 'United Kingdom', 1),     -- Europe
('DE', 'Germany', 1),            -- Europe
('BR', 'Brazil', 2),             -- Americas
('CH', 'Switzerland', 1),        -- Europe
('NL', 'Netherlands', 1),        -- Europe
('MX', 'Mexico', 2),             -- Americas
('FR', 'France', 1),             -- Europe
('PT', 'Portugal', 1);           -- Europe
GO

-- 3) locations
INSERT INTO locations (location_ID, street_address, postal_code, city, state_province, country_id)
VALUES
(1000, '1297 Via Cola di Rie', '989', 'Roma', NULL, 'IT'),
(1100, '93091 Calle della Testa', '10934', 'Venice', NULL, 'IT'),
(1200, '2017 Shinjuku-ku', '1689', 'Tokyo', 'Tokyo Prefecture', 'JP'),
(1300, '9450 Kamiya-cho', '6823', 'Hiroshima', NULL, 'JP'),
(1400, '2014 Jabberwocky Rd', '26192', 'Southlake', 'Texas', 'US'),
(1500, '2011 Interiors Blvd', '99236', 'South San Francisco', 'California', 'US'),
(1600, '2007 Zagora St', '50090', 'South Brunswick', 'New Jersey', 'US'),
(1700, '2004 Charade Rd', '98199', 'Seattle', 'Washington', 'US'),
(1800, '147 Spadina Ave', 'M5V 2L7', 'Toronto', 'Ontario', 'CA'),
(1900, '6092 Boxwood St', 'YSW 9T2', 'Whitehorse', 'Yukon', 'CA'),
(2000, '40-5-12 Laogianggen', '190518', 'Beijing', NULL, 'CN'),
(2100, '1298 Vileparle (E)', '490231', 'Bombay', 'Maharashtra', 'IN'),
(2200, '12-98 Victoria Street', '2901', 'Singapore', NULL, 'SG'),
(2300, '198 Clementi North', '540198', 'Singapore', NULL, 'SG'),
(2400, '8204 Arthur St', NULL, 'London', NULL, 'UK'),
(2500, 'Magdalen Centre, The Oxford Science Park', 'OX9 9ZB', 'Oxford', NULL, 'UK'),
(2600, '9702 Chester Road', '962985', 'Stretford', 'Manchester', 'UK'),
(2700, 'Schwanthalerstr. 7031', '80925', 'Munich', 'Bavaria', 'DE'),
(2800, 'Rua Frei Caneca 1360', '01307-002', 'Sao Paulo', 'Sao Paulo', 'BR'),
(2900, '20 Rue des Corps-Saints', '1730', 'Geneva', 'Geneva', 'CH'),
(3000, 'Murtenstrasse 921', '3095', 'Bern', 'Bern', 'CH'),
(3100, 'Pieter de Hoochstraat 100', '3050', 'Amsterdam', 'Noord-Holland', 'NL'),
(3200, '20 Rue La Boetie', '75008', 'Paris', 'Ile-de-France', 'FR'),
(3300, 'Rua do Alecrim 45', '1200-014', 'Lisbon', 'Lisbon', 'PT'),
(3400, '147 Spadina Ave', 'M5V 2L7', 'Toronto', 'Ontario', 'CA'),
(3500, '20th Floor, Tower 2', '80202', 'Mexico City', 'CDMX', 'MX');
GO

-- 4) job
INSERT INTO job (job_id, job_title, min_salary, max_salary) VALUES
('AD_PRES', 'President', 20080, 40000),
('AD_VP', 'Administration Vice President', 15000, 30000),
('AD_ASST', 'Administration Assistant', 3000, 6000),
('FI_MGR', 'Finance Manager', 8200, 16000),
('FI_ACCOUNT', 'Accountant', 4200, 9000),
('AC_MGR', 'Accounting Manager', 8200, 16000),
('AC_ACCOUNT', 'Public Accountant', 4200, 9000),
('SA_MAN', 'Sales Manager', 10000, 20080),
('SA_REP', 'Sales Representative', 6000, 12008),
('PU_MAN', 'Purchasing Manager', 8000, 15000),
('PU_CLERK', 'Purchasing Clerk', 2500, 5500),
('ST_MAN', 'Stock Manager', 5500, 8500),
('ST_CLERK', 'Stock Clerk', 2008, 5000),
('SH_CLERK', 'Shipping Clerk', 2500, 5500),
('IT_PROG', 'Programmer', 4000, 10000),
('MK_MAN', 'Marketing Manager', 9000, 15000),
('MK_REP', 'Marketing Representative', 4000, 9000),
('HR_REP', 'Human Resources Representative', 4000, 9000),
('PR_REP', 'Public Relations Representative', 4500, 10500);
GO

-- 5) department
INSERT INTO department (department_ID, department_name, location_id) VALUES
(10, 'Administration', 1700),
(20, 'Marketing', 1800),
(30, 'Purchasing', 1700),
(40, 'Human Resources', 2400),
(50, 'Shipping', 1500),
(60, 'IT', 1400),
(70, 'Public Relations', 2700),
(80, 'Sales', 2500),
(90, 'Executive', 1700),
(100, 'Finance', 1700),
(110, 'Accounting', 1700),
(120, 'Treasury', 1700),
(130, 'Corporate Tax',1700),
(140, 'Control And Credit', 1700),
(150, 'Shareholder Services', 1700),
(160, 'Benefits', 1700),
(170, 'Manufacturing', 1700),
(180, 'Construction', 1700),
(190, 'Contracting', 1700),
(200, 'Operations', 1700),
(210, 'IT Support', 1700),
(220, 'NOC', 1700),
(230, 'IT Helpdesk', 1700),
(240, 'Government Sales', 1700),
(250, 'Retail Sales', 1700),
(260, 'Recruiting', 1700),
(270, 'Payroll', 1700);
GO

-- 6) employees
INSERT INTO employees (employee_ID, first_Name, last_Name, email, phone_number, hire_date, job_ID, salary, commission_pct, manager_ID, department_ID) VALUES
(100, 'Steven', 'King', 'SKING', '0912222222', '2003-06-17', 'AD_PRES', 24000.00, 0.00, NULL, 90),
(101, 'Neena', 'Kochhar', 'NKOCHHAR', '0932222222', '2005-09-21', 'AD_VP', 17000.00, 0.00, 100, 90),
(102, 'Lex', 'De Haan', 'LDEHAAN', '0922222222', '2001-01-13', 'AD_VP', 17000.00, 0.00, 100, 90),
(103, 'Alexander', 'Hunold', 'AHUNOLD', '0942222222', '2006-01-03', 'IT_PROG', 9000.00, 0.00, 102, 60),
(104, 'Bruce', 'Ernst', 'BERNST', '0913333333', '2007-05-21', 'IT_PROG', 6000.00, 0.00, 103, 60),
(105, 'David', 'Austin', 'DAUSTIN', '0923333333', '2005-06-25', 'IT_PROG', 4800.00, 0.00, 103, 60),
(106, 'Valli', 'Pataballa', 'VPATABAL', '0933333333', '2006-02-05', 'IT_PROG', 4800.00, 0.00, 103, 60),
(107, 'Diana', 'Lorentz', 'DLORENTZ', '0943333333', '2007-02-07', 'IT_PROG', 4200.00, 0.00, 103, 60),
(108, 'Nancy', 'Greenberg', 'NGREENBE', '0914444444', '2002-08-17', 'FI_MGR', 12008.00, 0.00, 101, 100),
(109, 'Daniel', 'Faviet', 'DFAVIET', '0924444444', '2002-08-16', 'FI_ACCOUNT', 9000.00, 0.00, 108, 100),
(110, 'John', 'Chen', 'JCHEN', '0934444444', '2005-09-28', 'FI_ACCOUNT', 8200.00, 0.00, 108, 100),
(111, 'Ismael', 'Sciarra', 'ISCIARRA', '0944444444', '2005-09-30', 'FI_ACCOUNT', 7700.00, 0.00, 108, 100),
(112, 'Jose Manuel', 'Urman', 'JMURMAN', '0915555555', '2006-03-07', 'FI_ACCOUNT', 7800.00, 0.00, 108, 100),
(113, 'Luis', 'Popp', 'LPOPP', '0925555555', '2007-12-07', 'FI_ACCOUNT', 6900.00, 0.00, 108, 100),
(114, 'Den', 'Raphaely', 'DRAPHEAL', '0935555555', '2002-12-07', 'PU_MAN', 11000.00, 0.00, 100, 30),
(115, 'Alexander', 'Khoo', 'AKHOO', '0945555555', '2003-05-18', 'PU_CLERK', 3100.00, 0.00, 114, 30),
(116, 'Shelli', 'Baida', 'SBAIDA', '0916666666', '2005-12-24', 'PU_CLERK', 2900.00, 0.00, 114, 30),
(117, 'Sigal', 'Tobias', 'STOBIAS', '0926666666', '2005-07-24', 'PU_CLERK', 2800.00, 0.00, 114, 30),
(118, 'Guy', 'Himuro', 'GHIMURO', '0936666666', '2006-11-15', 'PU_CLERK', 2600.00, 0.00, 114, 30),
(119, 'Karen', 'Colmenares', 'KCOLMENA', '0946666666', '2007-08-10', 'PU_CLERK', 2500.00, 0.00, 114, 30),
(120, 'Matthew', 'Weiss', 'MWEISS', '0917777777', '2004-07-18', 'ST_MAN', 8000.00, 0.00, 100, 50),
(121, 'Adam', 'Fripp', 'AFRIPP', '0927777777', '2005-04-10', 'ST_MAN', 8200.00, 0.00, 100, 50),
(122, 'Payam', 'Kaufling', 'PKAUFLIN', '0937777777', '2003-05-01', 'ST_MAN', 7900.00, 0.00, 100, 50),
(123, 'Shanta', 'Vollman', 'SVOLLMAN', '0947777777', '2005-10-10', 'ST_MAN', 6500.00, 0.00, 100, 50),
(124, 'Kevin', 'Mourgos', 'KMOURGOS', '0918888888', '2007-11-16', 'ST_MAN', 5800.00, 0.00, 100, 50),
(125, 'Julia', 'Nayer', 'JNAYER', '0928888888', '2005-07-16', 'ST_CLERK', 3200.00, 0.00, 120, 50),
(126, 'Irene', 'Mikkilineni', 'IMIKKILI', '0938888888', '2006-09-28', 'ST_CLERK', 2700.00, 0.00, 120, 50),
(127, 'James', 'Landry', 'JLANDRY', '0948888888','2007-01-14', 'ST_CLERK', 2400.00, 0.00, 120, 50),
(128, 'Steven', 'Markle', 'SMARKLE', '0919999999', '2008-03-08', 'ST_CLERK', 2200.00, 0.00, 120, 50),
(129, 'Laura', 'Bissot', 'LBISSOT', '0929999999', '2005-08-20', 'ST_CLERK', 3300.00, 0.00, 121, 50),
(130, 'Mozhe', 'Atkinson', 'MATKINSO', '0939999999', '2005-10-30', 'ST_CLERK', 2800.00, 0.00, 121, 50),
(131, 'James', 'Marlow', 'JMARLOW', '0949999999', '2005-02-16', 'ST_CLERK', 2500.00, 0.00, 121, 50),
(132, 'TJ', 'Olson', 'TJOLSON', '0912333333', '2007-04-10', 'ST_CLERK', 2100.00, 0.00, 121, 50),
(133, 'Jason', 'Mallin', 'JMALLIN', '0922333333', '2004-06-14', 'ST_CLERK', 3300.00, 0.00, 122, 50),
(134, 'Michael', 'Rogers', 'MROGERS', '0932333333', '2006-08-26', 'ST_CLERK', 2900.00, 0.00, 122, 50),
(135, 'Ki', 'Gee', 'KGEE', '0942333333', '2007-12-12', 'ST_CLERK', 2400.00, 0.00, 122, 50),
(136, 'Hazel', 'Philtanker', 'HPHILTAN', '0912333339', '2008-02-06', 'ST_CLERK', 2200.00, 0.00, 122, 50),
(137, 'Renske', 'Ladwig', 'RLADWIG', '0922333339', '2003-07-14', 'ST_CLERK', 3600.00, 0.00, 123, 50),
(138, 'Stephen', 'Stiles', 'SSTILES', '0932333339', '2005-10-26', 'ST_CLERK', 3200.00, 0.00, 123, 50),
(139, 'John', 'Seo', 'JSEO', '0942333339', '2006-02-12', 'ST_CLERK', 2700.00, 0.00, 123, 50),
(140, 'Joshua', 'Patel', 'JPATEL', '0912333338', '2006-04-06', 'ST_CLERK', 2500.00, 0.00, 123, 50),
(141, 'Trenna', 'Rajs', 'TRAJS', '0922333338', '2003-10-17', 'ST_CLERK', 3500.00, 0.00, 124, 50),
(142, 'Curtis', 'Davies', 'CDAVIES', '0932333338', '2005-01-29', 'ST_CLERK', 3100.00, 0.00, 124, 50),
(143, 'Randall', 'Matos', 'RMATOS', '0942333338', '2006-03-15', 'ST_CLERK', 2600.00, 0.00, 124, 50),
(144, 'Peter', 'Vargas', 'PVARGAS', '0912333336', '2006-07-09', 'ST_CLERK', 2500.00, 0.00, 124, 50),
(145, 'John', 'Russell', 'JRUSSEL', '0922333336', '2004-10-01', 'SA_MAN', 14000.00, 0.40, 100, 80),
(146, 'Karen', 'Partners', 'KPARTNER', '0932333336', '2005-01-05', 'SA_MAN', 13500.00, 0.30, 100, 80),
(147, 'Alberto', 'Errazuriz', 'AERRAZUR', '0942333336', '2005-03-10', 'SA_MAN', 12000.00, 0.30, 100, 80),
(148, 'Gerald', 'Cambrault', 'GCAMBRAU', '0912333335', '2007-10-15', 'SA_MAN', 11000.00, 0.30, 100, 80),
(149, 'Eleni', 'Zlotkey', 'EZLOTKEY', '0922333335', '2008-01-29', 'SA_MAN', 10500.00, 0.20, 100, 80),
(150, 'Peter', 'Tucker', 'PTUCKER', '0932333335', '2005-01-30', 'SA_REP', 10000.00, 0.30, 145, 80),
(151, 'David', 'Bernstein', 'DBERNSTE', '0942333335', '2005-03-24', 'SA_REP', 9500.00, 0.25, 145, 80),
(152, 'Peter', 'Hall', 'PHALL', '0912333445', '2005-08-20', 'SA_REP', 9000.00, 0.25, 145, 80),
(153, 'Christopher', 'Olsen', 'COLSEN', '0922333445', '2006-03-30', 'SA_REP', 8000.00, 0.20, 145, 80),
(154, 'Nanette', 'Cambrault', 'NCAMBRAU', '0932333445', '2006-12-09', 'SA_REP', 7500.00, 0.20, 146, 80),
(155, 'Oliver', 'Tuvault', 'OTUVAULT', '0942333445', '2007-11-23', 'SA_REP', 7000.00, 0.15, 146, 80),
(156, 'Janette', 'King', 'JKING', '0918763524', '2004-01-30', 'SA_REP', 10000.00, 0.35, 146, 80),
(157, 'Patrick', 'Sully', 'PSULLY', '0928763524', '2004-03-04', 'SA_REP', 9500.00, 0.35, 146, 80),
(158, 'Allan', 'McEwen', 'AMCEWEN', '0938763524', '2004-08-01', 'SA_REP', 9000.00, 0.35, 146, 80),
(159, 'Lindsey', 'Smith', 'LSMITH', '0948763524', '2005-03-10', 'SA_REP', 8000.00, 0.30, 146, 80),
(160, 'Louise', 'Doran', 'LDORAN', '0918763526', '2005-12-15', 'SA_REP', 7500.00, 0.30, 147, 80),
(161, 'Sarath', 'Sewing', 'SSEWING', '0928763526', '2006-03-20', 'SA_REP', 7000.00, 0.25, 147, 80),
(162, 'Clara', 'Vishney', 'CVISHNEY', '0938763526', '2007-11-11', 'SA_REP', 6500.00, 0.25, 147, 80),
(163, 'Danielle', 'Greene', 'DGREENE', '0948763526', '2008-03-19', 'SA_REP', 6200.00, 0.25, 147, 80),
(164, 'David', 'Lee', 'DLEE', '0918763520', '2008-03-19', 'SA_REP', 6400.00, 0.25, 147, 80),
(165, 'Harrison', 'Bloom', 'HBLOOM', '0928763520', '2006-03-23', 'SA_REP', 10000.00, 0.20, 148, 80),
(166, 'Tayler', 'Fox', 'TFOX', '0938763520', '2006-01-24', 'SA_REP', 9600.00, 0.20, 148, 80),
(167, 'William', 'Smith', 'WSMITH', '0948763520', '2007-02-23', 'SA_REP', 7400.00, 0.15, 148, 80),
(168, 'Elizabeth', 'Bates', 'EBATES', '0918763554', '2007-03-24', 'SA_REP', 7300.00, 0.15, 148, 80),
(169, 'Ellen', 'Abel', 'EABEL', '0928763554', '2004-05-11', 'SA_REP', 11000.00, 0.30, 149, 80),
(170, 'Alyssa', 'Hutton', 'AHUTTON', '0938763554', '2005-03-19', 'SA_REP', 8800.00, 0.25, 149, 80),
(171, 'Jonathon', 'Taylor', 'JTAYLOR', '0948763554', '2006-03-24', 'SA_REP', 8600.00, 0.20, 149, 80),
(172, 'Jack', 'Livingston', 'JLIVINGS', '0918763599', '2006-04-23', 'SA_REP', 8400.00, 0.20, 149, 80),
(173, 'Kimberly', 'Grant', 'KGRANT', '0928763599', '2007-05-24', 'SA_REP', 7000.00, 0.15, 149, 80),
(174, 'Charles', 'Johnson', 'CJOHNSON', '0938763599', '2007-05-24', 'SA_REP', 6200.00, 0.10, 149, 80);
GO

-- 7) job_history
INSERT INTO job_history (employee_ID, start_datee, end_date, job_ID, department_ID)
VALUES
(102, '1993-01-13', '1998-07-24', 'IT_PROG', 60),
(101, '1989-09-21', '1993-10-27', 'AC_ACCOUNT', 110),
(101, '1993-10-28', '1997-03-15', 'AC_MGR', 110),
(128, '1996-02-17', '1999-12-19', 'MK_REP', 20),
(114, '1998-03-24', '1999-12-31', 'ST_CLERK', 50),
(122, '1999-01-01', '1999-12-31', 'ST_CLERK', 50),
(168, '1994-07-01', '1998-12-31', 'AD_ASST', 90),
(171, '1998-03-24', '1999-12-31', 'SA_REP', 80),
(155, '2000-01-01', '2003-12-31', 'SA_MAN', 80),
(148, '1999-01-01', '2003-06-17', 'AC_ACCOUNT', 110);
GO
