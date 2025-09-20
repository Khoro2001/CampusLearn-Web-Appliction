const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const Joi = require('joi');
const { getPool } = require('../config/database');

const router = express.Router();

// Validation schemas
const registerSchema = Joi.object({
  email: Joi.string().email().required(),
  password: Joi.string().min(6).required(),
  firstName: Joi.string().min(2).required(),
  lastName: Joi.string().min(2).required(),
  role: Joi.string().valid('Student', 'Lecturer', 'Admin').required(),
  studentId: Joi.string().optional(),
  department: Joi.string().optional()
});

const loginSchema = Joi.object({
  email: Joi.string().email().required(),
  password: Joi.string().required(),
  role: Joi.string().valid('Student', 'Lecturer', 'Admin').required()
});

// Register endpoint
router.post('/register', async (req, res) => {
  try {
    const { error } = registerSchema.validate(req.body);
    if (error) {
      return res.status(400).json({ error: error.details[0].message });
    }

    const { email, password, firstName, lastName, role, studentId, department } = req.body;
    const pool = getPool();

    // Check if user already exists
    const existingUser = await pool
      .request()
      .input('email', email)
      .query('SELECT Id FROM Users WHERE Email = @email');

    if (existingUser.recordset.length > 0) {
      return res.status(409).json({ error: 'User already exists' });
    }

    // Hash password
    const saltRounds = 10;
    const passwordHash = await bcrypt.hash(password, saltRounds);

    // Insert user
    const result = await pool
      .request()
      .input('email', email)
      .input('passwordHash', passwordHash)
      .input('role', role)
      .input('firstName', firstName)
      .input('lastName', lastName)
      .input('studentId', studentId || null)
      .input('department', department || null)
      .query(`
        INSERT INTO Users (Email, PasswordHash, Role, FirstName, LastName, StudentId, Department)
        VALUES (@email, @passwordHash, @role, @firstName, @lastName, @studentId, @department);
        SELECT SCOPE_IDENTITY() AS Id;
      `);

    const userId = result.recordset[0].Id;

    // Generate JWT token
    const token = jwt.sign(
      { id: userId, email, role },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN }
    );

    res.status(201).json({
      message: 'User registered successfully',
      token,
      user: {
        id: userId,
        email,
        role,
        firstName,
        lastName
      }
    });
  } catch (error) {
    console.error('Registration error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Login endpoint
router.post('/login', async (req, res) => {
  try {
    const { error } = loginSchema.validate(req.body);
    if (error) {
      return res.status(400).json({ error: error.details[0].message });
    }

    const { email, password, role } = req.body;
    const pool = getPool();

    // Find user
    const result = await pool
      .request()
      .input('email', email)
      .query('SELECT Id, Email, PasswordHash, Role, FirstName, LastName, StudentId, Department FROM Users WHERE Email = @email AND IsActive = 1');

    if (result.recordset.length === 0) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const user = result.recordset[0];

    // Verify role matches
    if (user.Role !== role) {
      return res.status(401).json({ error: 'Invalid role' });
    }

    // Verify password
    const isPasswordValid = await bcrypt.compare(password, user.PasswordHash);
    if (!isPasswordValid) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    // Generate JWT token
    const token = jwt.sign(
      { id: user.Id, email: user.Email, role: user.Role },
      process.env.JWT_SECRET,
      { expiresIn: process.env.JWT_EXPIRES_IN }
    );

    res.json({
      message: 'Login successful',
      token,
      user: {
        id: user.Id,
        email: user.Email,
        role: user.Role,
        firstName: user.FirstName,
        lastName: user.LastName,
        studentId: user.StudentId,
        department: user.Department
      }
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get user profile (protected)
router.get('/profile', async (req, res) => {
  try {
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return res.status(401).json({ error: 'Access token required' });
    }

    const token = authHeader.split(' ')[1];
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    
    const pool = getPool();
    const result = await pool
      .request()
      .input('id', decoded.id)
      .query('SELECT Id, Email, Role, FirstName, LastName, StudentId, Department, Bio, ProfileImage, CreatedAt FROM Users WHERE Id = @id AND IsActive = 1');

    if (result.recordset.length === 0) {
      return res.status(404).json({ error: 'User not found' });
    }

    res.json(result.recordset[0]);
  } catch (error) {
    console.error('Profile error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;