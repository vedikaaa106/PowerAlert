/**
 * middleware/auth.js
 * ──────────────────
 * JWT (JSON Web Token) middleware.
 *
 * How it works:
 *  1. Client logs in → server returns a token
 *  2. Client stores the token and sends it in the "Authorization" header
 *     on every subsequent request:  Authorization: Bearer <token>
 *  3. This middleware checks that token before protected routes run
 *
 * If the token is missing or invalid → 401/403 response
 * If valid → req.user is set with { userId, phone } and next() is called
 */

const jwt = require('jsonwebtoken');

const JWT_SECRET = process.env.JWT_SECRET || 'electricity_super_secret_key_change_in_production_2024';

const authenticateToken = (req, res, next) => {
  // Token arrives as:  "Bearer eyJhbGci..."
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1]; // Extract the part after "Bearer "

  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'Access denied. Please log in first.'
    });
  }

  jwt.verify(token, JWT_SECRET, (err, decoded) => {
    if (err) {
      return res.status(403).json({
        success: false,
        message: 'Token is invalid or expired. Please log in again.'
      });
    }
    req.user = decoded; // { userId, phone, iat, exp }
    next();
  });
};

module.exports = { authenticateToken, JWT_SECRET };
