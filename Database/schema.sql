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
--- ROLES Table // Stores the diffrent application
----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS ROLES(
    role_id INTEGER  PRIMARY KEY,
    role_name VARCHAR(20) NOT NULL UNIQUE, -- The role Administrator or Analyst 
    description TEXT -- Role description 
);


---------------------------------------------------------------------------------------------------------------
--  assets relation  :stores information about the oraginzation's IT infrastructure monotored by the SOC
--------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS assets (
    asset_id INTEGER PRIMARY key ,
    asset_name VARCHAR(100) NOT NULL UNIQUE , 
    hostname VARCHAR(100)  UNIQUE ,--network hostname
    ip_address INET,-- INET type that supports IPv4 and IPv6 addresses and validates their forma
    asset_type VARCHAR(50) NOT NULL  ,--server workstation firewll etc
    operating_system VARCHAR(100),
    asset_status VARCHAR(20) DEFAULT 'active',
    CHECK (asset_status IN ('active','inactive','maintenance','decommissioned')),
    asset_location VARCHAR(20) ,--phusical or logical location
    criticality VARCHAR(20) NOT null ,--criticality level
    CHECK(criticality IN('high','low','medium','critical')),
    update_at TIMESTAMP, --last modification date
    asset_description TEXT -- additional information 
);
------------------------------------------------------------------------------------------------------------------
 --event_sources :stores information about the systems and tools that generate security events collected by the SOC.
-------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS event_sources (
    source_id INTEGER PRIMARY KEY ,
    source_name VARCHAR(100) NOT NULL ,
    source_type VARCHAR(100) NOT NULL ,
    vendor VARCHAR(100), --manufactor or provider
    product_name VARCHAR(100),
    ip_address INET,
    collection_method VARCHAR (100),
    last_seen_at TIMESTAMP -- last received event

 );

 --------------------------------------------------------------------------------------------------------------------------
 --A detection rule is a predefined condition used by a SOC system to identify suspicious or potentially malicious activity
 ----------------------------------------------------------------------------------------------------------------------------
 CREATE TABLE IF NOT EXISTS detection_rule(
    rule_id INTEGER PRIMARY KEY ,
    rule_name VARCHAR(100) NOT NULL UNIQUE ,
    rule_description TEXT NOT NULL,
    rule_condition TEXT ,
    is_active BOOLEAN  NOT NULL DEFAULT TRUE ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ  NULL 
 );

-------------------------------------------------------------------------------------------------------------------
--vulnerabilities:a weakness in a system, application, or network that could be exploited by an attacker
-------------------------------------------------------------------------------------------------------------------
 CREATE TABLE IF NOT EXISTS vulnerabilities(
   vulnerability_id INTEGER PRIMARY KEY,
   vulnerability_name VARCHAR(100) NOT NULL,
   risk_level VARCHAR(20) NOT NULL CHECK (risk_level IN('low', 'medium', 'high', 'critical'))

    );

----------------------------------------------------------------------------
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
------------------------------------------------------------------------------------------
 --security_events:Records activities observed by monitoring systems.
 -------------------------------------------------------------------------------------------
 CREATE TABLE IF NOT EXISTS security_events(
event_id INTEGER PRIMARY KEY  , 
event_type VARCHAR(100) NOT NULL ,
event_description TEXT,
event_timestamp TIMESTAMPTZ,
severity VARCHAR(50), --Indicates how serious the event is considered.
CHECK(severity IN('low','high','medium')),

source_id INTEGER NOT NULL,
FOREIGN KEY(source_id) REFERENCES event_sources(source_id), --	Identifies which event source generated the event

asset_id INTEGER NOT NULL,
FOREIGN KEY(asset_id) REFERENCES assets(asset_id)--	Identifies which event source generated the event
 );

--------------------------------------------------------------------------------------------------------------------------------------
--Alert:is a notification generated by the SOC 
----------------------------------------------------------------------------------------------------------------------------------------
 CREATE TABLE IF NOT EXISTS alert ( 
   alert_id INTEGER PRIMARY key ,
   alert_name VARCHAR (100) NOT NULL ,
   created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP NOT NULL,
   severity VARCHAR (20) NOT NULL ,
   CHECK (severity IN('low','high','medium')),
   rule_id INTEGER ,
   event_id INTEGER ,
   FOREIGN KEY (rule_id) REFERENCES detection_rule(rule_id),
   FOREIGN KEY(event_id) REFERENCES security_events (event_id)
);

    -------------------------------------------------------------------------------------------------------------------------
     -- asset_vulnerabilities :relationship (many to many ) between assets and vulnerabilities
    ---------------------------------------------------------------------------------------------------------------------------
    CREATE TABLE IF NOT EXISTS asset_vulnerabilities(
      asset_id INTEGER ,
      vulnerability_id INTEGER,
     PRIMARY KEY (asset_id ,vulnerability_id),
        FOREIGN KEY (asset_id) REFERENCES assets(asset_id),
    FOREIGN KEY (vulnerability_id) REFERENCES vulnerabilities(vulnerability_id)
    );
    -------------------------------------------------------------------------------------------------------------------------------
    --The notifications : table stores messages sent to SOC users to inform them about security alerts.
    ------------------------------------------------------------------------------------------------------------------------------------
   CREATE TABLE IF NOT EXISTS notifications(
    notification_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL,
    FOREIGN KEY (user_id) REFERENCES USERS(user_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    alert_id INTEGER NOT NULL,
    FOREIGN KEY (alert_id) REFERENCES ALERT(alert_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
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
