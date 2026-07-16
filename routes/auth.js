const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const pool = require('../config/database');

const router = express.Router();

// POST /api/auth/register
router.post('/register', async (req, res) => {
  try {
    const { full_name, mail, password, role, specialty_id, consultation_fee } = req.body;

    if (!full_name || !mail || !password || !role) {
      return res.status(400).json({ message: 'All fields are required' });
    }
    if (!['doctor', 'patient'].includes(role)) {
      return res.status(400).json({ message: 'Role must be doctor or patient' });
    }

    const [existing] = await pool.query('SELECT id FROM users WHERE mail = ?', [mail]);
    if (existing.length > 0) {
      return res.status(409).json({ message: 'Email already registered' });
    }

    const hashedPassword = await bcrypt.hash(password, 10);

    const [userResult] = await pool.query(
      'INSERT INTO users (full_name, mail, password, role) VALUES (?, ?, ?, ?)',
      [full_name, mail, hashedPassword, role]
    );
    const userId = userResult.insertId;

    let doctorId;
    if (role === 'doctor') {
      if (!specialty_id) {
        return res.status(400).json({ message: 'Specialty is required for doctors' });
      }
      const [docResult] = await pool.query(
        'INSERT INTO doctors (user_id, specialty_id, consultation_fee) VALUES (?, ?, ?)',
        [userId, specialty_id, consultation_fee || 0]
      );
      doctorId = docResult.insertId;
    }

    const token = jwt.sign(
      { id: userId, role, mail },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
    );

    const userData = { id: userId, full_name, mail, role };
    if (doctorId) userData.doctor_id = doctorId;

    res.status(201).json({ token, user: userData });
  } catch (err) {
    console.error('Register error:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

// POST /api/auth/login
router.post('/login', async (req, res) => {
  try {
    const { mail, password } = req.body;

    if (!mail || !password) {
      return res.status(400).json({ message: 'Email and password are required' });
    }

    const [rows] = await pool.query('SELECT * FROM users WHERE mail = ?', [mail]);
    if (rows.length === 0) {
      return res.status(401).json({ message: 'Invalid email or password' });
    }

    const user = rows[0];
    const valid = await bcrypt.compare(password, user.password);
    if (!valid) {
      return res.status(401).json({ message: 'Invalid email or password' });
    }

    const token = jwt.sign(
      { id: user.id, role: user.role, mail: user.mail },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
    );

    const userData = {
      id: user.id,
      full_name: user.full_name,
      mail: user.mail,
      role: user.role,
    };

    if (user.role === 'doctor') {
      const [docRows] = await pool.query('SELECT id FROM doctors WHERE user_id = ?', [user.id]);
      if (docRows.length > 0) {
        userData.doctor_id = docRows[0].id;
      }
    }

    res.json({ token, user: userData });
  } catch (err) {
    console.error('Login error:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

// GET /api/auth/users/:id
router.get('/users/:id', async (req, res) => {
  try {
    const [rows] = await pool.query(
      'SELECT id, full_name, mail, role FROM users WHERE id = ?',
      [req.params.id]
    );
    if (rows.length === 0) {
      return res.status(404).json({ message: 'User not found' });
    }
    res.json(rows[0]);
  } catch (err) {
    console.error('Get user error:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router;
