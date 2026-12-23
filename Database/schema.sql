--- Creating The System Schema ---
--------------------------------------------------------------------------------
---- USERS Table //  people who can log in ,Passwords are stored as hashes only
--------------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS USERS(
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(20) NOT NULL UNIQUE,
    full_name VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL ,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ---DEFAULT value used when there is no  inserted data 
    );  
 
----------------------------------------------------------------------------
--- ROLES Table // Stores the diffrent application roles
----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS ROLES(
    role_id INTEGER  PRIMARY KEY,
    role_name VARCHAR(20) NOT NULL UNIQUE, -- The role Administrator or Analyst 
    description TEXT -- Role description 
);

---------------------------------------------------------------------------
---USER_ROLES // Connect users with their roles 
---------------------------------------------------------------------------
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

------------------------------------------------------------------------------
--- AUDIT_LOGS // Records who did what
------------------------------------------------------------------------------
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

--------------------------------------------------------------------------------
--INCIDENTS // A security case the team has to investigate and solve
--------------------------------------------------------------------------------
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
    opend_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, -- the opening date of the case
    closed_at TIMESTAMPTZ, -- When the case is solved 
     CONSTRAINT CK_Incidents_Severity
        CHECK (severity IN ('Low','Medium','High','Critical')),
    CONSTRAINT CK_Incidents_Status
        CHECK (status IN ('Open','In Progress','Closed'))
);

-------------------------------------------------------------------------------
-- INCIDENT UPDATES // Progress notes of an incident
-------------------------------------------------------------------------------
--Is the progress diary of an incident, each row is the one note saying what's new
 
CREATE TABLE IF NOT EXISTS INCIDENT_UPDATES(
 update_id SERIAL PRIMARY KEY,
 incident_id  INTEGER NOT NULL, -- WE don't put unique  so that the incident could have more than one note 
 FOREIGN KEY (incident_id) REFERENCES INCIDENTS(incident_id)
  ON UPDATE CASCADE ON DELETE RESTRICT,
 user_id  INTEGER NOT NULL , -- the user who wrote , not unique so the user could write several notes  
 FOREIGN KEY (user_id) REFERENCES USERS(user_id)
  ON UPDATE CASCADE ON DELETE RESTRICT,
 update_type VARCHAR(100) NOT NULL, -- kind of note : Comment, Status Change, Finding...
 update_text TEXT  NOT NULL , -- the content of the note 
 created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP -- When it was written
);


-------------------------------------------------------------------------
-- RESPONSE ACTIONS // -- Actions taken to handle an incident
-------------------------------------------------------------------------
-- records what was actually done to handle an incident, such as blocking an IP address or disabling an account
---It differs from incident_updates, which holds notes about progress. An update says "we think the account is compromised"; an action says "account disabled"

CREATE TABLE IF NOT EXISTS RESPONSE_ACTIONS(
    action_id SERIAL PRIMARY KEY,
    incident_id INTEGER NOT NULL, --The incident it responds to
    FOREIGN KEY (incident_id) REFERENCES  INCIDENTS(incident_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    action_type VARCHAR(100) NOT NULL, --Kind: Block IP, Disable Account, Isolate Host, Other
    description TEXT , -- details on the action 
    action_status VARCHAR(100) NOT NULL DEFAULT 'Pending', --Pending, Completed, Failed
    performed_by INTEGER NOT NULL,
    FOREIGN KEY (performed_by) REFERENCES USERS(user_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    performed_at TIMESTAMPTZ , -- NULL while not done (pending)
     CONSTRAINT CK_Action_Type
        CHECK (action_type IN ('Block IP','Disable Account','Isolate Host','Other')),
    CONSTRAINT CK_Action_Status
        CHECK (action_status IN ('Pending','Completed','Failed'))

);


-------------------------------------------------------------------------
-- INCIDENT_ALERTS //
-------------------------------------------------------------------------
-- Links alerts to incidents (many-to-many)

CREATE TABLE IF NOT EXISTS INCIDENT_ALERTS(
    incident_id INTEGER NOT NULL, -- the incident
    FOREIGN KEY (incident_id) REFERENCES INCIDENTS(incident_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    alert_id INTEGER NOT NULL, -- the alert linked to it
    FOREIGN KEY (alert_id) REFERENCES ALERT(alert_id)
      ON UPDATE CASCADE ON DELETE RESTRICT,
    linked_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, -- when it was linked
    PRIMARY KEY (incident_id, alert_id) -- no duplicate links
);




















































































































































































  






