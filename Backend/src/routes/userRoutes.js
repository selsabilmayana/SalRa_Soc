// Users CRUD (Admin only)
const router = require('express').Router();
const bcrypt = require('bcryptjs');
const pool = require('../dbConnection');
const { createUser } = require('./authRoutes');

const fail = (res, err) => {
  console.log('Error:', err.message);
  if (err.code === '23505') return res.status(409).send('Username or email already used')
  if (err.code === '23503') return res.status(409).send('User has related records: set active to false')
  res.status(500).send('Database error')
}
// GET 
router.get('/', async (req, res) => {
  try {
    const { rows } = await pool.query(  // never send password_hash
     'SELECT user_id, username, full_name, email, is_active FROM users ORDER BY user_id');
    res.json(rows);
  } 
  catch (err) { fail(res, err); }
})

router.post('/', async (req, res) => {
  const b = req.body || {};
  if (!b.username || !b.full_name || !b.email || !b.password)
    return res.status(400).send('All fields are required');
  try {
    await createUser(b, 'Analyst');
    res.status(201).send('User created');
  } catch (err) { fail(res, err); }
});

router.put('/:id', async (req, res) => {
  const { username, full_name, email, password, is_active } = req.body || {};
  try {
    const hash = password ? await bcrypt.hash(password, 10) : null;
    const result = await pool.query(
      `UPDATE users SET username = COALESCE($1, username), full_name = COALESCE($2, full_name),
         email = COALESCE($3, email), password_hash = COALESCE($4, password_hash),
         is_active = COALESCE($5, is_active) WHERE user_id = $6`,
      [username, full_name, email, hash, is_active, req.params.id]);
    if (!result.rowCount) return res.status(404).send('User not found');
    res.send('User updated');
  } catch (err) { fail(res, err); }
});

router.delete('/:id', async (req, res) => {
  if (Number(req.params.id) === req.session.user.id)
    return res.status(400).send('You cannot delete yourself');
  try {
    const result = await pool.query('DELETE FROM users WHERE user_id = $1', [req.params.id]);
    if (!result.rowCount) return res.status(404).send('User not found');
    res.send('User deleted');
  } catch (err) { fail(res, err); }
});

module.exports = router;
