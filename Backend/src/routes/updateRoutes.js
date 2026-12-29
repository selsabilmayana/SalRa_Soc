// Incident Updates Routes


const express = require('express');
const pool = require('../dbConnection');
const router = express.Router();

// GET /updates  read all notes


router.get('/', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM incident_updates ORDER BY update_id');
    res.json(result.rows);
  } catch (err) {
    console.log('Error:', err.message);
    res.status(500).send('Database error');
    }
}
  );

// POST /updates : add a note

router.post('/', async (req, res) =>{
  const { incident_id, user_id, update_type, update_text } = req.body || {};
  if (!incident_id || !user_id || !update_type || !update_text) {
    return res.status(400).send('incident_id, user_id, update_type and update_text are required');
  }
  try {
    const result = await pool.query(
          `INSERT INTO incident_updates (incident_id, user_id, update_type, update_text)
           VALUES ($1, $2, $3, $4)
             RETURNING *`,
      [incident_id, user_id, update_type, update_text]
    )
    res.status(201).json(result.rows[0]);
  } catch (err) {
    console.log('Error:', err.message);
    // 23503 = unknown incident or user, 23514 =type not allowed
       if (err.code === '23503' || err.code === '23514') return res.status(400).send('Invalid value');
    res.status(500).send('Database error');
  }
} );



// PUT /updates/:id : edit a note


router.put('/:id', async (req, res) => {
  const { update_type, update_text } = req.body || {};
  try {
    const result = await pool.query(
      `UPDATE incident_updates SET
         update_type = COALESCE($1, update_type),
         update_text = COALESCE($2, update_text)
       WHERE update_id = $3
       RETURNING *`,
      [update_type, update_text, req.params.id]
     );
    if (result.rowCount === 0) return res.status(404).send('Update not found')
    res.json(result.rows[0]);
  } catch (err) {
    console.log('Error:', err.message)
    if (err.code === '23514') return res.status(400).send('Invalid value');
    res.status(500).send('Database error')
  }
}  );

// DELETE /updates/:id : remove a note


router.delete('/:id', async (req, res) => {
  try {
    const result = await pool.query(
      'DELETE FROM incident_updates WHERE update_id = $1',
      [req.params.id] 
    );
    if (result.rowCount === 0) return res.status(404).send('Update not found');
    res.send('Update deleted');
  } catch (err) {
    console.log('Error:', err.message)
    res.status(500).send('Database error')
  }
})

module.exports = router;