const express = require('express');
const pool = require('../config/database');

const router = express.Router();

// GET /api/specialties
router.get('/', async (_req, res) => {
  try {
    const [rows] = await pool.query('SELECT id, name, icon_name FROM specialties ORDER BY name');
    res.json(rows);
  } catch (err) {
    console.error('Get specialties error:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router;
