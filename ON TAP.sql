-- Tạo cơ sở dữ liệu quản lý giải đua Công thức 1
CREATE DATABASE IF NOT EXISTS f1_championship;
USE f1_championship;

-- BẢNG 1: teams (Đội đua)
CREATE TABLE teams (
    team_id INT AUTO_INCREMENT,
    team_name VARCHAR(100) NOT NULL,
    hq_country VARCHAR(50) NOT NULL,
    budget_cap DECIMAL(15,2) NOT NULL,
    current_rank INT DEFAULT 0,
    CONSTRAINT PK_teams PRIMARY KEY (team_id)
);

-- BẢNG 2: drivers (Tay đua)
CREATE TABLE drivers (
    driver_id INT AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    driver_number INT NOT NULL,
    nationality VARCHAR(50) NOT NULL,
    annual_salary DECIMAL(12,2) NOT NULL,
    team_id INT,
    CONSTRAINT PK_drivers PRIMARY KEY (driver_id),
    CONSTRAINT UQ_driver_number UNIQUE (driver_number),
    CONSTRAINT FK_drivers_teams FOREIGN KEY (team_id) REFERENCES teams(team_id)
);

-- BẢNG 3: constructors_championship (Giải đội đua)
CREATE TABLE constructors_championship (
    championship_id INT AUTO_INCREMENT,
    season_year YEAR NOT NULL,
    team_id INT,
    total_points DECIMAL(5,1) DEFAULT 0.0,
    CONSTRAINT PK_constructors_championship PRIMARY KEY (championship_id),
    CONSTRAINT FK_constructors_teams FOREIGN KEY (team_id) REFERENCES teams(team_id)
);

-- BẢNG 4: races (Chặng đua)
CREATE TABLE races (
    race_id INT AUTO_INCREMENT,
    race_name VARCHAR(100) NOT NULL,
    circuit_name VARCHAR(100) NOT NULL,
    race_date DATETIME NOT NULL,
    race_status VARCHAR(30) DEFAULT 'Scheduled',
    CONSTRAINT PK_races PRIMARY KEY (race_id)
);

-- BẢNG 5: race_results (Kết quả chặng đua)
CREATE TABLE race_results (
    result_id INT AUTO_INCREMENT,
    driver_id INT,
    race_id INT,
    grid_position INT NOT NULL,
    finish_position INT NULL, -- NULL nếu bỏ cuộc DNF
    points_earned DECIMAL(4,1) DEFAULT 0.0,
    fastest_lap_speed DECIMAL(5,2) DEFAULT 0.00,
    CONSTRAINT PK_race_results PRIMARY KEY (result_id),
    CONSTRAINT FK_results_drivers FOREIGN KEY (driver_id) REFERENCES drivers(driver_id),
    CONSTRAINT FK_results_races FOREIGN KEY (race_id) REFERENCES races(race_id)
);

-- 1. Chèn dữ liệu vào bảng teams
INSERT INTO teams (team_name, hq_country, budget_cap, current_rank) VALUES
('Red Bull Racing', 'Austria', 135000000.00, 1),
('Mercedes', 'Germany', 135000000.00, 2),
('Ferrari', 'Italy', 135000000.00, 3),
('McLaren', 'UK', 135000000.00, 4),
('Aston Martin', 'UK', 135000000.00, 5);

-- 2. Chèn dữ liệu vào bảng drivers
INSERT INTO drivers (full_name, driver_number, nationality, annual_salary, team_id) VALUES
('Max Verstappen', 1, 'Dutch', 55000000.00, 1),
('Lewis Hamilton', 44, 'British', 45000000.00, 2),
('Charles Leclerc', 16, 'Monacan', 34000000.00, 3),
('Lando Norris', 4, 'British', 25000000.00, 4),
('Fernando Alonso', 14, 'Spanish', 22000000.00, 5);

-- 3. Chèn dữ liệu vào bảng constructors_championship (Mùa giải 2026)
INSERT INTO constructors_championship (season_year, team_id, total_points) VALUES
(2026, 1, 120.5),
(2026, 2, 95.0),
(2026, 3, 88.0),
(2026, 4, 110.0),
(2026, 5, 45.5);

-- 4. Chèn dữ liệu vào bảng races
INSERT INTO races (race_name, circuit_name, race_date, race_status) VALUES
('Bahrain GP', 'Bahrain International Circuit', '2026-03-02 18:00:00', 'Finished'),
('Monaco GP', 'Circuit de Monaco', '2026-05-24 15:00:00', 'Scheduled'),
('Silverstone GP', 'Silverstone Circuit', '2026-07-05 15:00:00', 'Scheduled'),
('Suzuka GP', 'Suzuka International Racing Course', '2026-04-05 14:00:00', 'Finished'),
('Monza GP', 'Autodromo Nazionale Monza', '2026-09-06 15:00:00', 'Scheduled');

