USE StudentDB;
-- YÊU CẦU:
-- PHẦN A – CƠ BẢN
-- Câu 1:  Tạo View View_StudentBasic hiển thị: StudentID, FullName , DeptName. Sau đó truy vấn toàn bộ View_StudentBasic;
-- Câu 2: Tạo Regular Index cho cột FullName của bảng Student.
-- Câu 3: Viết Stored Procedure GetStudentsIT
-- Không có tham số
-- Chức năng: hiển thị toàn bộ sinh viên thuộc khoa Information Technology trong bảng Student + DeptName từ bảng Department.
-- Gọi đến procedue GetStudentsIT.
--  PHẦN B – KHÁ
-- Câu 4: 
-- a)Tạo View View_StudentCountByDept hiển thị: DeptName, TotalStudents (số sinh viên mỗi khoa).
-- b)Từ View trên, viết truy vấn hiển thị khoa có nhiều sinh viên nhất.
-- Câu 5:Viết Stored Procedure GetTopScoreStudent
-- Tham số: IN p_CourseID
-- Chức năng: Hiển thị sinh viên có điểm cao nhất trong môn học được truyền vào. 
-- b) Gọi thủ tục trên để tìm sinh viên có điểm cao nhất môn Database Systems (C00001).
-- PHẦN C – GIỎI
-- Bài 6: 
-- Nhà trường muốn quản lý việc cập nhật điểm cho môn
--  Database Systems (C00001) theo quy tắc:
-- Chỉ cho phép cập nhật điểm cho sinh viên thuộc khoa IT.


-- Nếu điểm mới > 10 → tự động gán = 10.


-- Việc cập nhật phải thực hiện thông qua Stored Procedure.


-- Dữ liệu cập nhật phải đảm bảo không vi phạm điều kiện của View.
-- Yêu cầu thực hiện: 
-- a) – Tạo VIEW
-- Tạo View View_IT_Enrollment_DB
-- Hiển thị các sinh viên:
-- Thuộc khoa IT
-- Đăng ký môn C00001
-- View phải có WITH CHECK OPTION.
-- b)Viết Stored Procedure UpdateScore_IT_DB
-- Tham số:
-- IN p_StudentID
-- INOUT p_NewScore
-- Xử lý:
-- Nếu p_NewScore > 10 → gán lại = 10
-- Cập nhật điểm thông qua View View_IT_Enrollment_DB.
-- c) GỌI THỦ TỤC
-- viết lệnh CALL để kiểm tra thủ tục:
-- Yêu cầu:
-- Khai báo biến để nhận giá trị INOUT.
-- Gọi thủ tục để cập nhật điểm cho một sinh viên bất kỳ thuộc khoa IT.
-- Sau khi gọi:
-- Hiển thị lại giá trị điểm mới.
-- Kiểm tra dữ liệu trong View View_IT_Enrollment_DB.
   -- CÂU 1: Tạo View View_StudentBasic hiển thị: StudentID, FullName , DeptName. Sau đó truy vấn toàn bộ View_StudentBasic;
CREATE OR REPLACE VIEW View_StudentBasic AS 
SELECT s.StudentID,s.FullName,d.DeptName FROM Student s JOIN Department d ON s.DeptID = d.DeptID;
SELECT * FROM View_StudentBasic;
  -- CÂU 2 Tạo Regular Index cho cột FullName của bảng Student.
CREATE INDEX idx_student_fullname ON Student(FullName);
-- CÂU 3: Viết Stored Procedure GetStudentsIT
DELIMITER $$
CREATE PROCEDURE GetStudentsIT()
BEGIN
SELECT s.StudentID,s.FullName,s.Gender,s.BirthDate,d.DeptName FROM Student s
								JOIN Department d ON s.DeptID = d.DeptID
WHERE d.DeptName = 'Information Technology';
END$$
DELIMITER ;
CALL GetStudentsIT();
-- CÂU 4a Tạo View View_StudentCountByDept hiển thị: DeptName, TotalStudents (số sinh viên mỗi khoa).
CREATE VIEW View_StudentCountByDept AS
SELECT d.DeptName,COUNT(s.StudentID) AS TotalStudents FROM Department d
									JOIN Student s ON d.DeptID = s.DeptID
GROUP BY d.DeptName;
-- CÂU 4b Từ View trên, viết truy vấn hiển thị khoa có nhiều sinh viên nhất.
SELECT * FROM View_StudentCountByDept
ORDER BY TotalStudents DESC
LIMIT 1;
--  CÂU 5a Viết Stored Procedure GetTopScoreStudent
DELIMITER $$
CREATE PROCEDURE GetTopScoreStudent(IN p_CourseID CHAR(6))
BEGIN
SELECT s.StudentID,s.FullName,c.CourseName,e.Score FROM Enrollment e
					JOIN Student s ON e.StudentID = s.StudentID
					JOIN Course c ON e.CourseID = c.CourseID
WHERE e.CourseID = p_CourseID AND e.Score = (SELECT MAX(Score)
											 FROM Enrollment
											 WHERE CourseID = p_CourseID);
END$$
DELIMITER ;
-- CÂU 5b Gọi thủ tục trên để tìm sinh viên có điểm cao nhất môn Database Systems (C00001).
CALL GetTopScoreStudent('C00001');
-- CÂU 6a Nhà trường muốn quản lý việc cập nhật điểm cho môn
--  Database Systems (C00001) theo quy tắc:
-- Chỉ cho phép cập nhật điểm cho sinh viên thuộc khoa IT.
-- Nếu điểm mới > 10 → tự động gán = 10.
-- Việc cập nhật phải thực hiện thông qua Stored Procedure.
-- Dữ liệu cập nhật phải đảm bảo không vi phạm điều kiện của View.
-- Yêu cầu thực hiện: 
-- a) – Tạo VIEW
CREATE VIEW View_IT_Enrollment_DB AS
SELECT e.StudentID,e.CourseID,e.Score FROM Enrollment e
				JOIN Student s ON e.StudentID = s.StudentID
				JOIN Department d ON s.DeptID = d.DeptID
WHERE d.DeptName = 'Information Technology' AND e.CourseID = 'C00001'
WITH CHECK OPTION;
-- CÂU 6b Viết Stored Procedure UpdateScore_IT_DB
DELIMITER $$
CREATE PROCEDURE UpdateScore_IT_DB(IN p_StudentID CHAR(6),INOUT p_NewScore FLOAT)
BEGIN
IF( p_NewScore > 10) THEN
SET p_NewScore = 10;
END IF;
UPDATE View_IT_Enrollment_DB
SET Score = p_NewScore
WHERE StudentID = p_StudentID;
END$$
DELIMITER ;
-- CÂU 6c GỌI THỦ TỤC
SET @newScore = 11;
CALL UpdateScore_IT_DB('S00001', @newScore);
SELECT @newScore AS UpdatedScore;
SELECT * FROM View_IT_Enrollment_DB;