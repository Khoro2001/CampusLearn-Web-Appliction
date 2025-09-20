const express = require('express');
const Joi = require('joi');
const { getPool } = require('../config/database');
const { authenticateJWT, authorizeRole } = require('../middleware/auth');

const router = express.Router();

// Validation schemas
const courseSchema = Joi.object({
  title: Joi.string().min(3).required(),
  description: Joi.string().optional(),
  courseCode: Joi.string().min(3).required(),
  department: Joi.string().required(),
  credits: Joi.number().integer().min(1).max(6).default(3),
  level: Joi.string().valid('Undergraduate', 'Graduate', 'PhD').default('Undergraduate'),
  maxStudents: Joi.number().integer().min(1).optional(),
  startDate: Joi.date().required(),
  endDate: Joi.date().required(),
  schedule: Joi.string().optional(),
  location: Joi.string().optional(),
  syllabus: Joi.string().optional()
});

// Get all courses
router.get('/', async (req, res) => {
  try {
    const pool = getPool();
    const result = await pool.request().query(`
      SELECT c.*, u.FirstName + ' ' + u.LastName AS LecturerName, u.Email AS LecturerEmail
      FROM Courses c
      LEFT JOIN Users u ON c.LecturerId = u.Id
      WHERE c.IsActive = 1
      ORDER BY c.StartDate
    `);
    
    res.json(result.recordset);
  } catch (error) {
    console.error('Get courses error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get course by ID
router.get('/:id', async (req, res) => {
  try {
    const { id } = req.params;
    const pool = getPool();
    
    const result = await pool
      .request()
      .input('id', id)
      .query(`
        SELECT c.*, u.FirstName + ' ' + u.LastName AS LecturerName, u.Email AS LecturerEmail
        FROM Courses c
        LEFT JOIN Users u ON c.LecturerId = u.Id
        WHERE c.Id = @id AND c.IsActive = 1
      `);
    
    if (result.recordset.length === 0) {
      return res.status(404).json({ error: 'Course not found' });
    }
    
    res.json(result.recordset[0]);
  } catch (error) {
    console.error('Get course error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Create new course (Lecturer and Admin only)
router.post('/', authenticateJWT, authorizeRole(['Lecturer', 'Admin']), async (req, res) => {
  try {
    const { error } = courseSchema.validate(req.body);
    if (error) {
      return res.status(400).json({ error: error.details[0].message });
    }

    const { title, description, courseCode, department, credits, level, maxStudents, startDate, endDate, schedule, location, syllabus } = req.body;
    const pool = getPool();

    // Check if course code already exists
    const existingCourse = await pool
      .request()
      .input('courseCode', courseCode)
      .query('SELECT Id FROM Courses WHERE CourseCode = @courseCode AND IsActive = 1');

    if (existingCourse.recordset.length > 0) {
      return res.status(409).json({ error: 'Course code already exists' });
    }

    // Create course
    const result = await pool
      .request()
      .input('title', title)
      .input('description', description || null)
      .input('courseCode', courseCode)
      .input('lecturerId', req.user.id)
      .input('department', department)
      .input('credits', credits)
      .input('level', level)
      .input('maxStudents', maxStudents || null)
      .input('startDate', startDate)
      .input('endDate', endDate)
      .input('schedule', schedule || null)
      .input('location', location || null)
      .input('syllabus', syllabus || null)
      .query(`
        INSERT INTO Courses (Title, Description, CourseCode, LecturerId, Department, Credits, Level, MaxStudents, StartDate, EndDate, Schedule, Location, Syllabus)
        VALUES (@title, @description, @courseCode, @lecturerId, @department, @credits, @level, @maxStudents, @startDate, @endDate, @schedule, @location, @syllabus);
        SELECT SCOPE_IDENTITY() AS Id;
      `);

    const courseId = result.recordset[0].Id;

    res.status(201).json({
      message: 'Course created successfully',
      courseId,
      course: {
        id: courseId,
        title,
        courseCode,
        department,
        credits,
        level,
        startDate,
        endDate
      }
    });
  } catch (error) {
    console.error('Create course error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Update course (Lecturer and Admin only)
router.put('/:id', authenticateJWT, authorizeRole(['Lecturer', 'Admin']), async (req, res) => {
  try {
    const { id } = req.params;
    const { error } = courseSchema.validate(req.body);
    if (error) {
      return res.status(400).json({ error: error.details[0].message });
    }

    const { title, description, courseCode, department, credits, level, maxStudents, startDate, endDate, schedule, location, syllabus } = req.body;
    const pool = getPool();

    // Check if course exists and user has permission
    const existingCourse = await pool
      .request()
      .input('id', id)
      .query('SELECT * FROM Courses WHERE Id = @id AND IsActive = 1');

    if (existingCourse.recordset.length === 0) {
      return res.status(404).json({ error: 'Course not found' });
    }

    const course = existingCourse.recordset[0];
    
    // Check if user is the course lecturer or admin
    if (req.user.role !== 'Admin' && course.LecturerId !== req.user.id) {
      return res.status(403).json({ error: 'Insufficient permissions' });
    }

    // Check if course code already exists (excluding current course)
    const duplicateCourse = await pool
      .request()
      .input('courseCode', courseCode)
      .input('id', id)
      .query('SELECT Id FROM Courses WHERE CourseCode = @courseCode AND Id != @id AND IsActive = 1');

    if (duplicateCourse.recordset.length > 0) {
      return res.status(409).json({ error: 'Course code already exists' });
    }

    // Update course
    await pool
      .request()
      .input('id', id)
      .input('title', title)
      .input('description', description || null)
      .input('courseCode', courseCode)
      .input('department', department)
      .input('credits', credits)
      .input('level', level)
      .input('maxStudents', maxStudents || null)
      .input('startDate', startDate)
      .input('endDate', endDate)
      .input('schedule', schedule || null)
      .input('location', location || null)
      .input('syllabus', syllabus || null)
      .query(`
        UPDATE Courses 
        SET Title = @title, Description = @description, CourseCode = @courseCode, Department = @department, 
            Credits = @credits, Level = @level, MaxStudents = @maxStudents, StartDate = @startDate, 
            EndDate = @endDate, Schedule = @schedule, Location = @location, Syllabus = @syllabus, UpdatedAt = GETDATE()
        WHERE Id = @id
      `);

    res.json({ message: 'Course updated successfully' });
  } catch (error) {
    console.error('Update course error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Delete course (Lecturer and Admin only)
router.delete('/:id', authenticateJWT, authorizeRole(['Lecturer', 'Admin']), async (req, res) => {
  try {
    const { id } = req.params;
    const pool = getPool();

    // Check if course exists and user has permission
    const existingCourse = await pool
      .request()
      .input('id', id)
      .query('SELECT * FROM Courses WHERE Id = @id AND IsActive = 1');

    if (existingCourse.recordset.length === 0) {
      return res.status(404).json({ error: 'Course not found' });
    }

    const course = existingCourse.recordset[0];
    
    // Check if user is the course lecturer or admin
    if (req.user.role !== 'Admin' && course.LecturerId !== req.user.id) {
      return res.status(403).json({ error: 'Insufficient permissions' });
    }

    // Soft delete course
    await pool
      .request()
      .input('id', id)
      .query('UPDATE Courses SET IsActive = 0, UpdatedAt = GETDATE() WHERE Id = @id');

    res.json({ message: 'Course deleted successfully' });
  } catch (error) {
    console.error('Delete course error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Get courses by lecturer
router.get('/lecturer/:lecturerId', async (req, res) => {
  try {
    const { lecturerId } = req.params;
    const pool = getPool();
    
    const result = await pool
      .request()
      .input('lecturerId', lecturerId)
      .query(`
        SELECT c.*, u.FirstName + ' ' + u.LastName AS LecturerName, u.Email AS LecturerEmail
        FROM Courses c
        LEFT JOIN Users u ON c.LecturerId = u.Id
        WHERE c.LecturerId = @lecturerId AND c.IsActive = 1
        ORDER BY c.StartDate
      `);
    
    res.json(result.recordset);
  } catch (error) {
    console.error('Get courses by lecturer error:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

module.exports = router;