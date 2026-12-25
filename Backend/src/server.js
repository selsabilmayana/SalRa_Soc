



const express = require('express'); // loading the web library
const app = express(); // app is our server
// the async function
app.get('/', (req, res) => { // what to do if someone visits /

    console.log('SOC IS RUNNING!');
    res.send('SOC backend is running'); // we send it to the browser
 
});
// starts the server on port 3000
app.listen(3000, () => console.log('Server on http://localhost:3000'));