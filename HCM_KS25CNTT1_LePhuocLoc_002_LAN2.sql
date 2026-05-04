


-- Phần 1 thiết kế mô hình
CREATE TABLE Course (
	id VARCHAR(50),
    course_name VARCHAR(100) NOT NULL,
    teacher VARCHAR(100) NOT NULL,
    course_price DECIMAL(18,2),
    course_duration INT NOT NULL,
    
    CONSTRAINT PK_Course PRIMARY KEY(id),
    CONSTRAINT CK_course_price CHECK(course_price >= 0),
    CONSTRAINT CK_course_duration CHECK(course_duration >= 0)
);


CREATE TABLE Students (
	id VARCHAR(50),
    fullname VARCHAR(100) NOT NULL,
    email VARCHAR(50) NOT NULL,
    phone VARCHAR(10) NOT NULL,
    dob TIMESTAMP DEFAULT(CURRENT_TIMESTAMP),
    
    CONSTRAINT PK_Students PRIMARY KEY(id),
    CONSTRAINT UQ_email UNIQUE(email),
	CONSTRAINT UQ_phone UNIQUE(phone)
);


CREATE TABLE Enrollments (
	id VARCHAR(50),
    Enrollment_date TIMESTAMP DEFAULT(CURRENT_TIMESTAMP),
    method ENUM('Tiền mặt','Chuyển khoản') NOT NULL,
    student_id VARCHAR(50) NOT NULL,
    CONSTRAINT PK_Enrollment PRIMARY KEY(id),
    CONSTRAINT Fk_student_id FOREIGN KEY(student_id) REFERENCES Students(id) ON DELETE CASCADE
);


CREATE TABLE Enrollment_Detail (
	id VARCHAR(50),
    student_status ENUM('Đang học','Bảo lưu') NOT NULL,
    final_score DECIMAL(18,1),
    Enrollments_id VARCHAR(50) NOT NULL,
    Course_id VARCHAR(50) NOT NULL,
    
    CONSTRAINT PK_Enrollment_Detail PRIMARY KEY(id),
    CONSTRAINT CK_final_score CHECK(final_score >= 0 AND final_score <= 10) ,
    CONSTRAINT Fk_Enrollments_id FOREIGN KEY(Enrollments_id) REFERENCES Enrollments(id) ON DELETE CASCADE,
    CONSTRAINT Fk_Course_id FOREIGN KEY(Course_id) REFERENCES Course(id) ON DELETE CASCADE
);

-- PHẦN 2: ĐỊNH NGHĨA DỮ LIỆU - DDL
CREATE DATABASE CenterManagement;
USE CenterManagement;


-- Alter: Thêm cột Ghi_chu (kiểu văn bản) vào bảng Enrollment.
ALTER TABLE Enrollments
ADD COLUMN Ghi_chu  TEXT NOT NULL;

-- Alter: Đổi tên cột Giảng viên thành Giao_Vien.
ALTER TABLE Course
RENAME COLUMN teacher TO tea_cher;

-- Drop: Viết câu lệnh xóa bảng Enrollment_Detail và bảng Enrollment.

DROP TABLE Enrollment_Detail, Enrollments;


-- PHẦN 3: THAO TÁC DỮ LIỆU - DML

-- bảng khóa học
INSERT INTO Course
VALUES
('PDC001', 'Trở thành người tỷ phú trong 1 đêm','Lê Hà Thanh Sang', 36000000, 100),
('PDC002', 'Trở thành người tỷ phú trong 2 đêm','Trần Quốc Tuấn', 67000000, 200),
('PDC003', 'Trở thành người tỷ phú trong 3 đêm','Nguyễn Bá Minh Đạo', 18000000, 300),
('PDC004', 'Trở thành người tỷ phú trong 4 đêm','Nguyễn Thanh Bình Phước', 12000000, 400),
('PDC005', 'Trở thành người tỷ phú trong 5 đêm','Trần Anh', 89000000, 500);

