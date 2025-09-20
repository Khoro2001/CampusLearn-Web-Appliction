-- =============================================
-- CampusLearn Database Initial Schema
-- =============================================
-- File: 01-initial-schema.sql
-- Description: Creates the core tables for Users, Courses, and Topics
-- =============================================

USE [CampusLearnDB]
GO

-- =============================================
-- Users Table
-- Stores user information for all roles (Student, Lecturer, Admin)
-- =============================================
IF OBJECT_ID('[dbo].[Users]', 'U') IS NOT NULL
    DROP TABLE [dbo].[Users]
GO

CREATE TABLE [dbo].[Users] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [Email] NVARCHAR(255) NOT NULL UNIQUE,
    [PasswordHash] NVARCHAR(255) NOT NULL,
    [Role] NVARCHAR(50) NOT NULL CHECK ([Role] IN ('Student', 'Lecturer', 'Admin')),
    [FirstName] NVARCHAR(100) NOT NULL,
    [LastName] NVARCHAR(100) NOT NULL,
    [CreatedAt] DATETIME NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] DATETIME NOT NULL DEFAULT GETDATE(),
    [IsActive] BIT NOT NULL DEFAULT 1
);
GO

-- Create index on Email for faster login queries
CREATE INDEX [IX_Users_Email] ON [dbo].[Users] ([Email]);
GO

-- Create index on Role for filtering by user type
CREATE INDEX [IX_Users_Role] ON [dbo].[Users] ([Role]);
GO

-- =============================================
-- Courses Table
-- Stores course information with reference to the lecturer
-- =============================================
IF OBJECT_ID('[dbo].[Courses]', 'U') IS NOT NULL
    DROP TABLE [dbo].[Courses]
GO

CREATE TABLE [dbo].[Courses] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [Title] NVARCHAR(255) NOT NULL,
    [Description] NVARCHAR(MAX) NULL,
    [LecturerId] INT NOT NULL,
    [CreatedAt] DATETIME NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] DATETIME NOT NULL DEFAULT GETDATE(),
    [IsActive] BIT NOT NULL DEFAULT 1,
    [CourseCode] NVARCHAR(50) NOT NULL UNIQUE,
    [MaxStudents] INT NULL,
    [StartDate] DATETIME NULL,
    [EndDate] DATETIME NULL,
    CONSTRAINT [FK_Courses_Users] FOREIGN KEY ([LecturerId]) REFERENCES [dbo].[Users]([Id])
);
GO

-- Create index on LecturerId for faster queries
CREATE INDEX [IX_Courses_LecturerId] ON [dbo].[Courses] ([LecturerId]);
GO

-- Create index on CourseCode for faster lookups
CREATE INDEX [IX_Courses_CourseCode] ON [dbo].[Courses] ([CourseCode]);
GO

-- =============================================
-- Topics Table
-- Stores course topics/lessons within each course
-- =============================================
IF OBJECT_ID('[dbo].[Topics]', 'U') IS NOT NULL
    DROP TABLE [dbo].[Topics]
GO

CREATE TABLE [dbo].[Topics] (
    [Id] INT IDENTITY(1,1) PRIMARY KEY,
    [CourseId] INT NOT NULL,
    [Title] NVARCHAR(255) NOT NULL,
    [Content] NVARCHAR(MAX) NULL,
    [OrderIndex] INT NOT NULL DEFAULT 0,
    [CreatedAt] DATETIME NOT NULL DEFAULT GETDATE(),
    [UpdatedAt] DATETIME NOT NULL DEFAULT GETDATE(),
    [IsActive] BIT NOT NULL DEFAULT 1,
    [TopicType] NVARCHAR(50) NOT NULL DEFAULT 'Lesson' CHECK ([TopicType] IN ('Lesson', 'Assignment', 'Quiz', 'Resource')),
    CONSTRAINT [FK_Topics_Courses] FOREIGN KEY ([CourseId]) REFERENCES [dbo].[Courses]([Id]) ON DELETE CASCADE
);
GO

-- Create index on CourseId for faster queries
CREATE INDEX [IX_Topics_CourseId] ON [dbo].[Topics] ([CourseId]);
GO

-- Create index on OrderIndex for proper topic ordering
CREATE INDEX [IX_Topics_OrderIndex] ON [dbo].[Topics] ([CourseId], [OrderIndex]);
GO

-- =============================================
-- Insert Sample Data (Optional - for testing)
-- =============================================
-- Insert sample users
IF NOT EXISTS (SELECT 1 FROM [dbo].[Users] WHERE [Email] = 'admin@campuslearn.com')
BEGIN
    INSERT INTO [dbo].[Users] ([Email], [PasswordHash], [Role], [FirstName], [LastName])
    VALUES ('admin@campuslearn.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Admin', 'System', 'Administrator');
END
GO

IF NOT EXISTS (SELECT 1 FROM [dbo].[Users] WHERE [Email] = 'lecturer@campuslearn.com')
BEGIN
    INSERT INTO [dbo].[Users] ([Email], [PasswordHash], [Role], [FirstName], [LastName])
    VALUES ('lecturer@campuslearn.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Lecturer', 'John', 'Smith');
END
GO

IF NOT EXISTS (SELECT 1 FROM [dbo].[Users] WHERE [Email] = 'student@campuslearn.com')
BEGIN
    INSERT INTO [dbo].[Users] ([Email], [PasswordHash], [Role], [FirstName], [LastName])
    VALUES ('student@campuslearn.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Student', 'Jane', 'Doe');
END
GO

-- Insert sample courses
IF NOT EXISTS (SELECT 1 FROM [dbo].[Courses] WHERE [CourseCode] = 'AIN371')
BEGIN
    INSERT INTO [dbo].[Courses] ([Title], [Description], [LecturerId], [CourseCode], [MaxStudents], [StartDate], [EndDate])
    VALUES ('Advanced AI', 'Introduction to advanced artificial intelligence concepts and applications', 2, 'AIN371', 50, '2024-01-15', '2024-05-15');
END
GO

IF NOT EXISTS (SELECT 1 FROM [dbo].[Courses] WHERE [CourseCode] = 'INM371')
BEGIN
    INSERT INTO [dbo].[Courses] ([Title], [Description], [LecturerId], [CourseCode], [MaxStudents], [StartDate], [EndDate])
    VALUES ('Data Management', 'Database design and data management systems', 2, 'INM371', 45, '2024-01-15', '2024-05-15');
END
GO

-- Insert sample topics
IF NOT EXISTS (SELECT 1 FROM [dbo].[Topics] WHERE [CourseId] = 1 AND [Title] = 'Introduction to AI')
BEGIN
    INSERT INTO [dbo].[Topics] ([CourseId], [Title], [Content], [OrderIndex], [TopicType])
    VALUES (1, 'Introduction to AI', 'Overview of artificial intelligence, its history, and applications', 1, 'Lesson');
END
GO

IF NOT EXISTS (SELECT 1 FROM [dbo].[Topics] WHERE [CourseId] = 1 AND [Title] = 'Machine Learning Basics')
BEGIN
    INSERT INTO [dbo].[Topics] ([CourseId], [Title], [Content], [OrderIndex], [TopicType])
    VALUES (1, 'Machine Learning Basics', 'Introduction to machine learning algorithms and concepts', 2, 'Lesson');
END
GO

PRINT 'Database schema created successfully!';
GO