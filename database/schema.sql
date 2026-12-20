-- ==========================================
-- اسکریپت کامل دیتابیس پروژه UniRide (هم‌مسیر)
-- هماهنگ با صفحات UI: ورود/ثبت‌نام، ثبت سفر، رزرو و پروفایل
-- ==========================================

-- ۱. جدول کاربران (مسافر، راننده، ادمین)
CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    national_id VARCHAR(10) UNIQUE,
    student_number VARCHAR(20) UNIQUE NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    university VARCHAR(100) DEFAULT 'دانشگاه فردوسی مشهد',
    gender ENUM('Male', 'Female') DEFAULT 'Female',
    phone_number VARCHAR(15) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('passenger', 'driver', 'both', 'admin') DEFAULT 'passenger',
    wallet_balance DECIMAL(12, 2) DEFAULT 0.00,
    is_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ۲. جدول خودروها (مخصوص رانندگان)
CREATE TABLE Vehicles (
    vehicle_id INT PRIMARY KEY AUTO_INCREMENT,
    owner_id INT NOT NULL,
    license_plate VARCHAR(20) UNIQUE NOT NULL,
    car_model VARCHAR(50) NOT NULL,
    color VARCHAR(30) NOT NULL,
    seat_capacity INT DEFAULT 4,
    verification_status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    FOREIGN KEY (owner_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- ۳. جدول سفرهای ثبت‌شده توسط راننده
CREATE TABLE Rides (
    ride_id INT PRIMARY KEY AUTO_INCREMENT,
    driver_id INT NOT NULL,
    vehicle_id INT,
    origin VARCHAR(150) NOT NULL,
    destination VARCHAR(150) NOT NULL,
    departure_date DATE NOT NULL,
    departure_time TIME NOT NULL,
    available_seats INT NOT NULL,
    price_per_seat DECIMAL(10, 2) NOT NULL,
    women_only BOOLEAN DEFAULT FALSE,
    status ENUM('active', 'completed', 'cancelled') DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (driver_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (vehicle_id) REFERENCES Vehicles(vehicle_id) ON DELETE SET NULL
);

-- ۴. جدول رزرو صندلی توسط مسافر
CREATE TABLE Bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    ride_id INT NOT NULL,
    passenger_id INT NOT NULL,
    seats_booked INT DEFAULT 1,
    total_price DECIMAL(10, 2) NOT NULL,
    status ENUM('pending', 'confirmed', 'rejected', 'cancelled') DEFAULT 'pending',
    booked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ride_id) REFERENCES Rides(ride_id) ON DELETE CASCADE,
    FOREIGN KEY (passenger_id) REFERENCES Users(user_id) ON DELETE CASCADE
);
