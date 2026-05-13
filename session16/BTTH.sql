DROP DATABASE CarRentalManagement;
CREATE DATABASE CarRentalManagement;
USE CarRentalManagement;

CREATE TABLE Vehicles (
	vehicle_id varchar(20) primary key,
    vehicle_name varchar(100) not null,
    vehicle_type enum('Sedan', 'SUV', 'Van', 'Hatchback'),
    daily_rate decimal(10,2) check (daily_rate > 0),
    `status` enum('Available', 'Rented', 'Maintenance') default 'Available'
);

CREATE TABLE Clients (
	client_id varchar(20) primary key,
    full_name varchar(100) not null,
    citizen_id varchar(30) unique not null,
    phone_number varchar(20) not null,
    register_date date default (current_date)
);

CREATE TABLE Rentals (
	rental_id varchar(20) primary key,
    client_id varchar(20),
    vehicle_id varchar(20),
    start_date date,
    expected_return_date date,
    total_amount decimal(10,2) check (total_amount >= 0 ),
    `status` enum('Active', 'Completed', 'Cancelled') default 'Active',
    foreign key (client_id) references Clients (client_id),
    foreign key (vehicle_id) references Vehicles (vehicle_id)
);

CREATE TABLE Payments (
	payment_id varchar(20) primary key,
    rental_id varchar(20),
    payment_date date,
    amount decimal(10,2) check (amount > 0),
    method enum('Cash', 'Card', 'Transfer'),
    foreign key (rental_id) references Rentals (rental_id)
);

CREATE TABLE Maintenance_Logs (
	log_id int primary key auto_increment,
    vehicle_id varchar(20),
    `description` varchar(200),
    maintenance_date date,
    cost decimal(10,2) default 0 check (cost >= 0),
    foreign key (vehicle_id) references Vehicles (vehicle_id)
);

