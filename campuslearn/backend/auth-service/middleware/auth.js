const jwt = require('jsonwebtoken');
const { getPool } = require('../config/database');

const authenticateJWT = async (req, res, next) => {
  const authHeader = req.headers.authorization;
  
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Access token required' });
  }

  const token = authHeader.split(' ')[1];

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    
    // Verify user still exists in database
    const pool = getPool();
    const result = await pool
      .request()
      .input('id', decoded.id)
      .query('SELECT Id, Email, Role, FirstName, LastName, IsActive FROM Users WHERE Id = @id AND IsActive = 1');
    
    if (result.recordset.length === 0) {
      return res.status(401).json({ error: 'User not found or inactive' });
    }

    req.user = result.recordset[0];
    next();
  } catch (error) {
    if (error.name === 'JsonWebTokenError') {
      return res.status(401).json({ error: 'Invalid token' });
    }
    if (error.name === 'TokenExpiredError') {
      return res.status(401).json({ error: 'Token expired' });
    }
    return res.status(500).json({ error: 'Internal server error' });
  }
};

const authorizeRole = (roles) => {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ error: 'Authentication required' });
    }

    if (!roles.includes(req.user.Role)) {
      return res.status(403).json({ error: 'Insufficient permissions' });
    }

    next();
  };
};

module.exports = { authenticateJWT, authorizeRole };