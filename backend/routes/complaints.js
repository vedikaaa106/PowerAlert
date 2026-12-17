/**
 * routes/complaints.js
 * ─────────────────────
 * Complaint endpoints:
 *   POST /api/report-complaint        — submit a new complaint (with optional photo)
 *   GET  /api/complaints/:userId      — get all complaints for a user
 *
 * Multer handles the photo upload:
 *   - Saves files to the /uploads directory
 *   - Renames to a unique timestamp-based filename
 *   - Only accepts images (jpg, png, etc.)
 *   - Max file size: 5 MB
 */

const express    = require('express');
const router     = express.Router();
const multer     = require('multer');
const path       = require('path');
const { reportComplaint, getUserComplaints } = require('../controllers/complaintController');
const { authenticateToken }                  = require('../middleware/auth');

// ── Multer storage config ────────────────────
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, 'uploads/'); // Save to /uploads folder
  },
  filename: (req, file, cb) => {
    // Generate unique filename: timestamp + random number + original extension
    const uniqueSuffix = `${Date.now()}-${Math.round(Math.random() * 1e9)}`;
    cb(null, `photo_${uniqueSuffix}${path.extname(file.originalname)}`);
  }
});

const fileFilter = (req, file, cb) => {
  if (file.mimetype.startsWith('image/')) {
    cb(null, true);  // Accept image files
  } else {
    cb(new Error('Only image files are allowed.'), false);
  }
};

const upload = multer({
  storage,
  fileFilter,
  limits: { fileSize: 5 * 1024 * 1024 } // 5 MB limit
});

// ── Routes ───────────────────────────────────
router.post('/report-complaint', authenticateToken, upload.single('photo'), reportComplaint);
router.get('/complaints/:userId', authenticateToken, getUserComplaints);

// Handle multer errors gracefully
router.use((err, req, res, next) => {
  if (err instanceof multer.MulterError || err.message === 'Only image files are allowed.') {
    return res.status(400).json({ success: false, message: err.message });
  }
  next(err);
});

module.exports = router;