-- 5. Chèn dữ liệu vào bảng race_results (Mô phỏng chặng Bahrain và Suzuka)
INSERT INTO race_results (driver_id, race_id, grid_position, finish_position, points_earned, fastest_lap_speed) VALUES
-- Chặng 1: Bahrain GP
(1, 1, 1, 1, 26.0, 242.50), -- Max thắng + fastest lap
(2, 1, 3, 2, 18.0, 238.20), -- Lewis về nhì
(4, 1, 2, 3, 15.0, 239.10), -- Lando về ba
(3, 1, 4, 21, 0.0, 230.40),  -- Charles bị lỗi/phạt vị trí > 20
(5, 1, 5, NULL, 0.0, 0.00),   -- Alonso DNF
-- Chặng 4: Suzuka GP
(1, 4, 1, 2, 18.0, 235.10),
(4, 4, 3, 1, 25.0, 241.80), -- Lando thắng chặng
(2, 4, 2, 4, 12.0, 236.40),
(3, 4, 4, 3, 15.0, 237.90),
(5, 4, 5, 5, 10.0, 234.20);

SET SQL_SAFE_UPDATES = 0;
-- UPDATE: Tăng 10% lương cho tay đua British có điểm số hoàn thành trung bình > 15.0
UPDATE drivers
SET annual_salary = annual_salary * 1.10
WHERE nationality = 'British' 
  AND driver_id IN (
      SELECT driver_id 
      FROM race_results 
      GROUP BY driver_id 
      HAVING AVG(points_earned) > 15.0
  );

-- DELETE: Xóa tất cả các kết quả đua có vị trí hoàn thành không hợp lệ (> 20)
DELETE FROM race_results
WHERE finish_position > 20;

-- Câu 1: Tìm tay đua lương > 20M hoặc quốc tịch Hà Lan (Dutch)
SELECT full_name, driver_number, nationality
FROM drivers
WHERE annual_salary > 20000000.00 
   OR nationality = 'Dutch';

-- Câu 2: Tìm đội đua hạng 1-3 và tên quốc gia bắt đầu bằng M hoặc G
SELECT team_name, hq_country
FROM teams
WHERE (current_rank BETWEEN 1 AND 3)
  AND (hq_country LIKE 'M%' OR hq_country LIKE 'G%');

-- Câu 3: Phân trang chặng đua (Trang 2, kích thước trang = 2 -> Lấy 2 dòng, bỏ qua 2 dòng đầu)
SELECT race_id, race_name, race_date
FROM races
ORDER BY race_date DESC
LIMIT 2 OFFSET 2;

-- Câu 1: Thống kê hiệu suất tay đua, đội đua, tổng điểm và tốc độ cao nhất
SELECT 
    d.full_name AS driver_name,
    t.team_name,
    SUM(rr.points_earned) AS total_accumulated_points,
    MAX(rr.fastest_lap_speed) AS top_fastest_lap_speed
FROM drivers d
LEFT JOIN teams t ON d.team_id = t.team_id
LEFT JOIN race_results rr ON d.driver_id = rr.driver_id
GROUP BY d.driver_id, d.full_name, t.team_name;

-- Câu 2: Thống kê tổng điểm của các đội trong bảng kết quả và lọc > 50 điểm
SELECT 
    t.team_name,
    SUM(rr.points_earned) AS total_team_points
FROM teams t
JOIN drivers d ON t.team_id = d.team_id
JOIN race_results rr ON d.driver_id = rr.driver_id
GROUP BY t.team_id, t.team_name
HAVING SUM(rr.points_earned) > 50.0;

-- Câu 3: Tìm tay đua có mức lương cao nhất hệ thống sử dụng Subquery
SELECT driver_id, full_name, annual_salary
FROM drivers
WHERE annual_salary = (SELECT MAX(annual_salary) FROM drivers);

-- Câu 1: Tạo Chỉ mục Hợp phần (Composite Index) để tối ưu hiệu năng tìm kiếm thứ hạng cao
CREATE INDEX idx_driver_perf 
ON race_results (finish_position, points_earned);

-- Câu 2: Tạo View thống kê tài chính của các đội đua (loại tay đua thử nghiệm có lương = 0)
CREATE VIEW view_team_financials AS
SELECT 
    t.team_name,
    COUNT(d.driver_id) AS total_managed_drivers,
    SUM(d.annual_salary) AS total_actual_salary
FROM teams t
JOIN drivers d ON t.team_id = d.team_id
WHERE d.annual_salary > 0
GROUP BY t.team_id, t.team_name;

-- Câu 1: Tự động thưởng 50k vào lương nếu tay đua kiếm > 25 điểm trong 1 chặng
DELIMITER $$

CREATE TRIGGER after_race_result_insert
AFTER INSERT ON race_results
FOR EACH ROW
BEGIN
    -- Nếu điểm số kiếm được lớn hơn 25, tiến hành cập nhật bảng drivers
    IF NEW.points_earned > 25.0 THEN
        UPDATE drivers
        SET annual_salary = annual_salary + 50000.00
        WHERE driver_id = NEW.driver_id;
    END IF;
END$$

DELIMITER ;


-- Câu 2: Khi chặng đua đổi trạng thái thành 'Finished', tự cộng 10 điểm cho đội của tay đua vô địch
DELIMITER $$

