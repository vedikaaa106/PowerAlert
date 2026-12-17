/**
 * controllers/electricianJobsController.js
 * ──────────────────────────────────────────
 * All job-related actions for the electrician panel.
 *
 * Endpoints:
 *  GET  /api/electrician/jobs/:electricianId  — all jobs for this electrician
 *  POST /api/electrician/accept-job           — accept a pending job
 *  POST /api/electrician/complete-job         — mark job as completed
 *  POST /api/electrician/toggle-availability  — go online / offline
 *  GET  /api/electrician/profile/:id          — get profile + stats
 */

const db = require('../db');

// ─────────────────────────────────────────────
// GET /api/electrician/jobs/:electricianId
// Returns: pending jobs (inbox) + all job history
// ─────────────────────────────────────────────
const getMyJobs = async (req, res) => {
  try {
    const { electricianId } = req.params;

    // Security: electrician can only see their own jobs
    if (parseInt(electricianId) !== req.electrician.electricianId) {
      return res.status(403).json({ success: false, message: 'Access denied.' });
    }

    const [jobs] = await db.query(`
      SELECT
        ja.id           AS assignment_id,
        ja.status       AS assignment_status,
        ja.assigned_at,
        c.id            AS complaint_id,
        c.type,
        c.location,
        c.photo_url,
        c.status        AS complaint_status,
        c.created_at,
        u.name          AS user_name,
        u.phone         AS user_phone
      FROM job_assignments ja
      JOIN complaints c ON ja.complaint_id = c.id
      JOIN users u      ON c.user_id = u.id
      WHERE ja.electrician_id = ?
      ORDER BY ja.assigned_at DESC
    `, [electricianId]);

    // Split into pending (inbox) and history
    const pending   = jobs.filter(j => j.assignment_status === 'PENDING');
    const accepted  = jobs.filter(j => j.assignment_status === 'ACCEPTED');
    const history   = jobs.filter(j => ['COMPLETED', 'REJECTED'].includes(j.assignment_status));

    res.json({
      success: true,
      pending,
      active: accepted,
      history,
      totals: {
        pending:   pending.length,
        active:    accepted.length,
        completed: jobs.filter(j => j.assignment_status === 'COMPLETED').length,
        rejected:  jobs.filter(j => j.assignment_status === 'REJECTED').length
      }
    });

  } catch (error) {
    console.error('[electricianJobsController.getMyJobs]', error);
    res.status(500).json({ success: false, message: 'Server error.' });
  }
};

// ─────────────────────────────────────────────
// POST /api/electrician/accept-job
// Body: { complaintId, electricianId }
// ─────────────────────────────────────────────
const acceptJob = async (req, res) => {
  const connection = await db.getConnection();
  try {
    const { complaintId, electricianId } = req.body;

    if (!complaintId || !electricianId) {
      return res.status(400).json({ success: false, message: 'complaintId and electricianId required.' });
    }

    await connection.beginTransaction();

    // Lock row and check if already accepted by someone else
    const [alreadyAccepted] = await connection.query(
      `SELECT id FROM job_assignments
       WHERE complaint_id = ? AND status = 'ACCEPTED'
       FOR UPDATE`,
      [complaintId]
    );

    if (alreadyAccepted.length > 0) {
      await connection.rollback();
      return res.status(409).json({
        success: false,
        message: '⚡ Too late! Another electrician already accepted this job.'
      });
    }

    // Verify this electrician has a PENDING assignment
    const [myRow] = await connection.query(
      `SELECT id FROM job_assignments
       WHERE complaint_id = ? AND electrician_id = ? AND status = 'PENDING'`,
      [complaintId, electricianId]
    );

    if (myRow.length === 0) {
      await connection.rollback();
      return res.status(404).json({
        success: false,
        message: 'No pending assignment found for this job.'
      });
    }

    // Accept this electrician
    await connection.query(
      `UPDATE job_assignments SET status = 'ACCEPTED'
       WHERE complaint_id = ? AND electrician_id = ?`,
      [complaintId, electricianId]
    );

    // Reject all others
    await connection.query(
      `UPDATE job_assignments SET status = 'REJECTED'
       WHERE complaint_id = ? AND electrician_id != ? AND status = 'PENDING'`,
      [complaintId, electricianId]
    );

    // Update complaint status
    await connection.query(
      `UPDATE complaints SET status = 'ASSIGNED' WHERE id = ?`,
      [complaintId]
    );

    // Mark electrician as busy
    await connection.query(
      `UPDATE electricians SET availability = FALSE WHERE id = ?`,
      [electricianId]
    );

    await connection.commit();

    // Return complaint + user details
    const [details] = await db.query(`
      SELECT c.*, u.name AS user_name, u.phone AS user_phone
      FROM complaints c
      JOIN users u ON c.user_id = u.id
      WHERE c.id = ?
    `, [complaintId]);

    res.json({
      success: true,
      message: '✅ Job accepted! Head to the location.',
      job: details[0]
    });

  } catch (error) {
    await connection.rollback();
    console.error('[electricianJobsController.acceptJob]', error);
    res.status(500).json({ success: false, message: 'Server error.' });
  } finally {
    connection.release();
  }
};