INSERT INTO Vehicles (vehicle_id, vehicle_name, vehicle_type, daily_rate, `status`) VALUES
('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
('V002', 'Hyundai Tucson', 'SUV', 1200000, 'Rented'),
('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
('V004', 'Mazda CX5', 'SUV', 1300000, 'Maintenance'),
('V005', 'Kia Morning', 'Hatchback', 500000, 'Available');

INSERT INTO Clients (client_id, full_name, citizen_id, phone_number, register_date) VALUES
('C001', 'Nguyen Van An', '001199900001', '0901112223', '2024-01-15'),
('C002', 'Tran Thi Bich', '001198800002', '0988877766', '2024-06-20'),
('C003', 'Le Hoang Nam', '001200000003', '0903334445', '2025-03-10'),
('C004', 'Nguyen Minh Duc', '001199500004', '0355556667', '2023-12-05'),
('C005', 'Pham Thu Ha', '001200100005', '0779998881', '2026-01-01');

INSERT INTO Rentals (rental_id, client_id, vehicle_id, start_date, expected_return_date, total_amount, `status`) VALUES
('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000, 'Active'),
('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
('R003', 'C003', 'V003', '2025-03-12', '2025-03-15', 5400000, 'Completed'),
('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),
('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');

INSERT INTO Payments (payment_id, rental_id, payment_date, amount, method) VALUES
('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
('P003', 'R004', '2024-12-22', 1000000, 'Card'),
('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
('P005', 'R005', '2026-01-05', 2000000, 'Cash');

INSERT INTO Maintenance_Logs (log_id, vehicle_id, `description`, maintenance_date, cost) VALUES
(1, 'V004', 'Bao duong dong co', '2025-12-01', 1500000),
(2, 'V001', 'Thay dau may', '2023-11-15', 300000),
(3, 'V003', 'Kiem tra phanh', '2024-05-20', 700000),
(4, 'V005', 'Ve sinh noi that', '2023-10-10', 200000),
(5, 'V002', 'Sua dieu hoa', '2025-01-05', 900000);

SELECT * FROM Vehicles;
SELECT * FROM Clients;
SELECT * FROM Rentals;
SELECT * FROM Payments;
SELECT * FROM Maintenance_Logs;

-- UPDATE
UPDATE Vehicles
SET daily_rate = daily_rate * 1.10
WHERE vehicle_type = 'SUV';

-- DELETE
DELETE FROM Maintenance_Logs
WHERE cost < 500000 AND maintenance_date < '2024-01-01';

-- PHẦN 2
-- Câu 1
SELECT * FROM Rentals
WHERE start_date BETWEEN '2025-01-01' AND '2025-03-31';

-- Câu 2
SELECT full_name, phone_number
FROM Clients
WHERE full_name LIKE 'Nguyen%' AND year(register_date) < '2025';

-- Câu 3
SELECT * FROM Payments
ORDER BY amount DESC
LIMIT 4 OFFSET 2;

-- PHẦN 3
-- Câu 1
SELECT 
v.vehicle_name, 
v.vehicle_type, 
r.start_date as rental_date, 
r.total_amount
FROM Vehicles v
LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id;

-- Câu 2
SELECT 
c.full_name,
SUM(p.amount) as total_paid
FROM Clients c
JOIN Rentals r ON c.client_id = r.client_id
JOIN Payments p ON r.rental_id = p.rental_id
GROUP BY c.client_id, c.full_name
HAVING SUM(p.amount) > 20000000;

-- Câu 3
SELECT 
v.vehicle_type,
COUNT(r.rental_id) as rental_count
FROM vehicles v
JOIN Rentals r ON v.vehicle_id = r.vehicle_id
GROUP BY v.vehicle_type
ORDER BY rental_count DESC
LIMIT 1;

-- PHẦN 4
-- Câu 1
CREATE INDEX idx_rental_dates
ON Rentals (start_date, expected_return_date);

-- Câu 2
CREATE VIEW vw_vehicle_status_summary AS
SELECT
	v.vehicle_name,
    v.vehicle_type,
    COUNT(r.rental_id) as total_rentals,
    COALESCE(SUM(r.total_amount), 0) AS total_revenue	
FROM Vehicles v
LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id
GROUP BY v.vehicle_id, v.vehicle_name, v.vehicle_type;

SELECT * FROM vw_vehicle_status_summary;

-- PHẦN 5
-- Câu 1
DELIMITER //

CREATE TRIGGER trg_after_payment_insert 
AFTER INSERT ON Payments
FOR EACH ROW
BEGIN
	UPDATE Rentals
    SET `status` = 'Completed'
    WHERE rental_id = NEW.rental_id;
    
    UPDATE Vehicles v
    JOIN Rentals r ON v.vehicle_id = r.vehicle_id
    SET v.`status` = 'Available'
    WHERE r.rental_id = NEW.rental_id;
END //

DELIMITER ;

SHOW TRIGGERS;

-- Câu 2
DELIMITER //

CREATE TRIGGER trg_prevent_delete_active_client
BEFORE INSERT ON Clients 
FOR EACH ROW
BEGIN
	IF EXISTS (
		SELECT * FROM Rentals
        WHERE client_id = NEW.client_id AND `status` = 'Active'
    ) THEN 
		SIGNAL SQLSTATE '45000'
		SET MESSAGE_TEXT = 'Khong the xoa khach hang vi con don thue dang hoat dong!';
	END IF;
END // 

DELIMITER ;

-- PHẦN 6
-- Câu 1
DELIMITER //

CREATE PROCEDURE sp_get_vehicle_availability(
    IN p_vehicle_id varchar(20),
    OUT p_message varchar(50)
)
BEGIN
    DECLARE v_status varchar(20);

    -- Kiểm tra xe có tồn tại không
    SELECT `status` INTO v_status
    FROM Vehicles
    WHERE vehicle_id = p_vehicle_id;

    IF v_status IS NULL THEN
        SET p_message = 'Vehicle not found';
    ELSE
        IF EXISTS (
            SELECT * FROM Rentals
            WHERE vehicle_id = p_vehicle_id AND `status` = 'Active'
        ) THEN
            SET p_message = 'Busy';
        ELSE
            SET p_message = 'Ready';
        END IF;
    END IF;
END;
//

DELIMITER ;

-- Câu 2

    
