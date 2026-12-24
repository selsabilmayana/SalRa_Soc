------------------
-- Assets DATA 
------------------
INSERT INTO assets (asset_id, asset_name, hostname, ip_address, asset_type, operating_system, asset_status, asset_location, criticality, update_at, asset_description)
VALUES
( 1, 'Web Server', 'web-server-01', '192.168.1.10', 'Server', 'Ubuntu Linux', 'active', 'DMZ', 'critical', CURRENT_TIMESTAMP, 'Hosts the company website'),

(2, 'Database Server', 'db-server-01', '192.168.1.20', 'Server', 'Ubuntu Linux', 'active', 'Internal', 'critical', CURRENT_TIMESTAMP, 'Stores application databases'),

(3,'Employee PC 01', 'workstation-01', '192.168.1.30', 'Workstation', 'Windows 11', 'active', 'Office', 'medium', CURRENT_TIMESTAMP, 'Employee workstation'),
 (4, 'Firewall ', 'firewall-01', '192.168.1.1', 'Firewall', 'FortiOS', 'active', 'DMZ', 'high', CURRENT_TIMESTAMP, 'Protects the internal network'),

(5, 'Monitoring Server', 'soc-server-01', '192.168.1.40', 'Server', 'Kali Linux', 'active', 'SOC Room', 'high', CURRENT_TIMESTAMP, 'Monitors security activities'),
 (6, 'Mail Server', 'mail-server-01', '192.168.1.50', 'Server', 'Ubuntu Linux', 'active', 'Internal', 'high', CURRENT_TIMESTAMP, 'Manages company email'),
(7, 'DNS Server', 'dns-server-01', '192.168.1.51', 'Server', 'Ubuntu Linux', 'active', 'Internal', 'high', CURRENT_TIMESTAMP, 'Resolves domain names'),
(8, 'Employee PC 02', 'workstation-02', '192.168.1.31', 'Workstation', 'Windows 10', 'active', 'Office', 'low', CURRENT_TIMESTAMP, 'Employee workstation'),
(9, 'Employee PC 03', 'workstation-03', '192.168.1.32', 'Workstation', 'Windows 11', 'active', 'Office', 'medium', CURRENT_TIMESTAMP, 'Employee workstation'),
(10, 'Backup Server', 'backup-server-01', '192.168.1.60', 'Server', 'Ubuntu Linux', 'active', 'Internal', 'high', CURRENT_TIMESTAMP, 'Stores backup copies'),
 (11,  'VPN Gateway', 'vpn-gateway-01', '192.168.1.2', 'Network Device', 'FortiOS', 'active', 'DMZ', 'critical', CURRENT_TIMESTAMP, 'Provides secure remote access'),
(12, 'File Server', 'file-server-01', '192.168.1.70', 'Server', 'Windows Server 2022', 'active', 'Internal', 'high', CURRENT_TIMESTAMP, 'Stores shared company files'),
 (13, 'Development Server', 'dev-server-01', '192.168.1.80', 'Server', 'Ubuntu Linux', 'maintenance', 'Internal', 'medium', CURRENT_TIMESTAMP, 'Hosts development applications'),
 (14, 'Employee Laptop', 'laptop-01', '192.168.1.33', 'Laptop', 'Windows 11', 'inactive', 'Office', 'low', CURRENT_TIMESTAMP, 'Employee laptop'),
(15, 'IDS Sensor', 'ids-sensor-01', '192.168.1.90', 'Security Device', 'Kali Linux', 'active', 'DMZ', 'critical', CURRENT_TIMESTAMP, 'Detects suspicious network activity')
ON CONFLICT (asset_id) DO NOTHING;
-------------------------------------
-- event_sources DATA 
--------------------------------------

INSERT INTO event_sources (source_id,source_name,source_type,vendor,product_name,ip_address,collection_method, last_seen_at
)
VALUES
(1, 'firewall logs',  'network security',   'fortinet', 'fortigate', '192.168.1.1', 'syslog', CURRENT_TIMESTAMP), 

 (2, 'web server logs', 'web server', 'apache', 'apache http server', '192.168.1.10', 'file monitoring', CURRENT_TIMESTAMP),
 
 (3, 'database audit logs', 'database', 'postgresql', 'postgresql database', '192.168.1.20', 'database auditing', CURRENT_TIMESTAMP),
(4, 'endpoint monitoring', 'endpoint security', 'microsoft', 'defender for endpoint', '192.168.1.101', 'agent', CURRENT_TIMESTAMP),
 (5, 'dns logs', 'dns monitoring', 'isc', 'bind dns', '192.168.1.30', 'syslog', CURRENT_TIMESTAMP),
(6, 'mail server logs', 'email security', 'postfix', 'postfix mail server', '192.168.1.40', 'file monitoring', CURRENT_TIMESTAMP),
 (7, 'ids sensor', 'intrusion detection', 'snort', 'snort ids', '192.168.1.5', 'network monitoring', CURRENT_TIMESTAMP),