// ─────────────────────────────────────────────
// POST /api/electrician/complete-job
// Body: { complaintId, electricianId }
// ─────────────────────────────────────────────
const completeJob = async (req, res) => {
  try {
    const { complaintId, electricianId } = req.body;

    await db.query(
      `UPDATE job_assignments SET status = 'COMPLETED'
       WHERE complaint_id = ? AND electrician_id = ?`,
      [complaintId, electricianId]
    );

    await db.query(
      `UPDATE complaints SET status = 'RESOLVED' WHERE id = ?`,
      [complaintId]
    );

    // Free up the electrician — they're available again
    await db.query(
      `UPDATE electricians SET availability = TRUE WHERE id = ?`,
      [electricianId]
    );

    res.json({
      success: true,
      message: '🎉 Job marked as completed! You are now available for new jobs.'
    });

  } catch (error) {
    console.error('[electricianJobsController.completeJob]', error);
    res.status(500).json({ success: false, message: 'Server error.' });
  }
};

// ─────────────────────────────────────────────
// POST /api/electrician/toggle-availability
// Body: { electricianId, availability: true/false }
// ─────────────────────────────────────────────
const toggleAvailability = async (req, res) => {
  try {
    const { electricianId, availability } = req.body;

    await db.query(
      'UPDATE electricians SET availability = ? WHERE id = ?',
      [availability, electricianId]
    );

    res.json({
      success: true,
      availability,
      message: availability ? '🟢 You are now Online' : '🔴 You are now Offline'
    });

  } catch (error) {
    console.error('[electricianJobsController.toggleAvailability]', error);
    res.status(500).json({ success: false, message: 'Server error.' });
  }
};

// ─────────────────────────────────────────────
// GET /api/electrician/profile/:id
// ─────────────────────────────────────────────
const getProfile = async (req, res) => {
  try {
    const { id } = req.params;

    const [rows] = await db.query(
      'SELECT id, name, phone, availability FROM electricians WHERE id = ?', [id]
    );
    if (rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Electrician not found.' });
    }

    // Stats
    const [stats] = await db.query(`
      SELECT
        COUNT(*) AS total,
        SUM(status = 'COMPLETED') AS completed,
        SUM(status = 'ACCEPTED')  AS active,
        SUM(status = 'REJECTED')  AS rejected
      FROM job_assignments WHERE electrician_id = ?
    `, [id]);

    res.json({
      success: true,
      profile: rows[0],
      stats: stats[0]
    });

  } catch (error) {
    console.error('[electricianJobsController.getProfile]', error);
    res.status(500).json({ success: false, message: 'Server error.' });
  }
};

module.exports = { getMyJobs, acceptJob, completeJob, toggleAvailability, getProfile };
