-- =============================================================================
-- Database Initialization Script with Least Privilege Security
-- =============================================================================
-- This script:
-- 1. Creates the application database
-- 2. Creates application user with minimal required privileges
-- 3. Sets up schema with proper indexes
-- 4. Inserts sample seed data
-- 5. Applies security best practices
-- =============================================================================

-- Create database if it doesn't exist
CREATE DATABASE IF NOT EXISTS appdb
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

-- Use the database
USE appdb;

-- =============================================================================
-- Schema Creation
-- =============================================================================

-- Create users table with proper constraints
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Indexes for performance
    INDEX idx_email (email),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =============================================================================
-- Least Privilege User Configuration
-- =============================================================================

-- Note: The appuser is created by Docker environment variables
-- Here we revoke all privileges and grant only what's needed

-- Revoke all privileges first (if user exists from ENV)
REVOKE ALL PRIVILEGES ON *.* FROM 'appuser'@'%';

-- Grant only necessary privileges for the application database
-- SELECT: Read data
-- INSERT: Create new records
-- UPDATE: Modify existing records
-- DELETE: Remove records (optional, remove if not needed)
GRANT SELECT, INSERT, UPDATE, DELETE ON appdb.* TO 'appuser'@'%';

-- Apply the privilege changes
FLUSH PRIVILEGES;

-- =============================================================================
-- Sample Data Insertion
-- =============================================================================

-- Insert sample seed data for testing
INSERT INTO users (name, email) VALUES
    ('John Doe', 'john.doe@example.com'),
    ('Jane Smith', 'jane.smith@example.com'),
    ('Bob Johnson', 'bob.johnson@example.com'),
    ('Alice Williams', 'alice.williams@example.com'),
    ('Charlie Brown', 'charlie.brown@example.com'),
    ('Diana Prince', 'diana.prince@example.com'),
    ('Eve Martinez', 'eve.martinez@example.com'),
    ('Frank Castle', 'frank.castle@example.com')
ON DUPLICATE KEY UPDATE name=name;

-- =============================================================================
-- Verification
-- =============================================================================

-- Display initialization status
SELECT 'Database initialized successfully!' AS Status;
SELECT 'User privileges configured with least privilege' AS Security;
SELECT COUNT(*) AS TotalUsers FROM users;

-- Display sample data
SELECT 
    id, 
    name, 
    email, 
    created_at 
FROM users 
ORDER BY id 
LIMIT 5;
