/**
 * routes/auth.js
 * ───────────────
 * Auth endpoints:
 *   POST /api/auth/register  — create new user account
 *   POST /api/auth/login     — return JWT token
 */

const express    = require('express');
const router     = express.Router();
const { register, login } = require('../controllers/authController');

router.post('/register', register);
router.post('/login',    login);

module.exports = router;
