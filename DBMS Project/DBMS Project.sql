DROP DATABASE IF EXISTS Tourist_Safety_Phase3;
CREATE DATABASE Tourist_Safety_Phase3;
USE Tourist_Safety_Phase3;

CREATE TABLE IF NOT EXISTS TOURIST (
    Tourist_ID INT AUTO_INCREMENT PRIMARY KEY,
    First_Name VARCHAR(50) NOT NULL,
    Middle_Name VARCHAR(50),
    Last_Name VARCHAR(50) NOT NULL,
    Nationality VARCHAR(60),
    Date_of_Birth DATE,
    Gender VARCHAR(20),
    Phone VARCHAR(20) NOT NULL,
    Email VARCHAR(120),
    Identification_Number VARCHAR(60) NOT NULL UNIQUE,
    Registration_Date DATE NOT NULL DEFAULT (CURRENT_DATE)
);

CREATE TABLE IF NOT EXISTS EMERGENCY_CONTACT (
    Emergency_Contact_ID INT AUTO_INCREMENT PRIMARY KEY,
    Tourist_ID INT NOT NULL,
    Contact_Name VARCHAR(100) NOT NULL,
    Relationship VARCHAR(40),
    Phone VARCHAR(20) NOT NULL,
    Email VARCHAR(120),
    FOREIGN KEY (Tourist_ID) REFERENCES TOURIST(Tourist_ID) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS LOCATION (
    Location_ID INT AUTO_INCREMENT PRIMARY KEY,
    Location_Name VARCHAR(120) NOT NULL,
    Location_Type VARCHAR(50),
    Area VARCHAR(100),
    District VARCHAR(100),
    Safety_Status ENUM('Normal', 'Caution', 'Restricted') NOT NULL DEFAULT 'Normal',
    Latitude DECIMAL(9,6) NOT NULL,
    Longitude DECIMAL(9,6) NOT NULL
);

CREATE TABLE IF NOT EXISTS VISIT (
    Visit_ID INT AUTO_INCREMENT PRIMARY KEY,
    Tourist_ID INT NOT NULL,
    Location_ID INT NOT NULL,
    Arrival_Time DATETIME NOT NULL,
    Departure_Time DATETIME,
    Visit_Purpose VARCHAR(200),
    CHECK (Departure_Time IS NULL OR Departure_Time >= Arrival_Time),
    FOREIGN KEY (Tourist_ID) REFERENCES TOURIST(Tourist_ID),
    FOREIGN KEY (Location_ID) REFERENCES LOCATION(Location_ID)
);

CREATE TABLE IF NOT EXISTS INCIDENT_TYPE (
    Incident_Type_ID INT AUTO_INCREMENT PRIMARY KEY,
    Type_Name VARCHAR(80) NOT NULL UNIQUE,
    Description TEXT,
    Default_Severity ENUM('Low', 'Medium', 'High', 'Critical') NOT NULL,
    Escalation_Required BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE IF NOT EXISTS DEPARTMENT (
    Department_ID INT AUTO_INCREMENT PRIMARY KEY,
    Department_Name VARCHAR(120) NOT NULL,
    Department_Type VARCHAR(50),
    Contact_Number VARCHAR(20),
    Service_Area VARCHAR(120)
);

CREATE TABLE IF NOT EXISTS RESPONSE_PERSONNEL (
    Personnel_ID INT AUTO_INCREMENT PRIMARY KEY,
    Department_ID INT NOT NULL,
    First_Name VARCHAR(50) NOT NULL,
    Last_Name VARCHAR(50) NOT NULL,
    Role VARCHAR(80) NOT NULL,
    Phone VARCHAR(20),
    Qualification VARCHAR(120),
    Employment_Status VARCHAR(50),
    FOREIGN KEY (Department_ID) REFERENCES DEPARTMENT(Department_ID)
);

CREATE TABLE IF NOT EXISTS PERSONNEL_LANGUAGE (
    Personnel_ID INT NOT NULL,
    Language VARCHAR(50) NOT NULL,
    PRIMARY KEY (Personnel_ID, Language),
    FOREIGN KEY (Personnel_ID) REFERENCES RESPONSE_PERSONNEL(Personnel_ID) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS INCIDENT (
    Incident_ID INT AUTO_INCREMENT PRIMARY KEY,
    Tourist_ID INT NOT NULL,
    Location_ID INT NOT NULL,
    Incident_Type_ID INT NOT NULL,
    Department_ID INT NOT NULL,
    Incident_Date_Time DATETIME NOT NULL,
    Description TEXT NOT NULL,
    Severity ENUM('Low', 'Medium', 'High', 'Critical') NOT NULL,
    Status ENUM('Reported', 'Under Review', 'Assigned', 'In Progress', 'Resolved', 'Closed') NOT NULL DEFAULT 'Reported',
    Report_Channel VARCHAR(50),
    Closure_Date_Time DATETIME,
    CHECK (Closure_Date_Time IS NULL OR Closure_Date_Time >= Incident_Date_Time),
    CHECK (Status != 'Closed' OR Closure_Date_Time IS NOT NULL),
    FOREIGN KEY (Tourist_ID) REFERENCES TOURIST(Tourist_ID),
    FOREIGN KEY (Location_ID) REFERENCES LOCATION(Location_ID),
    FOREIGN KEY (Incident_Type_ID) REFERENCES INCIDENT_TYPE(Incident_Type_ID),
    FOREIGN KEY (Department_ID) REFERENCES DEPARTMENT(Department_ID)
);

CREATE TABLE IF NOT EXISTS RESPONSE_ASSIGNMENT (
    Assignment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Incident_ID INT NOT NULL,
    Personnel_ID INT NOT NULL,
    Assignment_Time DATETIME NOT NULL,
    Arrival_Time DATETIME,
    Assignment_Status ENUM('Assigned', 'Accepted', 'Arrived', 'Completed', 'Cancelled') NOT NULL DEFAULT 'Assigned',
    Priority VARCHAR(20),
    CHECK (Arrival_Time IS NULL OR Arrival_Time >= Assignment_Time),
    FOREIGN KEY (Incident_ID) REFERENCES INCIDENT(Incident_ID),
    FOREIGN KEY (Personnel_ID) REFERENCES RESPONSE_PERSONNEL(Personnel_ID)
);

-- 1. TOURIST
INSERT INTO TOURIST (First_Name, Middle_Name, Last_Name, Nationality, Date_of_Birth, Gender, Phone, Email, Identification_Number, Registration_Date) VALUES
('John', NULL, 'Doe', 'USA', '1990-05-15', 'Male', '+12025550178', 'jdoe@email.com', 'P123456789', '2026-08-01'),
('Aisha', 'M', 'Khan', 'India', '1985-11-22', 'Female', '+919876543210', 'akhan@email.com', 'AADHAAR9876', '2026-08-02'),
('Carlos', NULL, 'Silva', 'Brazil', '1988-02-10', 'Male', '+551199999999', 'csilva@email.com', 'BR456789', '2026-08-03'),
('Emma', 'Jane', 'Smith', 'UK', '1992-07-30', 'Female', '+447700900000', 'esmith@email.com', 'UK987654', '2026-08-04'),
('Li', NULL, 'Wei', 'China', '1995-12-05', 'Male', '+8613800138000', 'lwei@email.com', 'CH123987', '2026-08-05');

-- 2. EMERGENCY_CONTACT
INSERT INTO EMERGENCY_CONTACT (Tourist_ID, Contact_Name, Relationship, Phone, Email) VALUES
(1, 'Jane Doe', 'Spouse', '+12025550199', 'jane.doe@email.com'),
(2, 'Rahul Khan', 'Brother', '+919876543211', NULL),
(3, 'Maria Silva', 'Mother', '+551188888888', 'msilva@email.com'),
(4, 'Tom Smith', 'Father', '+447700900001', 'tsmith@email.com'),
(5, 'Li Na', 'Sister', '+8613800138001', NULL);

-- 3. LOCATION
INSERT INTO LOCATION (Location_Name, Location_Type, Area, District, Safety_Status, Latitude, Longitude) VALUES
('Golden Temple', 'Religious', 'City Centre', 'Amritsar', 'Normal', 31.620000, 74.876500),
('Gulmarg Gondola', 'Attraction', 'Ski Resort', 'Baramulla', 'Caution', 34.049400, 74.380100),
('Dal Lake', 'Attraction', 'Boulevard', 'Srinagar', 'Normal', 34.110000, 74.870000),
('Taj Mahal', 'Monument', 'Tajganj', 'Agra', 'Normal', 27.175100, 78.042100),
('Rohtang Pass', 'Mountain', 'Manali', 'Kullu', 'Restricted', 32.371600, 77.246600);

-- 4. VISIT
INSERT INTO VISIT (Tourist_ID, Location_ID, Arrival_Time, Departure_Time, Visit_Purpose) VALUES
(1, 2, '2026-08-05 10:00:00', '2026-08-05 15:00:00', 'Skiing'),
(2, 1, '2026-08-06 08:30:00', NULL, 'Pilgrimage'),
(3, 4, '2026-08-07 09:00:00', '2026-08-07 14:00:00', 'Sightseeing'),
(4, 3, '2026-08-08 16:00:00', '2026-08-08 18:30:00', 'Boating'),
(5, 5, '2026-08-09 07:00:00', NULL, 'Trekking'),
(1, 3, '2026-08-10 11:00:00', '2026-08-10 13:00:00', 'Sightseeing');

-- 5. INCIDENT_TYPE
INSERT INTO INCIDENT_TYPE (Type_Name, Description, Default_Severity, Escalation_Required) VALUES 
('Theft', 'Loss of personal belongings', 'Medium', FALSE), 
('Medical', 'Health related issues', 'High', TRUE),
('Lost Person', 'Tourist separated from group', 'Critical', TRUE),
('Accident', 'Physical injury or crash', 'High', TRUE);

-- 6. DEPARTMENT
INSERT INTO DEPARTMENT (Department_Name, Department_Type, Contact_Number, Service_Area) VALUES 
('Tourist Police', 'Law Enforcement', '112', 'Statewide'), 
('General Hospital', 'Medical', '108', 'District Level'),
('Mountain Rescue', 'Emergency Response', '119', 'High Altitude'),
('Local Administration', 'Support', '100', 'City Limits');

-- 7. RESPONSE_PERSONNEL
INSERT INTO RESPONSE_PERSONNEL (Department_ID, First_Name, Last_Name, Role, Phone, Qualification, Employment_Status) VALUES
(1, 'Tariq', 'Ahmed', 'Patrol Officer', '9999999991', 'Police Academy', 'Active'),
(2, 'Simran', 'Kaur', 'Paramedic', '9999999992', 'BSc Nursing', 'Active'),
(3, 'Ravi', 'Kumar', 'Rescue Diver', '9999999993', 'Advanced Rescue', 'Active'),
(1, 'Anita', 'Desai', 'Inspector', '9999999994', 'Criminology', 'Active'),
(4, 'Vikram', 'Singh', 'Coordinator', '9999999995', 'Public Admin', 'Active'),
(2, 'Priya', 'Sharma', 'Doctor', '9999999996', 'MBBS', 'Active');

-- 8. PERSONNEL_LANGUAGE
INSERT INTO PERSONNEL_LANGUAGE (Personnel_ID, Language) VALUES
(1, 'Hindi'), (1, 'Kashmiri'), (1, 'English'),
(2, 'Punjabi'), (2, 'English'),
(3, 'Hindi'),
(4, 'English'), (4, 'French');

-- 9. INCIDENT
INSERT INTO INCIDENT (Tourist_ID, Location_ID, Incident_Type_ID, Department_ID, Incident_Date_Time, Description, Severity, Status, Report_Channel, Closure_Date_Time) VALUES
(1, 2, 1, 1, '2026-08-05 14:00:00', 'Wallet stolen', 'Medium', 'Closed', 'App', '2026-08-05 18:00:00'),
(2, 1, 2, 2, '2026-08-06 09:00:00', 'Fainted from heat', 'High', 'Resolved', 'Helpline', NULL),
(5, 5, 3, 3, '2026-08-09 15:00:00', 'Lost on trail', 'Critical', 'In Progress', 'Phone', NULL),
(3, 4, 1, 1, '2026-08-07 12:30:00', 'Camera missing', 'Low', 'Under Review', 'Kiosk', NULL),
(4, 3, 4, 2, '2026-08-08 17:15:00', 'Slipped on boat', 'Medium', 'Assigned', 'App', NULL);

-- 10. RESPONSE_ASSIGNMENT
INSERT INTO RESPONSE_ASSIGNMENT (Incident_ID, Personnel_ID, Assignment_Time, Arrival_Time, Assignment_Status, Priority) VALUES
(1, 1, '2026-08-05 14:05:00', '2026-08-05 14:20:00', 'Completed', 'Normal'),
(2, 2, '2026-08-06 09:02:00', '2026-08-06 09:10:00', 'Completed', 'High'),
(2, 6, '2026-08-06 09:05:00', '2026-08-06 09:15:00', 'Completed', 'Critical'),
(3, 3, '2026-08-09 15:10:00', NULL, 'Assigned', 'Critical'),
(4, 4, '2026-08-07 12:45:00', '2026-08-07 13:00:00', 'Arrived', 'Low'),
(5, 2, '2026-08-08 17:20:00', NULL, 'Accepted', 'Medium');


-- PHASE 4

USE Tourist_Safety_Phase3;
DROP PROCEDURE IF EXISTS sp_review_critical_incidents;
DELIMITER $$
CREATE PROCEDURE sp_review_critical_incidents()
BEGIN
    DECLARE v_Done INT DEFAULT 0;
    DECLARE v_Cursor_Open INT DEFAULT 0;
    DECLARE v_Incident_ID INT;
    DECLARE v_Severity VARCHAR(20);
    DECLARE v_Status VARCHAR(30);
    DECLARE v_Description TEXT;
    DECLARE v_Location_Name VARCHAR(120);
    DECLARE v_Active_Assignments INT;
 
    DECLARE incident_cursor CURSOR FOR
        SELECT i.Incident_ID, i.Severity, i.Status, i.Description,
               l.Location_Name,
               (SELECT COUNT(*) FROM response_assignment ra
                WHERE ra.Incident_ID = i.Incident_ID
                  AND ra.Assignment_Status IN ('Assigned','Accepted','Arrived'))
        FROM incident i
        JOIN location l ON i.Location_ID = l.Location_ID
        WHERE i.Severity IN ('High','Critical')
          AND i.Status NOT IN ('Resolved','Closed')
        ORDER BY i.Severity DESC;
 
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_Done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_Cursor_Open = 1 THEN CLOSE incident_cursor; END IF;
        DROP TEMPORARY TABLE IF EXISTS Critical_Incident_Report;
        RESIGNAL;
    END;
 
    DROP TEMPORARY TABLE IF EXISTS Critical_Incident_Report;
    CREATE TEMPORARY TABLE Critical_Incident_Report (
        Incident_ID INT, Severity VARCHAR(20), Status VARCHAR(30),
        Description TEXT, Location_Name VARCHAR(120),
        Active_Assignments INT
    );
 
    OPEN incident_cursor;
    SET v_Cursor_Open = 1;
    incident_loop: LOOP
        FETCH incident_cursor INTO v_Incident_ID, v_Severity, v_Status,
            v_Description, v_Location_Name, v_Active_Assignments;
        IF v_Done = 1 THEN LEAVE incident_loop; END IF;
        INSERT INTO Critical_Incident_Report
        VALUES (v_Incident_ID, v_Severity, v_Status, v_Description,
                v_Location_Name, v_Active_Assignments);
    END LOOP;
    CLOSE incident_cursor;
    SET v_Cursor_Open = 0;
    SELECT * FROM Critical_Incident_Report;
    DROP TEMPORARY TABLE Critical_Incident_Report;
END $$
DELIMITER ;

CALL sp_review_critical_incidents();

USE Tourist_Safety_Phase3;
DROP PROCEDURE IF EXISTS sp_review_pending_assignments;
DELIMITER $$
CREATE PROCEDURE sp_review_pending_assignments()
BEGIN
    DECLARE v_Done INT DEFAULT 0;
    DECLARE v_Cursor_Open INT DEFAULT 0;
    DECLARE v_Assignment_ID INT;
    DECLARE v_Incident_ID INT;
    DECLARE v_Personnel_Name VARCHAR(110);
    DECLARE v_Severity VARCHAR(20);
    DECLARE v_Assignment_Status VARCHAR(20);
    DECLARE v_Assignment_Time DATETIME;
    DECLARE v_Waiting_Minutes INT;
 
    DECLARE assignment_cursor CURSOR FOR
        SELECT ra.Assignment_ID, ra.Incident_ID,
               CONCAT(rp.First_Name,' ',rp.Last_Name), i.Severity,
               ra.Assignment_Status, ra.Assignment_Time,
               TIMESTAMPDIFF(MINUTE,ra.Assignment_Time,NOW())
        FROM response_assignment ra
        JOIN response_personnel rp ON ra.Personnel_ID = rp.Personnel_ID
        JOIN incident i ON ra.Incident_ID = i.Incident_ID
        WHERE ra.Arrival_Time IS NULL
          AND ra.Assignment_Status IN ('Assigned','Accepted')
        ORDER BY ra.Assignment_Time;
 
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_Done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_Cursor_Open = 1 THEN CLOSE assignment_cursor; END IF;
        DROP TEMPORARY TABLE IF EXISTS Pending_Assignment_Report;
        RESIGNAL;
    END;
 
    DROP TEMPORARY TABLE IF EXISTS Pending_Assignment_Report;
    CREATE TEMPORARY TABLE Pending_Assignment_Report (
        Assignment_ID INT, Incident_ID INT, Personnel_Name VARCHAR(110),
        Severity VARCHAR(20), Assignment_Status VARCHAR(20),
        Assignment_Time DATETIME, Waiting_Minutes INT
    );
 
    OPEN assignment_cursor;
    SET v_Cursor_Open = 1;
    assignment_loop: LOOP
        FETCH assignment_cursor INTO v_Assignment_ID, v_Incident_ID,
            v_Personnel_Name, v_Severity, v_Assignment_Status,
            v_Assignment_Time, v_Waiting_Minutes;
        IF v_Done = 1 THEN LEAVE assignment_loop; END IF;
        INSERT INTO Pending_Assignment_Report
        VALUES (v_Assignment_ID, v_Incident_ID, v_Personnel_Name,
                v_Severity, v_Assignment_Status, v_Assignment_Time,
                v_Waiting_Minutes);
    END LOOP;
    CLOSE assignment_cursor;
    SET v_Cursor_Open = 0;
    SELECT * FROM Pending_Assignment_Report;
    DROP TEMPORARY TABLE Pending_Assignment_Report;
END $$
DELIMITER ;

CALL sp_review_pending_assignments();


USE Tourist_Safety_Phase3;
DROP PROCEDURE IF EXISTS sp_assign_response_personnel;
DELIMITER $$
CREATE PROCEDURE sp_assign_response_personnel(
    IN p_Incident_ID INT,
    IN p_Personnel_ID INT
)
BEGIN
    DECLARE v_Incident_Status VARCHAR(30);
    DECLARE v_Severity VARCHAR(20);
    DECLARE v_Employment_Status VARCHAR(50);
    DECLARE v_Existing_Assignment INT DEFAULT 0;
    DECLARE v_Assignment_Priority VARCHAR(20);
 
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
 
    START TRANSACTION;
    SELECT Status, Severity INTO v_Incident_Status, v_Severity
    FROM incident WHERE Incident_ID = p_Incident_ID;
 
    IF v_Incident_Status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Incident does not exist.';
    END IF;
    IF v_Incident_Status IN ('Resolved','Closed') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot assign personnel to a resolved or closed incident.';
    END IF;
 
    SELECT Employment_Status INTO v_Employment_Status
    FROM response_personnel WHERE Personnel_ID = p_Personnel_ID;
 
    IF v_Employment_Status IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Personnel member does not exist or has no employment status.';
    END IF;
    IF LOWER(TRIM(v_Employment_Status)) <> 'active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only active personnel can be assigned.';
    END IF;
 
    SELECT COUNT(*) INTO v_Existing_Assignment
    FROM response_assignment
    WHERE Incident_ID = p_Incident_ID
      AND Personnel_ID = p_Personnel_ID
      AND Assignment_Status IN ('Assigned','Accepted','Arrived');
 
    IF v_Existing_Assignment > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'This personnel member is already actively assigned to this incident.';
    END IF;
 
    SET v_Assignment_Priority = v_Severity;
    INSERT INTO response_assignment
        (Incident_ID,Personnel_ID,Assignment_Time,Assignment_Status,Priority)
    VALUES (p_Incident_ID,p_Personnel_ID,NOW(),'Assigned',v_Assignment_Priority);
 
    IF v_Incident_Status IN ('Reported','Under Review') THEN
        UPDATE incident SET Status = 'Assigned'
        WHERE Incident_ID = p_Incident_ID;
    END IF;
    COMMIT;
 
    SELECT LAST_INSERT_ID() AS New_Assignment_ID,
           p_Incident_ID AS Incident_ID,
           p_Personnel_ID AS Personnel_ID,
           'Personnel assigned successfully.' AS Message;
END $$
DELIMITER ;

CALL sp_assign_response_personnel(3, 1);


USE Tourist_Safety_Phase3;
DROP PROCEDURE IF EXISTS sp_close_incident;
DELIMITER $$
CREATE PROCEDURE sp_close_incident(IN p_Incident_ID INT)
BEGIN
    DECLARE v_Status VARCHAR(30);
    DECLARE v_Incident_Count INT DEFAULT 0;
    DECLARE v_Active_Assignments INT DEFAULT 0;
 
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
 
    START TRANSACTION;
    SELECT COUNT(*) INTO v_Incident_Count
    FROM incident WHERE Incident_ID = p_Incident_ID;
 
    IF v_Incident_Count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Incident does not exist.';
    END IF;
 
    SELECT Status INTO v_Status
    FROM incident WHERE Incident_ID = p_Incident_ID FOR UPDATE;
 
    IF v_Status = 'Closed' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Incident is already closed.';
    END IF;
    IF v_Status <> 'Resolved' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only resolved incidents can be closed.';
    END IF;
 
    SELECT COUNT(*) INTO v_Active_Assignments
    FROM response_assignment
    WHERE Incident_ID = p_Incident_ID
      AND Assignment_Status IN ('Assigned','Accepted','Arrived');
 
    IF v_Active_Assignments > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot close incident while active assignments exist.';
    END IF;
 
    UPDATE incident
    SET Status = 'Closed', Closure_Date_Time = NOW()
    WHERE Incident_ID = p_Incident_ID;
    COMMIT;
 
    SELECT p_Incident_ID AS Incident_ID, 'Closed' AS New_Status,
           'Incident closed successfully.' AS Message;
END $$
DELIMITER ;

CALL sp_close_incident(2);


USE Tourist_Safety_Phase3;
DROP FUNCTION IF EXISTS fn_get_incident_age_hours;
DELIMITER $$
CREATE FUNCTION fn_get_incident_age_hours(p_Incident_ID INT)
RETURNS DECIMAL(10,2)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_Incident_Time DATETIME;
    DECLARE v_Age_Hours DECIMAL(10,2);
 
    SELECT Incident_Date_Time INTO v_Incident_Time
    FROM incident WHERE Incident_ID = p_Incident_ID;
 
    IF v_Incident_Time IS NULL THEN
        RETURN NULL;
    END IF;
 
    SET v_Age_Hours =
        TIMESTAMPDIFF(SECOND,v_Incident_Time,NOW()) / 3600;
    RETURN v_Age_Hours;
END $$
DELIMITER ;

SELECT Incident_ID, Description, fn_get_incident_age_hours(Incident_ID) AS Age_Hours
FROM incident;


USE Tourist_Safety_Phase3;
DROP FUNCTION IF EXISTS fn_get_response_duration_minutes;
DELIMITER $$
CREATE FUNCTION fn_get_response_duration_minutes(p_Assignment_ID INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_Assignment_Count INT DEFAULT 0;
    DECLARE v_Duration INT;
 
    SELECT COUNT(*) INTO v_Assignment_Count
    FROM response_assignment WHERE Assignment_ID = p_Assignment_ID;
 
    IF v_Assignment_Count = 0 THEN
        RETURN NULL;
    END IF;
 
    SELECT TIMESTAMPDIFF(MINUTE,Assignment_Time,Arrival_Time)
    INTO v_Duration
    FROM response_assignment WHERE Assignment_ID = p_Assignment_ID;
 
    RETURN v_Duration;
END $$
DELIMITER ;

SELECT Assignment_ID, Incident_ID,
       fn_get_response_duration_minutes(Assignment_ID) AS Response_Minutes
FROM response_assignment;


USE Tourist_Safety_Phase3;
DROP TRIGGER IF EXISTS trg_validate_incident_closure;
DELIMITER $$
CREATE TRIGGER trg_validate_incident_closure
BEFORE UPDATE ON incident
FOR EACH ROW
BEGIN
    DECLARE v_Active_Assignments INT DEFAULT 0;
 
    IF NEW.Status = 'Closed' THEN
        IF OLD.Status <> 'Resolved' THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only resolved incidents can be closed.';
        END IF;
 
        SELECT COUNT(*) INTO v_Active_Assignments
        FROM response_assignment
        WHERE Incident_ID = NEW.Incident_ID
          AND Assignment_Status IN ('Assigned','Accepted','Arrived');
 
        IF v_Active_Assignments > 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot close incident with active assignments.';
        END IF;
 
        IF NEW.Closure_Date_Time IS NULL THEN
            SET NEW.Closure_Date_Time = NOW();
        END IF;
 
        IF NEW.Closure_Date_Time < NEW.Incident_Date_Time THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Closure time cannot be earlier than incident time.';
        END IF;
    END IF;
END $$
DELIMITER ;

UPDATE incident
SET Status = 'Closed'
WHERE Incident_ID = 4;


USE Tourist_Safety_Phase3;
DROP TRIGGER IF EXISTS trg_validate_response_assignment;
DELIMITER $$
CREATE TRIGGER trg_validate_response_assignment
BEFORE INSERT ON response_assignment
FOR EACH ROW
BEGIN
    DECLARE v_Incident_Count INT DEFAULT 0;
    DECLARE v_Personnel_Count INT DEFAULT 0;
    DECLARE v_Existing_Assignment INT DEFAULT 0;
    DECLARE v_Incident_Status VARCHAR(30);
    DECLARE v_Employment_Status VARCHAR(50);
 
    SELECT COUNT(*) INTO v_Incident_Count
    FROM incident WHERE Incident_ID = NEW.Incident_ID;
    IF v_Incident_Count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Incident does not exist.';
    END IF;
 
    SELECT Status INTO v_Incident_Status
    FROM incident WHERE Incident_ID = NEW.Incident_ID;
    IF v_Incident_Status IN ('Resolved','Closed') THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot assign personnel to a resolved or closed incident.';
    END IF;
 
    SELECT COUNT(*) INTO v_Personnel_Count
    FROM response_personnel WHERE Personnel_ID = NEW.Personnel_ID;
    IF v_Personnel_Count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Personnel member does not exist.';
    END IF;
 
    SELECT Employment_Status INTO v_Employment_Status
    FROM response_personnel WHERE Personnel_ID = NEW.Personnel_ID;
    IF v_Employment_Status IS NULL
       OR LOWER(TRIM(v_Employment_Status)) <> 'active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Only active personnel can be assigned.';
    END IF;
 
    SELECT COUNT(*) INTO v_Existing_Assignment
    FROM response_assignment
    WHERE Incident_ID = NEW.Incident_ID
      AND Personnel_ID = NEW.Personnel_ID
      AND Assignment_Status IN ('Assigned','Accepted','Arrived');
    IF v_Existing_Assignment > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Personnel member already has an active assignment.';
    END IF;
END $$
DELIMITER ;

INSERT INTO response_assignment
    (Incident_ID, Personnel_ID, Assignment_Time, Assignment_Status, Priority)
VALUES
    (2, 1, NOW(), 'Assigned', 'High');