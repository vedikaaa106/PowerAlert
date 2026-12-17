/**
 * routes/electricianRoutes.js
 * ────────────────────────────
 * All routes for the Electrician Panel.
 *
 * PUBLIC  (no token needed):
 *   POST /api/electrician/login
 *   POST /api/electrician/set-password
 *
 * PROTECTED (requires electrician JWT):
 *   GET  /api/electrician/jobs/:electricianId
 *   POST /api/electrician/accept-job
 *   POST /api/electrician/complete-job
 *   POST /api/electrician/toggle-availability
 *   GET  /api/electrician/profile/:id
 */

const express = require('express');
const router  = express.Router();
const jwt     = require('jsonwebtoken');
const { JWT_SECRET } = require('../middleware/auth');

const { electricianLogin, setPassword }    = require('../controllers/electricianAuthController');
const { getMyJobs, acceptJob, completeJob,
        toggleAvailability, getProfile }   = require('../controllers/electricianJobsController');

// ── Electrician-specific JWT middleware ──────
const authenticateElectrician = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({ success: false, message: 'Access denied. Please log in.' });
  }

  jwt.verify(token, JWT_SECRET, (err, decoded) => {
    if (err || decoded.role !== 'electrician') {
      return res.status(403).json({ success: false, message: 'Invalid or expired token.' });
    }
    req.electrician = decoded;
    next();
  });
};

// ── Public routes ────────────────────────────
router.post('/login',        electricianLogin);
router.post('/set-password', setPassword);

// ── Protected routes ─────────────────────────
router.get('/jobs/:electricianId',  authenticateElectrician, getMyJobs);
router.post('/accept-job',          authenticateElectrician, acceptJob);
router.post('/complete-job',        authenticateElectrician, completeJob);
router.post('/toggle-availability', authenticateElectrician, toggleAvailability);
router.get('/profile/:id',          authenticateElectrician, getProfile);

module.exports = router;
