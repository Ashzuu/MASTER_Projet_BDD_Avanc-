CREATE OR REPLACE FUNCTION upperName() RETURNS TRIGGER AS $$
    DECLARE
        value demo_states%rowtype;
    BEGIN
        value.st := UPPER(NEW.st);
        value.state_name := UPPER(NEW.state_name);
        RETURN value;
    END;

$$ LANGUAGE PLPGSQL;

CREATE OR REPLACE TRIGGER tUpper
    BEFORE INSERT OR UPDATE ON demo_states
    FOR EACH ROW EXECUTE FUNCTION upperName();

INSERT INTO demo_states VALUES ('aa', 'arizona adventura');

create table clibanque(
	idCli INT,
	nomCli VARCHAR(50),
	idConjoint INT,
	constraint cliPK primary key(idCli),
	constraint cliFK foreign key(idConjoint) references clibanque(idCli)
);

CREATE OR REPLACE FUNCTION sameName() RETURNS TRIGGER AS $$
    DECLARE
        nomConjoint clibanque.nomCli%TYPE;
    BEGIN
        SELECT (nomCli) INTO nomConjoint FROM clibanque WHERE idCli = NEW.idconjoint;
        IF nomConjoint IS NULL OR nomConjoint = NEW.nomCli THEN
            RETURN NEW;
        ELSE
            RETURN NULL;
        END IF;
    END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER checkSameName
    BEFORE INSERT OR UPDATE ON clibanque
    FOR EACH ROW EXECUTE FUNCTION sameName();

DROP TRIGGER checkSameName ON clibanque;

INSERT INTO clibanque VALUES (0, 'DIDIER');
INSERT INTO clibanque VALUES (1, 'MICHELLE', 0);
INSERT INTO clibanque VALUES (2, 'DIDIER', 0);
INSERT INTO clibanque VALUES (3, 'BENOIT', null), (4, 'ROBERT', 3), (5, 'BENOIT', 3);
INSERT INTO clibanque VALUES (8, 'JEAN', null);
INSERT INTO clibanque VALUES (9, 'JEAN', 8);


UPDATE clibanque SET nomCli = 'TOTO' WHERE idCli = 1;

CREATE TABLE stats(
    typeMaj CHAR(6) PRIMARY KEY,
    nbMaj BIGINT,
    timestampModif TIMESTAMP
);

INSERT INTO stats VALUES('INSERT', 0, NULL);
INSERT INTO stats VALUES('UPDATE', 0, NULL);
INSERT INTO stats VALUES('DELETE', 0, NULL);

COMMIT;

CREATE OR REPLACE FUNCTION make_logs() RETURNS TRIGGER AS $$
    DECLARE stat stats%ROWTYPE;
    BEGIN
        SELECT * INTO stat FROM stats WHERE typeMaj = tg_op;
        UPDATE stats SET timestampModif = now() WHERE typeMaj = stat.typeMaj;
        UPDATE stats SET nbMaj = stat.nbMaj + 1 WHERE typeMaj = stat.typeMaj;
        RETURN NULL;
    END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER create_logs
    AFTER UPDATE OR INSERT OR DELETE ON EMP
    FOR EACH STATEMENT EXECUTE FUNCTION make_logs();

DROP TRIGGER create_logs ON stats;


CREATE TABLE EMP (
  EMPNO NUMERIC(4) PRIMARY KEY,
  ENAME VARCHAR(10),
  JOB VARCHAR(9),
  MGR NUMERIC(4),
  HIREDATE DATE,
  SAL NUMERIC(6,2),
  COMM NUMERIC(6,2),
  DEPTNO NUMERIC(2)
);

INSERT INTO EMP VALUES(7369, 'SMITH',  'CLERK', 	7902, '17-dec-1980',	 800,	NULL,	20);
INSERT INTO EMP VALUES(7499, 'ALLEN',  'SALESMAN', 	7698, '20-feb-1981',	1600,	 300,	30);
INSERT INTO EMP VALUES(7521, 'WARD',   'SALESMAN', 	7698, '22-feb-1981',	1250,	 500,	30);
INSERT INTO EMP VALUES(7566, 'JONES',  'MANAGER', 	7839, '02-apr-1981',	2975,	NULL,	20);
INSERT INTO EMP VALUES(7654, 'MARTIN', 'SALESMAN', 	7698, '28-sep-1981',	1250,	1400,	30);
INSERT INTO EMP VALUES(7698, 'BLAKE',  'MANAGER', 	7839, '01-may-1981',	2850,	NULL,	30);
INSERT INTO EMP VALUES(7782, 'CLARK',  'MANAGER', 	7839, '09-jun-1981',	2450,	NULL,	10);
INSERT INTO EMP VALUES(7839, 'KING',   'PRESIDENT', NULL, '17-nov-1981',	5000,	NULL,	10);
INSERT INTO EMP VALUES(7844, 'TURNER', 'SALESMAN', 	7698, '08-sep-1981',	1500,	   0,	30);
INSERT INTO EMP VALUES(7900, 'JAMES',  'CLERK', 	7698, '03-dec-1981',	 950,	NULL,	30);
INSERT INTO EMP VALUES(7902, 'FORD',   'ANALYST', 	7566, '03-dec-1981',	3000,	NULL,	20);
INSERT INTO EMP VALUES(7934, 'MILLER', 'CLERK', 	7782, '23-jan-1982',	1300,	NULL,	10);

