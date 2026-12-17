/**
 * controllers/complaintController.js
 * ────────────────────────────────────
 * Handles complaint submission and retrieval.
 *
 * Two flows:
 *
 *  PERSONAL → Insert complaint → Find all available electricians
 *             → Create a job_assignment (status=PENDING) for each electrician
 *             → First electrician to call /accept-job wins
 *
 *  STREET   → Insert complaint → Mark as SENT_TO_OFFICE
 *             → Return nearest government office details
 *
 * Database transactions are used so that if any step fails,
 * the whole operation is rolled back (no partial data).
 */

const db = require('../db');

// ─────────────────────────────────────────────
// POST /api/report-complaint
// Headers: Authorization: Bearer <token>
// Body (multipart/form-data): { type, location, photo? }
// ─────────────────────────────────────────────
const reportComplaint = async (req, res) => {
  const connection = await db.getConnection();
  try {
    const { type, location } = req.body;
    const userId   = req.user.userId;
    const photoUrl = req.file ? `/uploads/${req.file.filename}` : null;

    // ── Validation ──────────────────────────────
    if (!type || !location) {
      return res.status(400).json({ success: false, message: 'Type and location are required.' });
    }
    if (!['PERSONAL', 'STREET'].includes(type)) {
      return res.status(400).json({ success: false, message: 'Type must be PERSONAL or STREET.' });
    }
    if (location.trim().length < 5) {
      return res.status(400).json({ success: false, message: 'Please provide a more specific location.' });
    }

    await connection.beginTransaction(); // Start transaction

    // ── Step 1: Insert the complaint ────────────
    const [complaintResult] = await connection.query(
      'INSERT INTO complaints (user_id, type, location, photo_url, status) VALUES (?, ?, ?, ?, ?)',
      [userId, type, location.trim(), photoUrl, 'PENDING']
    );
    const complaintId = complaintResult.insertId;

    // ── PERSONAL FLOW ────────────────────────────
    if (type === 'PERSONAL') {

      // Get all electricians who are available right now
      const [electricians] = await connection.query(
        'SELECT id, name, phone FROM electricians WHERE availability = TRUE'
      );

      if (electricians.length === 0) {
        await connection.rollback();
        return res.status(503).json({
          success: false,
          message: 'No electricians are available at the moment. Please try again in a few minutes.'
        });
      }

      // Create a PENDING job assignment for every available electrician.
      // Think of this as "broadcasting" the job — the first to accept wins.
      for (const electrician of electricians) {
        await connection.query(
          'INSERT INTO job_assignments (complaint_id, electrician_id, status) VALUES (?, ?, ?)',
          [complaintId, electrician.id, 'PENDING']
        );
      }

      await connection.commit();

      return res.status(201).json({
        success: true,
        message: `Complaint submitted! Notifying ${electricians.length} electrician(s) in your area...`,
        complaintId,
        type: 'PERSONAL',
        notifiedElectricians: electricians.length
      });
    }

    // ── STREET FLOW ──────────────────────────────
    if (type === 'STREET') {

      // In a real system you'd use geolocation to find the nearest office.
      // For now, we return the first one.
      const [offices] = await connection.query(
        'SELECT * FROM government_offices LIMIT 1'
      );
      const office = offices[0] || null;

      // Mark complaint as forwarded
      await connection.query(
        'UPDATE complaints SET status = ? WHERE id = ?',
        ['SENT_TO_OFFICE', complaintId]
      );

      await connection.commit();

      return res.status(201).json({
        success: true,
        message: 'Street complaint submitted and forwarded to the nearest government electricity office.',
        complaintId,
        type: 'STREET',
        forwardedTo: office
          ? { name: office.name, location: office.location, contact: office.contact_number }
          : null
      });
    }

  } catch (error) {
    await connection.rollback();
    console.error('[complaintController.reportComplaint]', error);
    res.status(500).json({ success: false, message: 'Server error. Please try again.' });
  } finally {
    connection.release(); // Always return connection to pool
  }
};

// ─────────────────────────────────────────────
// GET /api/complaints/:userId
// Headers: Authorization: Bearer <token>
// ─────────────────────────────────────────────
const getUserComplaints = async (req, res) => {
  try {
    const { userId } = req.params;

    // Security: users can only see their own complaints
    if (parseInt(userId) !== req.user.userId) {
      return res.status(403).json({ success: false, message: 'You can only view your own complaints.' });
    }

    // Join with job_assignments + electricians to get assignment info
    const [complaints] = await db.query(`
      SELECT
        c.id,
        c.user_id,
        c.type,
        c.location,
        c.photo_url,
        c.status,
        c.created_at,
        e.name  AS electrician_name,
        e.phone AS electrician_phone
      FROM complaints c
      LEFT JOIN job_assignments ja ON c.id = ja.complaint_id AND ja.status = 'ACCEPTED'
      LEFT JOIN electricians e     ON ja.electrician_id = e.id
      WHERE c.user_id = ?
      ORDER BY c.created_at DESC
    `, [userId]);

    res.json({
      success: true,
      complaints,
      total: complaints.length
    });

  } catch (error) {
    console.error('[complaintController.getUserComplaints]', error);
    res.status(500).json({ success: false, message: 'Server error. Please try again.' });
  }
};

module.exports = { reportComplaint, getUserComplaints };