(8, 'vpn gateway logs', 'remote access', 'openvpn', 'openvpn server', '192.168.1.3', 'syslog', CURRENT_TIMESTAMP),
  (9, 'windows event logs', 'system monitoring', 'microsoft', 'windows event viewer', '192.168.1.102', 'agent', CURRENT_TIMESTAMP),
 (10, 'backup monitoring', 'backup security', 'veeam', 'veeam backup', '192.168.1.50', 'api integration', CURRENT_TIMESTAMP),
(11, 'switch logs', 'network monitoring', 'cisco', 'cisco ios', '192.168.1.2', 'syslog', CURRENT_TIMESTAMP),

 (12, 'application logs', 'application monitoring', 'ubuntu', 'application server logs', '192.168.1.60', 'file monitoring', CURRENT_TIMESTAMP),
 (13, 'security monitoring', 'security analytics', 'elastic', 'elastic stack', '192.168.1.80', 'agent', CURRENT_TIMESTAMP)
ON CONFLICT DO NOTHING;
 
 -----------------------------------
 --Detection rule DATA
 -----------------------------------

INSERT INTO detection_rule (rule_id,rule_name,rule_description,rule_condition,is_active)
VALUES
(1, 'multiple failed logins', 'detects repeated failed login attempts', 'failed login attempts > 5 within 5 minutes', TRUE),
 
(2, 'sql injection attempt', 'detects possible sql injection activity', 'request contains suspicious sql patterns', TRUE),

(3, 'port scanning', 'detects scanning of multiple network ports', 'multiple connection attempts to different ports', TRUE),

(4, 'malware detection', 'detects malware activity on endpoints', 'antivirus reports malicious file', TRUE),

(5, 'unusual network traffic', 'detects abnormal network traffic volume', 'traffic volume exceeds normal threshold', TRUE),

(6, 'unauthorized access', 'detects access from unauthorized users', 'login from unauthorized account', TRUE),

(7, 'dns tunneling', 'detects suspicious dns queries', 'unusually long or frequent dns requests', TRUE),

(8, 'brute force attack', 'detects repeated authentication attempts', 'failed authentication attempts > 10', TRUE),

(9, 'suspicious file activity', 'detects unusual file modifications', 'sensitive files modified unexpectedly', TRUE),

(10, 'privilege escalation', 'detects unauthorized privilege changes', 'user privileges increase unexpectedly', TRUE),

(11, 'denial of service', 'detects possible denial of service activity', 'excessive requests within a short period', TRUE),

(12, 'data exfiltration', 'detects unusual outbound data transfers', 'outbound data volume exceeds threshold', TRUE),

(13, 'vpn suspicious login', 'detects unusual vpn login activity', 'vpn login from unusual location or device', TRUE),

(14, 'unauthorized usb device', 'detects connection of unapproved usb devices', 'unknown usb device connected to workstation', TRUE),

(15, 'suspicious email attachment', 'detects potentially malicious email attachments', 'attachment flagged by email security scanner', TRUE)
ON CONFLICT DO NOTHING;
----------------------------------
--vulenrabilities DATA
----------------------------------
INSERT INTO vulnerabilities (vulnerability_id, vulnerability_name, risk_level)
VALUES

(1, 'SQL Injection', 'critical'),

(2, 'Cross-Site Scripting (XSS)', 'high'),

(3, 'Broken Authentication', 'critical'),

(4, 'Sensitive Data Exposure', 'high'),

(5, 'Security Misconfiguration', 'medium'),

(6, 'Outdated Software', 'high'),

(7, 'Weak Password Policy', 'medium'),

(8, 'Unpatched Operating System', 'critical'),

(9, 'Insecure Direct Object Reference (IDOR)', 'high'),

(10, 'Directory Traversal', 'high'),

(11, 'Missing HTTPS Encryption', 'high'),

(12, 'Open Network Ports', 'medium'),

(13, 'Insufficient Access Control', 'high'),

(14, 'Information Disclosure', 'low'),