COMMIT;

UPDATE EMP SET JOB='BULLSHIT' WHERE empno = 7902;
INSERT INTO EMP VALUES(7935, 'IDK', 'SALESMAN', 	7784, '12-dec-2003',	1000,	NULL,	10);
DELETE FROM EMP WHERE empno=7935;

CREATE TABLE DEMO_CUSTOMERS (
    CUSTOMER_ID NUMERIC PRIMARY KEY,
    CUST_FIRST_NAME VARCHAR,
	CUST_LAST_NAME VARCHAR,
	CUST_STREET_ADDRESS1 VARCHAR,
	CUST_STREET_ADDRESS2 VARCHAR,
	CUST_CITY VARCHAR,
	CUST_STATE VARCHAR,
	CUST_POSTAL_CODE VARCHAR,
	PHONE_NUMBER1 VARCHAR,
	PHONE_NUMBER2 VARCHAR,
	CREDIT_LIMIT NUMERIC(8,2),
	CUST_EMAIL VARCHAR
);

INSERT INTO DEMO_CUSTOMERS VALUES (	1,'John','Dulles','45020 Aviation Drive','','Sterling','VA','20166','703-555-2143','','1000',''	);
INSERT INTO DEMO_CUSTOMERS VALUES (	2,'William','Hartsfield','6000 North Terminal Parkway','','Atlanta','GA','30320','404-555-3285','','1000',''	);
INSERT INTO DEMO_CUSTOMERS VALUES (	3,'Edward','Logan','1 Harborside Drive','','East Boston','MA','02128','617-555-3295','','1000',''	);
INSERT INTO DEMO_CUSTOMERS VALUES (	4,'Edward ''Butch''','OHare','10000 West OHare','','Chicago','IL','60666','773-555-7693','','1000',''	);
INSERT INTO DEMO_CUSTOMERS VALUES (	5,'Fiorello','LaGuardia','Hangar Center','Third Floor','Flushing','NY','11371','212-555-3923','','1000',''	);
INSERT INTO DEMO_CUSTOMERS VALUES (	6,'Albert','Lambert','10701 Lambert International Blvd.','','St. Louis','MO','63145','314-555-4022','','1000',''	);
INSERT INTO DEMO_CUSTOMERS VALUES (	7,'Eugene','Bradley','Schoephoester Road','','Windsor Locks','CT','06096','860-555-1835','','1000',''	);

COMMIT;

CREATE TABLE CUSTNAMES AS
SELECT CUSTOMER_ID, CUST_FIRST_NAME, CUST_LAST_NAME FROM DEMO_CUSTOMERS;

CREATE OR REPLACE FUNCTION sync_table() RETURNS TRIGGER AS $$
    BEGIN
        CASE tg_op
            WHEN 'INSERT' THEN
                INSERT INTO CUSTNAMES VALUES (NEW.customer_id, NEW.cust_first_name, new.cust_last_name);
            WHEN 'UPDATE' THEN
                UPDATE CUSTNAMES SET cust_first_name = NEW.cust_first_name WHERE customer_id = OLD.customer_id;
                UPDATE CUSTNAMES SET cust_last_name = NEW.cust_last_name WHERE customer_id = OLD.customer_id;
                UPDATE CUSTNAMES SET customer_id = NEW.customer_id WHERE customer_id = OLD.customer_id;
            WHEN 'DELETE' THEN
                DELETE FROM CUSTNAMES WHERE customer_id = OLD.customer_id;
        END CASE;
        RETURN NULL;
    END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tg_sync
    AFTER INSERT OR UPDATE OR DELETE ON DEMO_CUSTOMERS
    FOR EACH ROW EXECUTE FUNCTION sync_table();

INSERT INTO DEMO_CUSTOMERS VALUES (8, 'TEST', 'TEST', 'Une adresse', '', '', '')

DELETE FROM DEMO_CUSTOMERS WHERE customer_id = 8;
UPDATE DEMO_CUSTOMERS SET cust_first_name='Eugène' WHERE customer_id = 7;

CREATE SCHEMA td04;