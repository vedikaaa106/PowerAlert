/**
 * controllers/electricianController.js
 * ──────────────────────────────────────
 * Handles electrician listing and job acceptance.
 *
 * KEY FEATURE: First-Accept Logic
 * ───────────────────────────────
 * Multiple electricians get notified for the same complaint.
 * Only the FIRST one to call /accept-job gets the job.
 *
 * We prevent race conditions (two electricians accepting at the same time)
 * using:
 *  1. A database TRANSACTION to make operations atomic
 *  2. SELECT ... FOR UPDATE to lock the row during the check
 *
 * This guarantees exactly ONE electrician is assigned.
 */

const db = require('../db');

// ─────────────────────────────────────────────
// GET /api/available-electricians
// Headers: Authorization: Bearer <token>
// ─────────────────────────────────────────────
const getAvailableElectricians = async (req, res) => {
  try {
    const [electricians] = await db.query(
      'SELECT id, name, phone, availability FROM electricians WHERE availability = TRUE ORDER BY name'
    );

    res.json({
      success: true,
      electricians,
      total: electricians.length
    });
  } catch (error) {
    console.error('[electricianController.getAvailableElectricians]', error);
    res.status(500).json({ success: false, message: 'Server error.' });
  }
};

// ─────────────────────────────────────────────
// POST /api/accept-job
// Body: { complaintId, electricianId }
// (Called by the Electrician Panel — no user auth needed here)
// ─────────────────────────────────────────────
const acceptJob = async (req, res) => {
  const connection = await db.getConnection();
  try {
    const { complaintId, electricianId } = req.body;

    if (!complaintId || !electricianId) {
      return res.status(400).json({
        success: false,
        message: 'Both complaintId and electricianId are required.'
      });
    }

    await connection.beginTransaction();

    // ── Step 1: Check if complaint is already taken ──
    // "FOR UPDATE" locks this row so no other transaction can read
    // it simultaneously — this prevents the race condition.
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
        message: 'Sorry! This complaint was already accepted by another electrician.'
      });
    }

    // ── Step 2: Verify this electrician has a PENDING assignment ─
    const [myAssignment] = await connection.query(
      `SELECT id FROM job_assignments
       WHERE complaint_id = ? AND electrician_id = ? AND status = 'PENDING'`,
      [complaintId, electricianId]
    );

    if (myAssignment.length === 0) {
      await connection.rollback();
      return res.status(404).json({
        success: false,
        message: 'No pending assignment found for this electrician and complaint.'
      });
    }

    // ── Step 3: Accept this electrician's assignment ─────────────
    await connection.query(
      `UPDATE job_assignments
       SET status = 'ACCEPTED'
       WHERE complaint_id = ? AND electrician_id = ?`,
      [complaintId, electricianId]
    );

    // ── Step 4: Reject all other electricians for this complaint ──
    await connection.query(
      `UPDATE job_assignments
       SET status = 'REJECTED'
       WHERE complaint_id = ? AND electrician_id != ? AND status = 'PENDING'`,
      [complaintId, electricianId]
    );

    // ── Step 5: Update complaint status → ASSIGNED ───────────────
    await connection.query(
      `UPDATE complaints SET status = 'ASSIGNED' WHERE id = ?`,
      [complaintId]
    );

    // ── Step 6: Mark electrician as busy ─────────────────────────
    await connection.query(
      `UPDATE electricians SET availability = FALSE WHERE id = ?`,
      [electricianId]
    );

    await connection.commit();

    // Fetch electrician name for response
    const [electricianRows] = await db.query(
      'SELECT name, phone FROM electricians WHERE id = ?',
      [electricianId]
    );

    res.json({
      success: true,
      message: 'Job accepted! You have been assigned to this complaint.',
      complaintId,
      electrician: electricianRows[0]
    });

  } catch (error) {
    await connection.rollback();
    console.error('[electricianController.acceptJob]', error);
    res.status(500).json({ success: false, message: 'Server error. Please try again.' });
  } finally {
    connection.release();
  }
};

// ─────────────────────────────────────────────
// POST /api/complete-job  (bonus endpoint)
// Marks a job as done and frees the electrician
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

    // Free up the electrician
    await db.query(
      `UPDATE electricians SET availability = TRUE WHERE id = ?`,
      [electricianId]
    );

    res.json({ success: true, message: 'Job marked as completed. Electrician is now available.' });

  } catch (error) {
    console.error('[electricianController.completeJob]', error);
    res.status(500).json({ success: false, message: 'Server error.' });
  }
};

module.exports = { getAvailableElectricians, acceptJob, completeJob };
