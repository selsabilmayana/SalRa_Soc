// Incidents Routes


const express = require('express');
const pool = require('../dbConnection');
const router = express.Router();

router.get('/', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM INCIDENTS ORDER BY incident_id');
    res.json(result.rows);
  } catch (err) {
    console.log('Error:', err.message);
    res.status(500).send('Database error');
  }
});

module.exports = router;