(15, 'Improper Error Handling', 'low')
ON CONFLICT DO NOTHING;
---------------------------
--  Security envents DATA
---------------------------
INSERT INTO security_events (event_id, event_type, event_description, event_timestamp, severity, source_id, asset_id)
VALUES
 (1, 'Failed Login', 'Multiple failed login attempts detected on the web server', CURRENT_TIMESTAMP - INTERVAL '1 hour', 'high', 9, 3),
  (2, 'SQL Injection', 'Suspicious SQL injection pattern detected in HTTP requests', CURRENT_TIMESTAMP - INTERVAL '2 hours', 'high', 2, 1),
  ( 3, 'Port Scanning', 'Multiple connection attempts detected on different network ports', CURRENT_TIMESTAMP - INTERVAL '3 hours', 'medium', 1, 4),
  (4, 'Malware Detection', 'Malicious file detected on an employee workstation', CURRENT_TIMESTAMP - INTERVAL '4 hours', 'high', 4, 8),
 (5, 'Unusual Network Traffic', 'Abnormal outbound traffic volume detected', CURRENT_TIMESTAMP - INTERVAL '5 hours', 'medium', 1, 5),
 (6, 'Unauthorized Access', 'Unauthorized login attempt detected on the database server', CURRENT_TIMESTAMP - INTERVAL '6 hours', 'high', 3, 2),
 (7, 'DNS Tunneling', 'Unusually long DNS queries detected by DNS monitoring', CURRENT_TIMESTAMP - INTERVAL '7 hours', 'medium', 5, 7),
 (8, 'Brute Force Attack', 'Repeated authentication failures detected on the VPN gateway', CURRENT_TIMESTAMP - INTERVAL '8 hours', 'high', 8, 11),
 (9, 'Suspicious File Activity', 'Unexpected modifications detected on shared files', CURRENT_TIMESTAMP - INTERVAL '9 hours', 'medium', 2, 12),
 (10, 'Privilege Escalation', 'Unexpected user privilege changes detected on a workstation', CURRENT_TIMESTAMP - INTERVAL '10 hours', 'high', 9, 3),
 (11, 'Denial of Service', 'Abnormally high number of requests detected on the web server', CURRENT_TIMESTAMP - INTERVAL '11 hours', 'high', 2, 1),
 (12, 'Data Exfiltration', 'Unusual outbound data transfer detected from the file server', CURRENT_TIMESTAMP - INTERVAL '12 hours', 'high', 1, 12),
 (13, 'Suspicious VPN Login', 'VPN login detected from an unusual location', CURRENT_TIMESTAMP - INTERVAL '13 hours', 'medium', 8, 11),
 (14, 'Unauthorized USB Device', 'Unknown USB device connection detected on an employee PC', CURRENT_TIMESTAMP - INTERVAL '14 hours', 'medium', 9, 9),
 (15, 'Suspicious Email Attachment', 'Potentially malicious email attachment detected', CURRENT_TIMESTAMP - INTERVAL '15 hours', 'high', 6, 6),
 (16, 'Firewall Configuration Change', 'Unexpected firewall configuration modification detected', CURRENT_TIMESTAMP - INTERVAL '16 hours', 'medium', 1, 4),
  (17, 'IDS Alert', 'Intrusion detection sensor reported suspicious network activity', CURRENT_TIMESTAMP - INTERVAL '17 hours', 'high', 7, 15)
ON CONFLICT DO NOTHING;

--------------------------
--  Alert DATA
--------------------------
INSERT INTO alert (alert_id, alert_name, created_at, severity, rule_id, event_id)
VALUES
 (1, 'Failed login attempts', CURRENT_TIMESTAMP, 'high', 1, 1),
( 2, 'SQL injection detected', CURRENT_TIMESTAMP, 'high', 2, 2),
 
 (3, 'Port scanning activity', CURRENT_TIMESTAMP, 'medium', 3, 3),
(4, 'Malware detected', CURRENT_TIMESTAMP, 'high', 4, 4),

(5, 'Unusual network traffic', CURRENT_TIMESTAMP, 'medium', 5, 5),

(6, 'Unauthorized access', CURRENT_TIMESTAMP, 'high', 6, 6),

(7, 'Suspicious DNS queries', CURRENT_TIMESTAMP, 'medium', 7, 7),

(8, 'Brute force attack', CURRENT_TIMESTAMP, 'high', 8, 8),

(9, 'Suspicious file modification', CURRENT_TIMESTAMP, 'medium', 9, 9),

(10, 'Privilege escalation', CURRENT_TIMESTAMP, 'high', 10, 10),

(11, 'Denial of service attack', CURRENT_TIMESTAMP, 'high', 11, 11),
(12, 'Data exfiltration detected', CURRENT_TIMESTAMP, 'high', 12, 12),
(13, 'Suspicious VPN login', CURRENT_TIMESTAMP, 'medium', 13, 13),
(14, 'Unknown USB device connected', CURRENT_TIMESTAMP, 'medium', 14, 14),

(15, 'Suspicious email attachment', CURRENT_TIMESTAMP, 'high', 15, 15)
ON CONFLICT DO NOTHING;

 ------------------------
-- asset_vulnerabilities
--------------------------
INSERT INTO asset_vulnerabilities (asset_id, vulnerability_id)
VALUES
(1, 1),
(1, 2),
(2, 3),
(2, 4),
(3, 7),
(3, 9),
(4, 12),
(5, 5),
(5, 8),
(6, 11),
(7, 10),
(8, 6),
(9, 13),
(11, 14),
(12, 15)
ON CONFLICT DO NOTHING;

-------------------------------
-- Notification DATA
-------------------------------
