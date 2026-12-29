// Incidents Routes


const express = require('express');
const pool = require('../dbConnection');
const router = express.Router();

// Get /incidents : read  incidents form the db

router.get('/', async (req, res) => {
  try {
    const result = await pool.query('SELECT * FROM INCIDENTS ORDER BY incident_id');
    res.json(result.rows);
  } catch (err) {
    console.log('Error:', err.message);
    res.status(500).send('Database error');
  }
});

// POST /incidents : create new incidnet 

router.post('/', async(req, res)=>{
    const { title, description, severity, created_by, assigned_to,} = req.body || {}; // the data that the user will fill,,  --{} avoids crash if nothing is sent--
    if(!title  || !description|| !severity || !created_by ) {
        return res.status(400).send('title ,severity , desc created_bby are required'); // if the values are missing we send 400= bad request (user error status)

    }

    try{
        const result = await pool.query(
      `INSERT INTO incidents (title, description, severity, created_by, assigned_to, status)
               VALUES ($1, $2, $3, $4, $5, 'Open') 
       RETURNING *`, // returning * gives the new row back 
      [title, description, severity, created_by, assigned_to ?? null] // ?? means if there is no data put null
    );
    
    res.status(201).json(result.rows[0]); // 201 = created; rows[0] = the new incident
  } catch (err) {
    console.log('Error:', err.message);   // the real reason, for you
    res.status(500).send('Database error'); // a simple message for the user
  }

    }
);


// ---- in update and delete we will use the id sent per address


// PUT /incidents/:id : edit an incident

router.put('/:id', async (req, res) => {
  // values to change; the ones not sent are undefined
  const { title, description, severity, status, assigned_to } = req.body || {};

  try {
    const result = await pool.query(
         // COALESCE(new, old) keeps the old value if no new one was sent
      // CASE fills closed_at when the status is Closed, else empties it
      `UPDATE incidents SET
         title  = COALESCE($1, title), 
         description = COALESCE($2, description),
         severity = COALESCE($3, severity),
         status = COALESCE($4::varchar, status),
         assigned_to = COALESCE($5, assigned_to),


          closed_at  = CASE WHEN COALESCE($4::varchar, status) = 'Closed'
                         THEN COALESCE(closed_at, CURRENT_TIMESTAMP)
                        ELSE NULL END
       WHERE incident_id = $6
       RETURNING *`,
      // $1 to $6 in this order> $6 is the id from the address
      [title, description, severity, status, assigned_to, req.params.id]
    );
    // no row changed: id does not exist
    if (result.rowCount === 0) return res.status(404).send('Incident not found');
    res.json(result.rows[0]); // send back the edited incident
  } 
  catch (err) {
    console.log('Error:', err.message);
    res.status(500).send('Database error');
  }
});



// DELETE /incidents/:id : remove an incident

router.delete('/:id', async (req, res) => {
  try {
    const result = await pool.query(
          'DELETE FROM incidents WHERE incident_id = $1', // only this one
      [req.params.id] // using params method to hold the values from the address -- for /incidents/17, req.params.id is 17 
    );
    if (result.rowCount === 0) return res.status(404).send('Incident not found'); // we looping in the tuples looking for the target id 
    res.send('Incident deleted');
  }
  
  catch (err) {
    console.log('Error:', err.message);
    // other rows still use this incident (ON DELETE RESTRICT)

    if (err.code === '23503') return res.status(409).send('Incident has related records');
    res.status(500).send('Database error');
  }
});

module.exports = router;