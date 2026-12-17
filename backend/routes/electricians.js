/**
 * routes/electricians.js
 * ───────────────────────
 * Electrician endpoints:
 *   GET  /api/available-electricians  — list all available electricians
 *   POST /api/accept-job              — electrician accepts a job
 *   POST /api/complete-job            — electrician marks job as done
 */

const express = require('express');
const router  = express.Router();
const { getAvailableElectricians, acceptJob, completeJob } = require('../controllers/electricianController');
const { authenticateToken } = require('../middleware/auth');

// Protected: only logged-in users can view electricians
router.get('/available-electricians', authenticateToken, getAvailableElectricians);

// No auth: in a real system, electricians would have their own auth.
// For simplicity, these are open for testing from the electrician panel.
router.post('/accept-job',   acceptJob);
router.post('/complete-job', completeJob);

module.exports = router;
