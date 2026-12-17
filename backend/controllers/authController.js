/**
 * controllers/authController.js
 * ──────────────────────────────
 * Handles user registration and login.
 *
 * Security practices used:
 *  - Passwords are NEVER stored as plain text
 *  - bcrypt hashes the password with a salt (rounds=10)
 *  - JWT token expires in 7 days
 */

const bcrypt   = require('bcryptjs');
const jwt      = require('jsonwebtoken');
const db       = require('../db');
const { JWT_SECRET } = require('../middleware/auth');

// ─────────────────────────────────────────────
// POST /api/auth/register
// Body: { name, phone, password }
// ─────────────────────────────────────────────
const register = async (req, res) => {
  try {
    const { name, phone, password } = req.body;

    // ── Validation ──────────────────────────
    if (!name || !phone || !password) {
      return res.status(400).json({
        success: false,
        message: 'Name, phone, and password are all required.'
      });
    }
    if (name.trim().length < 2) {
      return res.status(400).json({ success: false, message: 'Name is too short.' });
    }
    if (!/^\d{10,15}$/.test(phone)) {
      return res.status(400).json({ success: false, message: 'Phone must be 10-15 digits.' });
    }
    if (password.length < 6) {
      return res.status(400).json({ success: false, message: 'Password must be at least 6 characters.' });
    }

    // ── Check for duplicate phone ────────────
    const [existing] = await db.query(
      'SELECT id FROM users WHERE phone = ?',
      [phone]
    );
    if (existing.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'This phone number is already registered. Please log in.'
      });
    }

    // ── Hash password & save ─────────────────
    const hashedPassword = await bcrypt.hash(password, 10);

    const [result] = await db.query(
      'INSERT INTO users (name, phone, password) VALUES (?, ?, ?)',
      [name.trim(), phone, hashedPassword]
    );

    res.status(201).json({
      success: true,
      message: 'Registration successful! You can now log in.',
      userId: result.insertId
    });

  } catch (error) {
    console.error('[authController.register]', error);
    res.status(500).json({ success: false, message: 'Server error. Please try again.' });
  }
};

// ─────────────────────────────────────────────
// POST /api/auth/login
// Body: { phone, password }
// ─────────────────────────────────────────────
const login = async (req, res) => {
  try {
    const { phone, password } = req.body;

    if (!phone || !password) {
      return res.status(400).json({ success: false, message: 'Phone and password are required.' });
    }

    // ── Find user by phone ────────────────────
    const [users] = await db.query('SELECT * FROM users WHERE phone = ?', [phone]);
    if (users.length === 0) {
      // Don't reveal which field is wrong (security best practice)
      return res.status(401).json({ success: false, message: 'Invalid phone number or password.' });
    }

    const user = users[0];

    // ── Compare password with stored hash ─────
    const isPasswordValid = await bcrypt.compare(password, user.password);
    if (!isPasswordValid) {
      return res.status(401).json({ success: false, message: 'Invalid phone number or password.' });
    }

    // ── Sign JWT token ────────────────────────
    const token = jwt.sign(
      { userId: user.id, phone: user.phone },
      JWT_SECRET,
      { expiresIn: '7d' }
    );

    res.json({
      success: true,
      message: 'Login successful!',
      token,
      user: {
        id:    user.id,
        name:  user.name,
        phone: user.phone
      }
    });

  } catch (error) {
    console.error('[authController.login]', error);
    res.status(500).json({ success: false, message: 'Server error. Please try again.' });
  }
};

module.exports = { register, login };
