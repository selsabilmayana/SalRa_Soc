// Signup, login, logout
const router = require('express').Router();
const bcrypt = require('bcryptjs');
const pool = require('../dbConnection');

// creates a user and gives a role, in one transaction
async function createUser({ username, full_name, email, password }, role) {

  
  const hash = await bcrypt.hash(password, 10);
  const db = await pool.connect();
     try {
      await db.query('BEGIN');
    const { rows } = await db.query(
      `INSERT INTO users (username, full_name, email, password_hash)
       VALUES ($1,$2,$3,$4) RETURNING user_id`, [username, full_name, email, hash]);


   await db.query(
      `INSERT INTO user_roles (user_id, role_id)
       SELECT $1, role_id FROM roles WHERE role_name = $2`, [rows[0].user_id, role]);

       
    await db.query('COMMIT');
  } catch (err) {
    await db.query('ROLLBACK');
    throw err;
  } finally {
    db.release();}
  }

router.post('/signup', async (req, res) => {
  const b = req.body || {};
  if (!b.username || !b.full_name || !b.email || String(b.password || '').length < 8)
    return res.status(400).send('Fill all fields (password: 8 characters or more)');
  try {
    await createUser(b, 'Analyst'); // nobody can choose their own role
    res.status(201).send('Account created');
  } 
   catch (err) {
    console.log('Error:', err.message);
    res.status(400).send(err.code === '23505' ? 'Username or email already used' : 'Signup failed');
  }
});

router.post('/login', async (req, res) => {
  const { username, password } = req.body || {};
  try {
    const { rows } = await pool.query(
      `SELECT u.user_id, u.username, u.password_hash, r.role_name
       FROM users u
       LEFT JOIN user_roles ur ON ur.user_id = u.user_id
       LEFT JOIN roles r ON r.role_id = ur.role_id
       WHERE u.username = $1 AND u.is_active ORDER BY r.role_id`, [username]);
    const u = rows[0];
    if (!u || !(await bcrypt.compare(String(password || ''), u.password_hash)))
      return res.status(401).send('Wrong username or password');
    req.session.regenerate(() => {
      req.session.user = { id: u.user_id, name: u.username, role: u.role_name };
      res.json(req.session.user);
    });
  } catch (err) {
    console.log('Error:', err.message);
    res.status(500).send('Login failed');
  }
});

router.post('/logout', (req, res) => req.session.destroy(() => res.send('Logged out')));

const requireLogin = (req, res, next) =>
  req.session.user ? next() : res.status(401).send('Please log in');
const requireRole = (...roles) => (req, res, next) =>
  roles.includes(req.session.user.role) ? next() : res.status(403).send('Not allowed for your role');
router.get('/me', requireLogin, (req, res) => res.json(req.session.user));

module.exports = { router, requireLogin, requireRole, createUser };
