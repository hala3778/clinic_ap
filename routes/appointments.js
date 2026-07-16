const express = require('express');
const pool = require('../config/database');

const router = express.Router();

// GET /api/appointments?patient_id=X&doctor_id=Y
router.get('/', async (req, res) => {
  try {
    const { patient_id, doctor_id } = req.query;

    let sql = `
      SELECT a.id, a.patient_id, a.doctor_id, a.appointment_date, a.status, a.doctor_notes
      FROM appointments a
    `;
    const conditions = [];
    const params = [];

    if (patient_id) {
      conditions.push('a.patient_id = ?');
      params.push(patient_id);
    }
    if (doctor_id) {
      conditions.push('a.doctor_id = ?');
      params.push(doctor_id);
    }

    if (conditions.length > 0) {
      sql += ' WHERE ' + conditions.join(' AND ');
    }

    sql += ' ORDER BY a.appointment_date DESC';

    const [rows] = await pool.query(sql, params);
    res.json(rows);
  } catch (err) {
    console.error('Get appointments error:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

// POST /api/appointments
router.post('/', async (req, res) => {
  try {
    const { patient_id, doctor_id, appointment_date } = req.body;

    if (!patient_id || !doctor_id || !appointment_date) {
      return res.status(400).json({ message: 'patient_id, doctor_id, and appointment_date are required' });
    }

    const [doctorRows] = await pool.query('SELECT id FROM doctors WHERE id = ?', [doctor_id]);
    if (doctorRows.length === 0) {
      return res.status(404).json({ message: 'Doctor not found' });
    }

    const [existing] = await pool.query(
      'SELECT id FROM appointments WHERE doctor_id = ? AND appointment_date = ? AND status != ?',
      [doctor_id, appointment_date, 'cancelled']
    );
    if (existing.length > 0) {
      return res.status(409).json({ message: 'This time slot is already booked. Please choose a different time.' });
    }

    const [result] = await pool.query(
      'INSERT INTO appointments (patient_id, doctor_id, appointment_date, status) VALUES (?, ?, ?, ?)',
      [patient_id, doctor_id, appointment_date, 'pending']
    );

    const [newAppointment] = await pool.query('SELECT * FROM appointments WHERE id = ?', [result.insertId]);
    res.status(201).json(newAppointment[0]);
  } catch (err) {
    console.error('Create appointment error:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

// PUT /api/appointments/:id
router.put('/:id', async (req, res) => {
  try {
    const { status, doctor_notes } = req.body;
    const { id } = req.params;

    if (!status) {
      return res.status(400).json({ message: 'Status is required' });
    }

    const validStatuses = ['pending', 'confirmed', 'completed', 'cancelled'];
    if (!validStatuses.includes(status)) {
      return res.status(400).json({ message: 'Invalid status' });
    }

    const [existing] = await pool.query('SELECT id FROM appointments WHERE id = ?', [id]);
    if (existing.length === 0) {
      return res.status(404).json({ message: 'Appointment not found' });
    }

    await pool.query(
      'UPDATE appointments SET status = ?, doctor_notes = ? WHERE id = ?',
      [status, doctor_notes || null, id]
    );

    const [updated] = await pool.query('SELECT * FROM appointments WHERE id = ?', [id]);
    res.json(updated[0]);
  } catch (err) {
    console.error('Update appointment error:', err);
    res.status(500).json({ message: 'Server error' });
  }
});

module.exports = router;
