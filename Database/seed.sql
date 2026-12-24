------------------
-- Assets DATA 
------------------


-------------------------------------
-- event_sources DATA 
--------------------------------------

INSERT INTO event_sources (source_id,source_name,source_type,vendor,product_name,ip_address,collection_method, last_seen_at
)
VALUES
(1, 'firewall logs', 'network security', 'fortinet', 'fortigate', '192.168.1.1', 'syslog', CURRENT_TIMESTAMP),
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
(13, 'security monitoring', 'security analytics', 'elastic', 'elastic stack', '192.168.1.80', 'agent', CURRENT_TIMESTAMP);
 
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
(15, 'suspicious email attachment', 'detects potentially malicious email attachments', 'attachment flagged by email security scanner', TRUE);