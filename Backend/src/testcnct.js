const pool = require('./dbConnection');

pool.query('SELECT COUNT(*) FROM incidents')
  .then(result => console.log('Connected! Incidents:', result.rows[0].count))
  .catch(err => console.log('Error:', err.message))
  //.finally(() => pool.end());