CREATE TRIGGER after_race_status_update
AFTER UPDATE ON races
FOR EACH ROW
BEGIN
    -- Kiểm tra nếu trạng thái chuyển từ khác 'Finished' thành 'Finished'
    IF NEW.race_status = 'Finished' AND OLD.race_status <> 'Finished' THEN
        -- Tìm đội đua của tay đua về nhất (finish_position = 1) trong chặng này để cộng điểm
        UPDATE constructors_championship cc
        JOIN teams t ON cc.team_id = t.team_id
        JOIN drivers d ON t.team_id = d.team_id
        JOIN race_results rr ON d.driver_id = rr.driver_id
        SET cc.total_points = cc.total_points + 10.0
        WHERE rr.race_id = NEW.race_id 
          AND rr.finish_position = 1
          AND cc.season_year = YEAR(NEW.race_date);
    END IF;
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE proc_evaluate_driver(IN p_driver_id INT)
BEGIN
    DECLARE v_total_points DECIMAL(5,1) DEFAULT 0.0;
    DECLARE v_evaluation VARCHAR(50);

    -- Tính tổng điểm của tay đua
    SELECT COALESCE(SUM(points_earned), 0)
    INTO v_total_points
    FROM race_results
    WHERE driver_id = p_driver_id;

    -- Đánh giá dựa trên tổng điểm đạt được
    IF v_total_points > 100 THEN
        SET v_evaluation = 'World Champion Class';
    ELSEIF v_total_points BETWEEN 50 AND 100 THEN
        SET v_evaluation = 'Podium Contender';
    ELSE
        SET v_evaluation = 'Midfield Driver';
    END IF;

    -- Trả kết quả về cho hệ thống
    SELECT p_driver_id AS driver_id, v_total_points AS total_points, v_evaluation AS evaluation_class;
END$$

DELIMITER ;

DELIMITER $$

CREATE PROCEDURE proc_transfer_driver(
    IN p_driver_id INT,
    IN p_new_team_id INT
)
proc_label: BEGIN
    DECLARE v_old_team_id INT;
    DECLARE v_driver_salary DECIMAL(12,2);
    DECLARE v_new_team_current_spending DECIMAL(15,2);
    DECLARE v_new_team_budget_cap DECIMAL(15,2);

    -- Tự động tạo bảng lịch sử chuyển nhượng nếu chưa tồn tại
    CREATE TABLE IF NOT EXISTS driver_transfer_history (
        history_id INT AUTO_INCREMENT PRIMARY KEY,
        driver_id INT,
        old_team_id INT,
        new_team_id INT,
        transfer_date DATETIME
    );

    -- Lấy thông tin đội đua cũ và lương hiện tại của tay đua
    SELECT team_id, annual_salary 
    INTO v_old_team_id, v_driver_salary
    FROM drivers 
    WHERE driver_id = p_driver_id;

    -- Nếu tay đua đã ở sẵn đội mới thì không xử lý tiếp
    IF v_old_team_id = p_new_team_id THEN
        SELECT 'Tay đua đã thuộc đội này!' AS notification_message;
        LEAVE proc_label;
    END IF;

    -- Lấy trần ngân sách (budget_cap) của đội đua mới
    SELECT budget_cap 
    INTO v_new_team_budget_cap
    FROM teams 
    WHERE team_id = p_new_team_id;

    -- Tính tổng quỹ lương hiện tại của đội đua mới
    SELECT COALESCE(SUM(annual_salary), 0) 
    INTO v_new_team_current_spending
    FROM drivers 
    WHERE team_id = p_new_team_id;

    -- BẮT ĐẦU GIAO DỊCH (TRANSACTION)
    START TRANSACTION;

    -- Bước 2: Cập nhật mã đội đua mới cho tay đua
    UPDATE drivers 
    SET team_id = p_new_team_id 
    WHERE driver_id = p_driver_id;

    -- Bước 3: Ghi log vào bảng lịch sử chuyển nhượng
    INSERT INTO driver_transfer_history (driver_id, old_team_id, new_team_id, transfer_date)
    VALUES (p_driver_id, v_old_team_id, p_new_team_id, NOW());

    -- Bước 4: Kiểm tra tính toàn vẹn (Trần ngân sách)
    -- Nếu tổng chi lương hiện tại + lương tay đua mới vượt quá Budget Cap của đội
    IF (v_new_team_current_spending + v_driver_salary) > v_new_team_budget_cap THEN
        -- Hủy bỏ toàn bộ các thay đổi vừa thực hiện
        ROLLBACK;
        SELECT 'CHUYỂN NHƯỢNG THẤT BẠI: Đội mới vượt trần ngân sách (Budget Cap)!' AS notification_message;
    ELSE
        -- Hợp lệ thì tiến hành lưu vĩnh viễn dữ liệu
        COMMIT;
        SELECT 'CHUYỂN NHƯỢNG THÀNH CÔNG!' AS notification_message;
    END IF;

END$$

DELIMITER ;