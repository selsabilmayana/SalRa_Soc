
// database connection

require('dotenv').config(); // read and load the values of .env in the program
const { Pool } = require('pg'); // takes the pool tool from pg (postgresql library)

 // creating a pool > a group of reusable db connections

const pool = new Pool({
  connectionString: process.env.DATABASE_URL, // taking the address of the connection from the .env
  ssl: { rejectUnauthorized: false } // encrypted, certificate not verified
});

module.exports = pool;