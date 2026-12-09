-- ==========================================
-- پروژه هم‌مسیر (UniRide) - اسکریپت کامل دیتابیس
-- ==========================================

-- ۱. جدول کاربران (مسافر، راننده، ادمین)
CREATE TABLE Users (
    user_id INTEGER PRIMARY KEY AUTOINCREMENT,
    national_id VARCHAR(10) UNIQUE NOT NULL,
    student_number VARCHAR(15) UNIQUE NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    gender VARCHAR(10) NOT NULL CHECK (gender IN ('Male', 'Female')),
    phone_number VARCHAR(15) UNIQUE NOT NULL,
    role VARCHAR(15) DEFAULT 'Passenger' CHECK (role IN ('Passenger', 'Driver', 'Admin')),
    wallet_balance DECIMAL(12, 2) DEFAULT 0.00,
    is_verified BOOLEAN DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ۲. جدول خودروها
CREATE TABLE Vehicles (
    vehicle_id INTEGER PRIMARY KEY AUTOINCREMENT,
    owner_id INTEGER NOT NULL,
    license_plate VARCHAR(20) UNIQUE NOT NULL,
    car_model VARCHAR(50) NOT NULL,
    color VARCHAR(30) NOT NULL,
    seat_capacity INTEGER NOT NULL,
    verification_status VARCHAR(15) DEFAULT 'Pending' CHECK (verification_status IN ('Pending', 'Approved', 'Rejected')),
    FOREIGN KEY (owner_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- ۳. جدول سفرها
CREATE TABLE Trips (
    trip_id INTEGER PRIMARY KEY AUTOINCREMENT,
    driver_id INTEGER NOT NULL,
    origin_title VARCHAR(150) NOT NULL,
    origin_lat DECIMAL(10, 8) NOT NULL,
    origin_lng DECIMAL(11, 8) NOT NULL,
    destination_title VARCHAR(150) NOT NULL,
    dest_lat DECIMAL(10, 8) NOT NULL,
    dest_lng DECIMAL(11, 8) NOT NULL,
    departure_time DATETIME NOT NULL,
    available_seats INTEGER NOT NULL,
    fare_per_seat DECIMAL(10, 2) NOT NULL,
    is_women_only BOOLEAN DEFAULT 0,
    status VARCHAR(15) DEFAULT 'Active' CHECK (status IN ('Active', 'In_Progress', 'Completed', 'Cancelled')),
    FOREIGN KEY (driver_id) REFERENCES Users(user_id)
);

-- ۴. جدول رزروها
CREATE TABLE Bookings (
    booking_id INTEGER PRIMARY KEY AUTOINCREMENT,
    trip_id INTEGER NOT NULL,
    passenger_id INTEGER NOT NULL,
    seats_booked INTEGER DEFAULT 1,
    total_fare DECIMAL(10, 2) NOT NULL,
    status VARCHAR(15) DEFAULT 'Requested' CHECK (status IN ('Requested', 'Accepted', 'Rejected', 'Cancelled')),
    booked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (trip_id) REFERENCES Trips(trip_id),
    FOREIGN KEY (passenger_id) REFERENCES Users(user_id)
);

-- ۵. جدول تراکنش‌ها
CREATE TABLE Transactions (
    transaction_id INTEGER PRIMARY KEY AUTOINCREMENT,
    sender_id INTEGER NOT NULL,
    receiver_id INTEGER NOT NULL,
    booking_id INTEGER,
    amount DECIMAL(12, 2) NOT NULL,
    transaction_type VARCHAR(20) NOT NULL CHECK (transaction_type IN ('Ride_Payment', 'Wallet_Topup', 'Cancellation_Fee', 'Admin_Salary')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sender_id) REFERENCES Users(user_id),
    FOREIGN KEY (receiver_id) REFERENCES Users(user_id),
    FOREIGN KEY (booking_id) REFERENCES Bookings(booking_id)
);

-- ۶. جدول امتیازها و نظرات
CREATE TABLE Reviews (
    review_id INTEGER PRIMARY KEY AUTOINCREMENT,
    trip_id INTEGER NOT NULL,
    reviewer_id INTEGER NOT NULL,
    reviewee_id INTEGER NOT NULL,
    rating INTEGER CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (trip_id) REFERENCES Trips(trip_id),
    FOREIGN KEY (reviewer_id) REFERENCES Users(user_id),
    FOREIGN KEY (reviewee_id) REFERENCES Users(user_id)
);

-- ۷. جدول محاسبه و تسویه حقوق نهایی ادمین
CREATE TABLE Admin_Payroll (
    payroll_id INTEGER PRIMARY KEY AUTOINCREMENT,
    admin_id INTEGER NOT NULL,
    payroll_month VARCHAR(10) NOT NULL,
    base_salary DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    performance_bonus DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    deductions DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    payment_status VARCHAR(10) DEFAULT 'Pending' CHECK (payment_status IN ('Pending', 'Paid')),
    paid_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES Users(user_id)
);

-- ۸. داده‌های نمونه و کوئری محاسبه حقوق نهایی ادمین
INSERT INTO Users (national_id, student_number, full_name, gender, phone_number, role, wallet_balance, is_verified)
VALUES 
('0921111111', '404027798', 'سارا صادق‌پور', 'Female', '09150000001', 'Admin', 0.00, 1),
('0922222222', '404027799', 'فاطمه باقرزاده', 'Female', '09150000002', 'Passenger', 250000.00, 1),
('0923333333', '404027800', 'علی رضایی', 'Male', '09150000003', 'Driver', 120000.00, 1);

INSERT INTO Admin_Payroll (admin_id, payroll_month, base_salary, performance_bonus, deductions, payment_status)
VALUES 
(1, '1405-09', 15000000.00, 2500000.00, 500000.00, 'Pending');

SELECT 
    p.payroll_id,
    u.full_name AS admin_name,
