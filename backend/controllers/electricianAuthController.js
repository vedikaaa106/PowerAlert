/**
 * controllers/electricianAuthController.js
 * ─────────────────────────────────────────
 * Handles electrician login.
 * Electricians don't register themselves — they are added by admin (via DB seed).
 * They log in using their phone number + a password.
 *
 * NOTE: We use the same JWT secret but include role: 'electrician'
 * so the server can distinguish electrician tokens from user tokens.
 */

const bcrypt   = require('bcryptjs');
const jwt      = require('jsonwebtoken');
const db       = require('../db');
const { JWT_SECRET } = require('../middleware/auth');

// ─────────────────────────────────────────────
// POST /api/electrician/login
// Body: { phone, password }
// ─────────────────────────────────────────────
const electricianLogin = async (req, res) => {
  try {
    const { phone, password } = req.body;

    if (!phone || !password) {
      return res.status(400).json({
        success: false,
        message: 'Phone and password are required.'
      });
    }

    // Find electrician by phone
    const [rows] = await db.query(
      'SELECT * FROM electricians WHERE phone = ?',
      [phone]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Invalid phone number or password.'
      });
    }

    const electrician = rows[0];

    // Check password
    // For seeded electricians without a hashed password,
    // we use a default password "electrician123" — change in production!
    let isValid = false;

    if (electrician.password) {
      isValid = await bcrypt.compare(password, electrician.password);
    } else {
      // Default password for seeded accounts
      isValid = (password === 'electrician123');
    }

    if (!isValid) {
      return res.status(401).json({
        success: false,
        message: 'Invalid phone number or password.'
      });
    }

    // Sign JWT with role
    const token = jwt.sign(
      { electricianId: electrician.id, phone: electrician.phone, role: 'electrician' },
      JWT_SECRET,
      { expiresIn: '7d' }
    );

    res.json({
      success: true,
      message: 'Login successful!',
      token,
      electrician: {
        id:           electrician.id,
        name:         electrician.name,
        phone:        electrician.phone,
        availability: electrician.availability
      }
    });

  } catch (error) {
    console.error('[electricianAuthController.login]', error);
    res.status(500).json({ success: false, message: 'Server error.' });
  }
};

// ─────────────────────────────────────────────
// POST /api/electrician/set-password
// Body: { phone, newPassword }
// Called once to set a proper password for seeded electricians
// ─────────────────────────────────────────────
const setPassword = async (req, res) => {
  try {
    const { phone, newPassword } = req.body;

    if (!phone || !newPassword || newPassword.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'Phone and a password of at least 6 characters are required.'
      });
    }

    const [rows] = await db.query(
      'SELECT id FROM electricians WHERE phone = ?', [phone]
    );
    if (rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Electrician not found.' });
    }

    const hashed = await bcrypt.hash(newPassword, 10);
    await db.query(
      'UPDATE electricians SET password = ? WHERE phone = ?',
      [hashed, phone]
    );

    res.json({ success: true, message: 'Password set successfully. You can now log in.' });

  } catch (error) {
    console.error('[electricianAuthController.setPassword]', error);
    res.status(500).json({ success: false, message: 'Server error.' });
  }
};

module.exports = { electricianLogin, setPassword };
