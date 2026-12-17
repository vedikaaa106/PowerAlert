/**
 * server.js
 * ──────────
 * Entry point for the Electricity Failure Reporting API.
 *
 * What this file does:
 *  1. Loads environment variables from .env
 *  2. Sets up Express with middleware (CORS, JSON parser)
 *  3. Mounts all route groups
 *  4. Serves uploaded images as static files
 *  5. Starts the HTTP server
 */

require('dotenv').config();
const express = require('express');
const cors    = require('cors');
const path    = require('path');
const fs      = require('fs');

// Import all route groups
const authRoutes        = require('./routes/auth');
const complaintRoutes   = require('./routes/complaints');
const electricianRoutes = require('./routes/electricians');
const electricianAuthRoutes = require('./routes/electricianRoutes');

const app  = express();
const PORT = process.env.PORT || 3000;

// ── Ensure uploads folder exists ─────────────
const uploadsDir = path.join(__dirname, 'uploads');
if (!fs.existsSync(uploadsDir)) {
  fs.mkdirSync(uploadsDir, { recursive: true });
}

// ── Global Middleware ─────────────────────────
app.use(cors());                         // Allow cross-origin requests (Flutter app)
app.use(express.json());                 // Parse JSON request bodies
app.use(express.urlencoded({ extended: true })); // Parse form data

// Serve uploaded photos as static files
// e.g., GET http://localhost:3000/uploads/photo_123.jpg
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// ── Routes ────────────────────────────────────
app.use('/api/auth', authRoutes);
app.use('/api',      complaintRoutes);
app.use('/api',      electricianRoutes);
app.use('/api/electrician', electricianAuthRoutes);

// ── Health check endpoint ─────────────────────
app.get('/', (req, res) => {
  res.json({
    status:  'ok',
    message: '⚡ Electricity Failure Reporting API is running!',
    version: '1.0.0',
    endpoints: {
      auth:        ['POST /api/auth/register', 'POST /api/auth/login'],
      complaints:  ['POST /api/report-complaint', 'GET /api/complaints/:userId'],
      electricians:['GET /api/available-electricians', 'POST /api/accept-job', 'POST /api/complete-job']
    }
  });
});

// ── Global error handler ──────────────────────
app.use((err, req, res, next) => {
  console.error('[Unhandled Error]', err);
  res.status(500).json({ success: false, message: 'An unexpected error occurred.' });
});

// ── 404 handler ───────────────────────────────
app.use((req, res) => {
  res.status(404).json({ success: false, message: `Route ${req.method} ${req.path} not found.` });
});

// ── Start server ──────────────────────────────
app.listen(PORT, () => {
  console.log('');
  console.log('⚡  Electricity Failure Reporting API');
  console.log(`🚀  Server running at http://localhost:${PORT}`);
  console.log(`📁  Uploads at    http://localhost:${PORT}/uploads`);
  console.log('');
});