-- bảng học sinh
INSERT INTO Students(id, fullname,email,phone)
VALUES 
('PDS001', 'Elon Musk', 'elonMusk@gmail.com', '0123456789'),
('PDS002', 'Mark zukeberg', 'Mark@gmail.com', '9876543210'),
('PDS003', 'Tim Cook', 'Tim@gmail.com', '0908743111'),
('PDS004', 'Amazon', 'Amazon@gmail.com', '0908743112'),
('PDS005', 'Lê Phước Lộc', 'LocLe@gmail.com', '0908743113');

-- bảng Enrollments 
INSERT INTO Enrollments (id, Enrollment_date, method, student_id, Ghi_chu)
VALUES
('ENR001', '2026-07-18', 'Tiền mặt', 'PDS001', 'Ông chủ tesla'),
('ENR002', '2026-07-15','Chuyển khoản', 'PDS002', 'ông chủ Facebook'),
('ENR003', '2026-07-30' ,'Tiền mặt', 'PDS003', 'ông chủ Iphone'),
('ENR004', '2026-07-30' , 'Chuyển khoản', 'PDS004', 'ông chủ amazon'),
('ENR005', '2026-07-30' , 'Tiền mặt', 'PDS005', 'Học viên VIP');

-- Thêm dữ liệu bảng Enrollment_Detail

INSERT INTO Enrollment_Detail (id, student_status, final_score, Enrollments_id, Course_id)
VALUES
('PDK001', 'Đang học', 8.5, 'ENR001', 'PDC001'),
('PDK002', 'Đang học', 7.0, 'ENR002', 'PDC002'),
('PDK003', 'Bảo lưu', 6.5, 'ENR003', 'PDC003'),
('PDK004', 'Đang học', 9.0, 'ENR004', 'PDC004'),
('PDK005', 'Đang học', 8.0, 'ENR005', 'PDC005');

-- Update: Giảm Học phí đi 10% cho tất cả các khóa học do giảng viên 'Trần Anh' phụ trách.
SET SQL_SAFE_UPDATES = 0; -- tắt safe mode nha khầy


UPDATE Course
SET  course_price = course_price * 0.9
WHERE tea_cher = 'Trần Anh';

-- Delete: Xóa thông tin những học viên chưa cung cấp địa chỉ Email (Email là NULL).

DELETE FROM Students WHERE email IS NULL;

-- PHẦN 4: TRUY VẤN DỮ LIỆU - SELECT

-- Tìm tất cả các khóa học có học phí nằm trong khoảng từ 1,000,000 VNĐ đến 3,000,000 VNĐ.
SELECT * FROM Course WHERE course_price >= 1000000 AND course_price <= 3000000;

-- Hiển thị Họ tên học viên và Mã phiếu đăng ký của những người đã ghi danh trong tháng 7 năm 2026.
SELECT fullname
FROM Students
WHERE id IN (
    SELECT student_id
    FROM Enrollments
    WHERE Enrollment_date BETWEEN '2026-07-01' AND '2026-07-31'
);

-- Liệt kê danh sách Tên khóa học đã được đăng ký trong phiếu có mã là 'PDK001
SELECT course_name
FROM Course
WHERE id IN (
    SELECT Course_id
    FROM Enrollment_Detail
    WHERE id = 'PDK001'
);

-- Tìm thông tin những học viên (Họ tên, SĐT, Email) đã từng đăng ký khóa học có tên là 'IELTS 6.5'.
SELECT fullname, phone, email
FROM Students
WHERE id IN (
    SELECT student_id
    FROM Enrollments
    WHERE id IN (
        SELECT Enrollments_id
        FROM Enrollment_Detail
        WHERE Course_id = (
            SELECT id
            FROM Course
            WHERE course_name = 'IELTS 6.5'
        )
    )
);

-- Hiển thị chi tiết (Mã phiếu đăng ký, Tên khóa học, Giảng viên, Điểm số) của các lượt đăng ký có trạng thái học là 'Đang học'.
SELECT id, course_name, tea_cher
FROM Course
WHERE id IN (
    SELECT Course_id
    FROM Enrollment_Detail
    WHERE student_status = 'Đang học'
);