const express = require('express'); // loading the web library
const cors = require('cors');

const app = express(); 

app.use(cors());
app.use(express.json()); 


// 
const incidentRoutes = require('./routes/incidentRoutes') // importing the incident routes
const updateRoutes = require('./routes/updateRoutes');

app.get('/', (req, res) => { // what to do if someone visits the route /
  console.log('Someone visited /');
  res.send('SOC backend is running');
});

// ROUTES

//Incidents
app.use('/incidents',incidentRoutes);

// Incidents Updates
app.use('/updates', updateRoutes);

// start the server  on the port 3000
app.listen(3000, () => {
  console.log('Server on http://localhost:3000');
});



