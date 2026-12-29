// Read-only tables, dashboard numbers and analytical queries


const router = require('express').Router();
const pool = require('../dbConnection');

// fixed list: the browser can never choose a table name freely
const tables = ['assets','event_sources','security_events','detection_rule','alert','vulnerabilities',
  'asset_vulnerabilities','incident_alerts','response_actions','notifications','audit_logs'];

const queries = {
  stats: `SELECT (SELECT COUNT(*) FROM assets) AS assets, (SELECT COUNT(*) FROM security_events) AS events,
    (SELECT COUNT(*) FROM alert) AS alerts, (SELECT COUNT(*) FROM incidents WHERE status <> 'Closed') AS open_incidents`,
  severity: `SELECT severity, COUNT(*) AS total FROM alert GROUP BY severity`,
  q1: `SELECT u.username, COUNT(*) AS incidents FROM incidents i JOIN users u ON u.user_id = i.assigned_to
    GROUP BY u.username ORDER BY incidents DESC`,
  q2: `SELECT a.asset_name, COUNT(*) AS events FROM assets a JOIN security_events e ON e.asset_id = a.asset_id
    GROUP BY a.asset_name HAVING COUNT(*) > 1 ORDER BY events DESC`,
  q3: `SELECT i.title, al.alert_name FROM incidents i JOIN incident_alerts ia ON ia.incident_id = i.incident_id
    JOIN alert al ON al.alert_id = ia.alert_id ORDER BY i.incident_id`,
  q4: `SELECT title, severity FROM incidents WHERE incident_id NOT IN (SELECT incident_id FROM incident_updates)`,
  q5: `SELECT severity, COUNT(*) AS total,
    ROUND(AVG(EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - created_at)) / 3600), 1) AS avg_age_hours
    FROM alert GROUP BY severity`
};

router.get('/:name', async (req, res) => {
  const { name } = req.params;
  let sql = Object.hasOwn(queries, name) ? queries[name] : null;
  if (tables.includes(name)) sql = `SELECT * FROM ${name} LIMIT 200`;
  if (!sql) return res.status(404).send('Unknown data');
  if (name === 'audit_logs' && req.session.user.role !== 'Admin') return res.status(403).send('Admin only');
  try {
    res.json((await pool.query(sql)).rows);
  } catch (err) {
    console.log('Error:', err.message);
    res.status(500).send('Database error');
  }
});

module.exports = router;
