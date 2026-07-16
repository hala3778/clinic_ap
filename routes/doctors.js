const express = require('express');
const pool = require('../config/database');

const router = express.Router();

// GET /api/doctors?specialty_id=X
router.get('/', async (req, res) => {
  try {
    const { specialty_id } = req.query;

    let sql = `
      SELECT d.id, d.specialty_id, d.consultation_fee,
             u.full_name, u.mail,
             s.name AS specialty_name, s.icon_name AS specialty_icon
      FROM doctors d
      JOIN users u ON d.user_id = u.id
      JOIN specialties s ON d.specialty_id = s.id
    `;
    const params = [];

    if (specialty_id) {
      sql += ' WHERE d.specialty_id = ?';
      params.push(specialty_id);
    }

    sql += ' ORDER BY u.full_name';

    const [rows] = await pool.query(sql, params);
    res.json(rows);
  } catch (err) {
    console.error('Get doctors error:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

// GET /api/doctors/:id
router.get('/:id', async (req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT d.id, d.specialty_id, d.consultation_fee,
              u.full_name, u.mail,
              s.name AS specialty_name, s.icon_name AS specialty_icon
       FROM doctors d
       JOIN users u ON d.user_id = u.id
       JOIN specialties s ON d.specialty_id = s.id
       WHERE d.id = ?`,
      [req.params.id]
    );

    if (rows.length === 0) {
      return res.status(404).json({ message: 'Doctor not found' });
    }

    res.json(rows[0]);
  } catch (err) {
    console.error('Get doctor error:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router;
