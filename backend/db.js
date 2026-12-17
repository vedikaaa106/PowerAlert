/**
 * db.js
 * ─────
 * Creates a MySQL connection pool using mysql2/promise.
 * A connection pool is better than a single connection because:
 *  - It reuses existing connections (faster)
 *  - Handles multiple concurrent requests
 *  - Automatically reconnects if a connection drops
 */

require('dotenv').config();
const mysql = require('mysql2/promise');

const pool = mysql.createPool({
  host:             process.env.DB_HOST     || 'localhost',
  user:             process.env.DB_USER     || 'root',
  password:         process.env.DB_PASSWORD || '',
  database:         process.env.DB_NAME     || 'electricity_db',
  waitForConnections: true,
  connectionLimit:    10,   // max 10 simultaneous connections
  queueLimit:         0     // unlimited queue
});

// Test the connection when the app starts
pool.getConnection()
  .then(conn => {
    console.log('✅  MySQL connected successfully');
    conn.release();
  })
  .catch(err => {
    console.error('❌  MySQL connection failed:', err.message);
    process.exit(1); // Stop the server if DB is unreachable
  });

module.exports = pool;
