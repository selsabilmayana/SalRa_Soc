const path = require('path');
const crypto = require('crypto');
const express = require('express');
const session = require('express-session');
const { router: authRoutes, requireLogin, requireRole } = require('./routes/authRoutes');

const app = express();
app.use(express.json());
app.use(session(
  {
  secret: process.env.SESSION_SECRET || crypto.randomBytes(32).toString('hex'),
  resave: false, saveUninitialized: false,
  cookie:{ httpOnly: true, sameSite: 'lax', maxAge: 2 * 60 * 60 * 1000 }
 })
)
app.use(express.static(path.join(__dirname, '../../Frontend')));
app.use('/auth', authRoutes);

// only Admin and Manager can delete
const canDelete = (req, res, next) =>
 req.method === 'DELETE' ? requireRole('Admin', 'Manager')(req, res, next) : next();
// the author is the logged-in user not what the browser sends
const setAuthor = field => (req, res, next) => {
  if (req.method === 'POST') req.body = { ...req.body, [field]: req.session.user.id };
  next();
};

app.use('/incidents',requireLogin, canDelete, setAuthor('created_by'), require('./routes/incidentRoutes'))
app.use('/updates', requireLogin, canDelete, setAuthor('user_id'), require('./routes/updateRoutes'))
app.use('/users', requireLogin, requireRole('Admin'), require('./routes/userRoutes'))
app.use('/data', requireLogin, require('./routes/dataRoutes'))

app.listen(3000, () => console.log('Server on http://localhost:3000'))
