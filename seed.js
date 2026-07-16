require('dotenv').config();
const bcrypt = require('bcryptjs');
const pool = require('./config/database');

async function seed() {
  try {
    // Create tables
    const schema = require('fs').readFileSync('./schema.sql', 'utf8');
    const statements = schema.split(';').filter(s => s.trim());
    for (const stmt of statements) {
      if (stmt.trim()) await pool.query(stmt);
    }
    console.log('Tables created');

    // Check if data already exists
    const [existing] = await pool.query('SELECT COUNT(*) AS cnt FROM specialties');
    if (existing[0].cnt > 0) {
      console.log('Data already exists, skipping seed');
      await pool.end();
      return;
    }

    // Specialties
    const specialties = [
      { name: 'Cardiology', icon: 'favorite_rounded' },
      { name: 'Pediatrics', icon: 'child_care_rounded' },
      { name: 'Dentistry', icon: 'medical_services_rounded' },
      { name: 'Dermatology', icon: 'spa_rounded' },
      { name: 'General Practice', icon: 'person_rounded' },
      { name: 'Orthopedics', icon: 'accessibility_new_rounded' },
    ];
    for (const s of specialties) {
      await pool.query('INSERT INTO specialties (name, icon_name) VALUES (?, ?)', [s.name, s.icon]);
    }
    console.log('Specialties inserted');

    // Users (password: "123456" for all)
    const hash = await bcrypt.hash('123456', 10);

    const doctors = [
      { full_name: 'Dr. Ahmed Hassan', mail: 'ahmed@clinic.com', specialty_id: 1, fee: 150 },
      { full_name: 'Dr. Sara Khalid', mail: 'sara@clinic.com', specialty_id: 2, fee: 120 },
      { full_name: 'Dr. Omar Farouk', mail: 'omar@clinic.com', specialty_id: 3, fee: 100 },
      { full_name: 'Dr. Layla Mahmoud', mail: 'layla@clinic.com', specialty_id: 4, fee: 130 },
      { full_name: 'Dr. Youssef Ali', mail: 'youssef@clinic.com', specialty_id: 5, fee: 80 },
      { full_name: 'Dr. Nour Ibrahim', mail: 'nour@clinic.com', specialty_id: 6, fee: 160 },
      { full_name: 'Dr. Hany Mansour', mail: 'hany@clinic.com', specialty_id: 1, fee: 170 },
      { full_name: 'Dr. Mona Saeed', mail: 'mona@clinic.com', specialty_id: 5, fee: 90 },
    ];

    for (const d of doctors) {
      const [r] = await pool.query(
        'INSERT INTO users (full_name, mail, password, role) VALUES (?, ?, ?, ?)',
        [d.full_name, d.mail, hash, 'doctor']
      );
      await pool.query(
        'INSERT INTO doctors (user_id, specialty_id, consultation_fee) VALUES (?, ?, ?)',
        [r.insertId, d.specialty_id, d.fee]
      );
    }
    console.log('Doctor users inserted');

    // Patient users
    const patients = [
      { full_name: 'Ali Hassan', mail: 'patient@clinic.com' },
      { full_name: 'Sara Mohamed', mail: 'sara@mail.com' },
    ];
    const patientIds = [];
    for (const p of patients) {
      const [r] = await pool.query(
        'INSERT INTO users (full_name, mail, password, role) VALUES (?, ?, ?, ?)',
        [p.full_name, p.mail, hash, 'patient']
      );
      patientIds.push(r.insertId);
    }
    console.log('Patient users inserted');

    // Appointments
    const now = new Date();
    const fmt = (d) => d.toISOString().slice(0, 19).replace('T', ' ');

    const appointments = [
      { patient_id: patientIds[0], doctor_id: 1, date: new Date(now), status: 'pending' },
      { patient_id: patientIds[1], doctor_id: 1, date: new Date(now.getTime() + 4 * 3600000), status: 'confirmed' },
      { patient_id: patientIds[0], doctor_id: 1, date: new Date(now.getTime() + 6 * 3600000), status: 'pending' },
      { patient_id: patientIds[0], doctor_id: 3, date: new Date(now.getTime() - 3 * 86400000), status: 'completed', notes: 'Routine dental checkup. No cavities found.' },
      { patient_id: patientIds[0], doctor_id: 2, date: new Date(now.getTime() + 2 * 86400000), status: 'confirmed' },
      { patient_id: patientIds[0], doctor_id: 1, date: new Date(now.getTime() - 30 * 86400000), status: 'completed', notes: 'Blood pressure slightly elevated. Follow up in 2 weeks.' },
      { patient_id: patientIds[0], doctor_id: 5, date: new Date(now.getTime() - 7 * 86400000), status: 'completed', notes: 'Mild cold. Rest and fluids for 5 days.' },
      { patient_id: patientIds[0], doctor_id: 4, date: new Date(now.getTime() - 10 * 86400000), status: 'cancelled' },
      { patient_id: patientIds[0], doctor_id: 6, date: new Date(now.getTime() + 5 * 86400000), status: 'pending' },
      { patient_id: patientIds[1], doctor_id: 1, date: new Date(now.getTime() + 2 * 86400000), status: 'confirmed' },
    ];

    for (const a of appointments) {
      await pool.query(
        'INSERT INTO appointments (patient_id, doctor_id, appointment_date, status, doctor_notes) VALUES (?, ?, ?, ?, ?)',
        [a.patient_id, a.doctor_id, fmt(a.date), a.status, a.notes || null]
      );
    }
    console.log('Appointments inserted');

    console.log('\nSeed complete!');
    console.log('Test accounts (password: 123456):');
    console.log('  Doctor: ahmed@clinic.com');
    console.log('  Patient: patient@clinic.com');

    await pool.end();
  } catch (err) {
    console.error('Seed error:', err);
    await pool.end();
    process.exit(1);
  }
}

seed();
