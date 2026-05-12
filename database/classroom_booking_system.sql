-- ================================================
-- Classroom Resource Booking System Database
-- Course: Web Engineering Lab - CSC-314(L)
-- Session: Fall 2025
-- ================================================

-- Create Database
CREATE DATABASE IF NOT EXISTS classroom_booking_system;
USE classroom_booking_system;

-- ================================================
-- Drop Existing Objects for a Clean Slate
-- This ensures the script can be re-run to reset the database.
-- Temporarily disabling foreign key checks to avoid order issues.
-- ================================================

SET FOREIGN_KEY_CHECKS=0;

-- Drop views first
DROP VIEW IF EXISTS user_booking_summary;
DROP VIEW IF EXISTS resource_utilization;
DROP VIEW IF EXISTS booking_statistics;

-- Drop tables
DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS resources;
DROP TABLE IF EXISTS system_settings;
DROP TABLE IF EXISTS resource_categories;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS=1;

-- ================================================
-- Table: users
-- Purpose: Store user accounts (Admin & Regular Users)
-- ================================================
CREATE TABLE IF NOT EXISTS users (
    user_id INT(11) PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    department VARCHAR(100),
    role ENUM('admin', 'user') DEFAULT 'user',
    status ENUM('active', 'inactive') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_role (role),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ================================================
-- Table: resource_categories
-- Purpose: Categorize resources (Classroom, Lab, Equipment)
-- ================================================
CREATE TABLE IF NOT EXISTS resource_categories (
    category_id INT(11) PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_category_name (category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ================================================
-- Table: resources
-- Purpose: Store all bookable resources
-- ================================================
CREATE TABLE IF NOT EXISTS resources (
    resource_id INT(11) PRIMARY KEY AUTO_INCREMENT,
    resource_name VARCHAR(150) NOT NULL,
    resource_code VARCHAR(50) UNIQUE NOT NULL,
    category_id INT(11) NOT NULL,
    capacity INT(11) DEFAULT 0,
    location VARCHAR(200),
    description TEXT,
    amenities TEXT,
    image_url VARCHAR(255),
    status ENUM('available', 'maintenance', 'unavailable') DEFAULT 'available',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES resource_categories(category_id) ON DELETE CASCADE,
    INDEX idx_resource_code (resource_code),
    INDEX idx_category (category_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ================================================
-- Table: bookings
-- Purpose: Store booking requests and their status
-- ================================================
CREATE TABLE IF NOT EXISTS bookings (
    booking_id INT(11) PRIMARY KEY AUTO_INCREMENT,
    user_id INT(11) NOT NULL,
    resource_id INT(11) NOT NULL,
    booking_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    purpose TEXT NOT NULL,
    attendees INT(11) DEFAULT 1,
    status ENUM('pending', 'approved', 'rejected', 'cancelled') DEFAULT 'pending',
    admin_notes TEXT,
    approved_by INT(11),
    approved_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (resource_id) REFERENCES resources(resource_id) ON DELETE CASCADE,
    FOREIGN KEY (approved_by) REFERENCES users(user_id) ON DELETE SET NULL,
    INDEX idx_user (user_id),
    INDEX idx_resource (resource_id),
    INDEX idx_booking_date (booking_date),
    INDEX idx_status (status),
    INDEX idx_date_time (booking_date, start_time, end_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ================================================
-- Table: notifications
-- Purpose: Store system notifications for users
-- ================================================
CREATE TABLE IF NOT EXISTS notifications (
    notification_id INT(11) PRIMARY KEY AUTO_INCREMENT,
    user_id INT(11) NOT NULL,
    booking_id INT(11),
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    is_read TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id) ON DELETE CASCADE,
    INDEX idx_user (user_id),
    INDEX idx_is_read (is_read)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ================================================
-- Table: system_settings
-- Purpose: Store system configuration
-- ================================================
CREATE TABLE IF NOT EXISTS system_settings (
    setting_id INT(11) PRIMARY KEY AUTO_INCREMENT,
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT,
    description VARCHAR(255),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ================================================
-- Insert Default Data
-- ================================================

-- Insert Admin User (password: admin123)
INSERT INTO users (full_name, email, password, phone, department, role, status) VALUES
('System Administrator', 'admin@classroom.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '+92-300-1234567', 'IT Department', 'admin', 'active'),
('John Doe', 'john.doe@classroom.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '+92-301-7654321', 'Computer Science', 'user', 'active'),
('Jane Smith', 'jane.smith@classroom.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '+92-302-9876543', 'Engineering', 'user', 'active');

-- Insert Resource Categories
INSERT INTO resource_categories (category_name, description) VALUES
('Classroom', 'Standard classrooms for lectures and tutorials'),
('Computer Lab', 'Computer laboratories with workstations'),
('Conference Room', 'Meeting and conference rooms'),
('Laboratory', 'Science and engineering laboratories'),
('Equipment', 'Portable equipment and devices'),
('Auditorium', 'Large halls for events and seminars');

-- Insert Sample Resources
INSERT INTO resources (resource_name, resource_code, category_id, capacity, location, description, amenities, status) VALUES
('Classroom 101', 'CR-101', 1, 50, 'Ground Floor, Block A', 'Large classroom with multimedia facilities', 'Projector, Whiteboard, AC, Sound System', 'available'),
('Classroom 102', 'CR-102', 1, 40, 'Ground Floor, Block A', 'Medium-sized classroom', 'Projector, Whiteboard, AC', 'available'),
('Computer Lab 1', 'CL-201', 2, 30, 'Second Floor, Block B', 'Computer lab with 30 workstations', '30 Computers, Projector, AC, Internet', 'available'),
('Computer Lab 2', 'CL-202', 2, 25, 'Second Floor, Block B', 'Computer lab with 25 workstations', '25 Computers, Projector, AC, Internet', 'available'),
('Conference Room A', 'CF-301', 3, 20, 'Third Floor, Block C', 'Executive conference room', 'LED TV, Video Conferencing, AC, Coffee Machine', 'available'),
('Physics Lab', 'PL-401', 4, 35, 'Fourth Floor, Block D', 'Physics laboratory with equipment', 'Lab Equipment, Safety Gear, AC', 'available'),
('Chemistry Lab', 'CH-402', 4, 30, 'Fourth Floor, Block D', 'Chemistry laboratory', 'Lab Equipment, Fume Hood, Safety Gear', 'available'),
('Main Auditorium', 'AD-501', 6, 300, 'Ground Floor, Main Building', 'Large auditorium for events', 'Stage, Sound System, Projector, AC, Lighting', 'available'),
('Projector Set', 'EQ-001', 5, 1, 'Equipment Room', 'Portable projector with screen', 'Remote Control, HDMI Cable', 'available'),
('Laptop Cart (10 units)', 'EQ-002', 5, 10, 'Equipment Room', 'Mobile cart with 10 laptops', '10 Laptops, Charging Cables', 'available');

-- Insert Sample Bookings
INSERT INTO bookings (user_id, resource_id, booking_date, start_time, end_time, purpose, attendees, status) VALUES
(2, 1, DATE_ADD(CURDATE(), INTERVAL 1 DAY), '09:00:00', '11:00:00', 'Web Engineering Lecture', 45, 'approved'),
(2, 3, DATE_ADD(CURDATE(), INTERVAL 2 DAY), '14:00:00', '16:00:00', 'Programming Lab Session', 28, 'pending'),
(3, 5, DATE_ADD(CURDATE(), INTERVAL 3 DAY), '10:00:00', '12:00:00', 'Project Discussion Meeting', 15, 'approved');

-- Insert System Settings
INSERT INTO system_settings (setting_key, setting_value, description) VALUES
('system_name', 'Classroom Resource Booking System', 'System name displayed on pages'),
('booking_advance_days', '30', 'Maximum days in advance for booking'),
('booking_min_duration', '30', 'Minimum booking duration in minutes'),
('booking_max_duration', '240', 'Maximum booking duration in minutes'),
('auto_approve', '0', 'Auto-approve bookings (0=No, 1=Yes)'),
('admin_email', 'admin@classroom.com', 'Admin email for notifications');

-- ================================================
-- Create Views for Reports
-- ================================================

-- View: Booking Statistics
CREATE OR REPLACE VIEW booking_statistics AS
SELECT 
    DATE_FORMAT(booking_date, '%Y-%m') as month,
    COUNT(*) as total_bookings,
    SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END) as approved_bookings,
    SUM(CASE WHEN status = 'pending' THEN 1 ELSE 0 END) as pending_bookings,
    SUM(CASE WHEN status = 'rejected' THEN 1 ELSE 0 END) as rejected_bookings
FROM bookings
GROUP BY DATE_FORMAT(booking_date, '%Y-%m')
ORDER BY month DESC;

-- View: Resource Utilization
CREATE OR REPLACE VIEW resource_utilization AS
SELECT 
    r.resource_id,
    r.resource_name,
    r.resource_code,
    rc.category_name,
    COUNT(b.booking_id) as total_bookings,
    SUM(CASE WHEN b.status = 'approved' THEN 1 ELSE 0 END) as approved_bookings
FROM resources r
LEFT JOIN resource_categories rc ON r.category_id = rc.category_id
LEFT JOIN bookings b ON r.resource_id = b.resource_id
GROUP BY r.resource_id, r.resource_name, r.resource_code, rc.category_name
ORDER BY total_bookings DESC;

-- View: User Booking History
CREATE OR REPLACE VIEW user_booking_summary AS
SELECT 
    u.user_id,
    u.full_name,
    u.email,
    u.department,
    COUNT(b.booking_id) as total_bookings,
    SUM(CASE WHEN b.status = 'approved' THEN 1 ELSE 0 END) as approved_bookings,
    SUM(CASE WHEN b.status = 'pending' THEN 1 ELSE 0 END) as pending_bookings
FROM users u
LEFT JOIN bookings b ON u.user_id = b.user_id
WHERE u.role = 'user'
GROUP BY u.user_id, u.full_name, u.email, u.department
ORDER BY total_bookings DESC;

-- ================================================
-- End of Database Schema
-- ================================================

-- Display success message
SELECT 'Database created successfully!' as Message;
SELECT 'Default admin credentials: admin@classroom.com / admin123' as Credentials;
