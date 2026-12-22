--- Creating The System Schema ---

---- USERS Table //  people who can log in ,Passwords are stored as hashes only

CREATE TABLE IF NOT EXISTS USERS(
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(20) NOT NULL UNIQUE,
    full_name VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL ,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ---DEFAULT value used when there is no  inserted data 
    );  

--- ROLES Table // Stores the diffrent application roles

CREATE TABLE IF NOT EXISTS ROLES(
    role_id INTEGER  PRIMARY KEY,
    role_name VARCHAR(20) NOT NULL UNIQUE, -- The role Administrator or Analyst 
    description TEXT -- Role description 
);

---USER_ROLES // Connect users with their roles 
CREATE TABLE  IF NOT EXISTS USER_ROLES(
   user_id  INT NOT NULL,
   FOREIGN KEY (user_id) REFERENCES USERS(user_id)
   ON DELETE CASCADE ON UPDATE CASCADE,-- the role assignment follows its user 

  role_id INT NOT NULL,
  FOREIGN KEY (role_id) REFERENCES ROLES(role_id)
  ON DELETE RESTRICT ON UPDATE CASCADE,-- Block deleting a role in use
  assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, role_id)
);

--- AUDIT_LOGS // Records who did what
--the system's history book. Each row answers: who did what, on which record, and when? --
--It's used to investigate afterwards and hold people accountable

CREATE TABLE IF NOT EXISTS AUDIT_LOGS(
    log_id INTEGER PRIMARY KEY ,
    action VARCHAR(50) NOT NULL, -- the action performed  login, update, delete create...
    entity_type VARCHAR(50) , -- the kind of record that was affected: a user, an asset, an alert or an incident
    entity_id INT  , --ID of affected entity it's not unique because each entity is from a different table  
     -- the foreign key 
    user_id INT , 
    FOREIGN KEY (user_id) REFERENCES USERS(user_id)
       ON UPDATE CASCADE ON DELETE RESTRICT,

    details TEXT , -- Additional Information 
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    -- Type and ID go together
    CHECK ((entity_type IS NULL) = (entity_id IS NULL))
);


--INCIDENTS // A security case the team has to investigate and solve
 CREATE TABLE IF NOT EXISTS INCIDENTS(
    incident_id SERIAL PRIMARY KEY,

 -- we use foreign keys according to user_id 
       user_id INTEGER NOT NULL,
       created_by INTEGER NOT NULL,

     FOREIGN KEY (created_by) REFERENCES USERS(user_id)-- USER who created the incident 
      ON UPDATE  CASCADE ON DELETE RESTRICT,
        assigned_to INTEGER NOT NULL, -- the assigned analyst 
     FOREIGN KEY (assigned_to) REFERENCES USERS(user_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    title   VARCHAR(100) NOT NULL, -- Incident title 
    description TEXT,
    severity VARCHAR(10) NOT NULL, -- SEVERITY of the incident high ,low ...
    status VARCHAR(20) NOT NULL DEFAULT 'OPEN', --
    opend_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    closed_at TIMESTAMPTZ,
     CONSTRAINT CK_Incidents_Severity
        CHECK (severity IN ('Low','Medium','High','Critical')),
    CONSTRAINT CK_Incidents_Status
        CHECK (status IN ('Open','In Progress','Closed'))
);





  






