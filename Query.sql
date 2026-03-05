CREATE TABLE Curators(
    Id INT IDENTITY (1,1) PRIMARY KEY NOT NULL,
    Name NVARCHAR(MAX) NOT NULL,
    Surname NVARCHAR(MAX) NOT NULL,
    --та ЧОМУ МАКСС АААААААААА

    CONSTRAINT Curator_Name_Check CHECK(LEN(Name) > 0),
    CONSTRAINT Curator_Surname_Check CHECK(LEN(Surname) > 0)
);

CREATE TABLE Faculties(
    Id INT IDENTITY (1,1) PRIMARY KEY NOT NULL,
    Name NVARCHAR(100) NOT NULL UNIQUE,


    CONSTRAINT Faculty_Name_Check CHECK(LEN(Name) > 0)
);

CREATE TABLE Departments(
    Id INT IDENTITY (1,1) PRIMARY KEY NOT NULL,
    Building INT NOT NULL,
    Financing MONEY NOT NULL DEFAULT 0,
    Name NVARCHAR(100) NOT NULL UNIQUE,
    FacultyId INT NOT NULL,


    CONSTRAINT  Department_Building_CHECK CHECK(Building BETWEEN  1 AND 5),
    CONSTRAINT  Department_Financing_CHECK CHECK(Financing >= 0),
    CONSTRAINT Department_Name_Check CHECK(LEN(Name) > 0),
    CONSTRAINT FK_DepartmentFacultyId
    FOREIGN KEY (FacultyId)
    REFERENCES Faculties(Id)
);

CREATE TABLE Groups(
    Id INT IDENTITY (1,1) PRIMARY KEY NOT NULL,
    Name NVARCHAR(10) NOT NULL UNIQUE,
    Year INT NOT NULL,
    DepartmentId INT NOT NULL,


    CONSTRAINT Group_Name_Check CHECK(LEN(Name) > 0),
    CONSTRAINT Group_Year_Check CHECK(Year BETWEEN 1 AND 5),
    CONSTRAINT FK_GroupDepartmentId
    FOREIGN KEY (DepartmentId)
    REFERENCES Departments(Id)
);

CREATE TABLE Subjects(
    Id INT IDENTITY (1,1) PRIMARY KEY NOT NULL,
    Name NVARCHAR(100) NOT NULL UNIQUE,

    CONSTRAINT Subject_Name_Check CHECK(LEN(Name) > 0)
);

CREATE TABLE Teachers(
    Id INT IDENTITY (1,1) PRIMARY KEY NOT NULL,
    IsProfessor BIT NOT NULL DEFAULT 0,
    Name NVARCHAR(MAX) NOT NULL,
    Salary MONEY NOT NULL,
    Surname NVARCHAR(MAX) NOT NULL,

    CONSTRAINT Teacher_Name_Check CHECK(LEN(Name) > 0),
    CONSTRAINT Teacher_Surname_Check CHECK(LEN(Surname) > 0),
    CONSTRAINT Teacher_Salary_Check CHECK (Salary > 0)
);

CREATE TABLE Students(
    Id INT IDENTITY (1,1) PRIMARY KEY  NOT NULL,
    Name NVARCHAR(MAX) NOT NULL,
    Rating INT NOT NULL,
    Surname NVARCHAR(MAX) NOT NULL,


    CONSTRAINT Student_Rating_Check CHECK(Rating BETWEEN 0 AND 5),
    CONSTRAINT Student_Name_Check CHECK(LEN(Name) > 0),
    CONSTRAINT Student_Surname_Check CHECK(LEN(Surname) > 0)
);

CREATE TABLE Lectures(
    Id INT IDENTITY (1,1) PRIMARY KEY  NOT NULL,
    Date DATE NOT NULL,
    SubjectId INT NOT NULL,
    TeacherId INT NOT NULL,



    CONSTRAINT Lecture_Date_Check CHECK(Date < GETDATE()),

    CONSTRAINT FK_LectureSubject_SubjectId
    FOREIGN KEY (SubjectId)
    REFERENCES Subjects(Id),

    CONSTRAINT FK_LectureTeacher_TeacherId
    FOREIGN KEY (TeacherId)
    REFERENCES Teachers(Id)

);

CREATE TABLE GroupsCurators(
    CuratorId INT NOT NULL,
    GroupId INT NOT NULL,

    PRIMARY KEY (CuratorId,GroupId),

    CONSTRAINT FK_GroupsCurators_CuratorId
    FOREIGN KEY (CuratorId)
    REFERENCES Curators(Id),

    CONSTRAINT FK_GroupsCurators_GroupId
    FOREIGN KEY (GroupId)
    REFERENCES Groups(Id)
);

CREATE TABLE GroupsLectures(
    LectureId INT NOT NULL,
    GroupId INT NOT NULL,

    PRIMARY KEY (LectureId,GroupId),

    CONSTRAINT FK_GroupsLectures_LectureId
    FOREIGN KEY (LectureId)
    REFERENCES Lectures(Id),

    CONSTRAINT FK_GroupsLectures_GroupId
    FOREIGN KEY (GroupId)
    REFERENCES Groups(Id)
);

CREATE TABLE GroupsStudents(
    StudentId INT NOT NULL,
    GroupId INT NOT NULL,

    PRIMARY KEY (StudentId,GroupId),

    CONSTRAINT FK_GroupsStudents_StudentId
    FOREIGN KEY (StudentId)
    REFERENCES Students(Id),

    CONSTRAINT FK_GroupsStudents_GroupId
    FOREIGN KEY (GroupId)
    REFERENCES Groups(Id)
);

-- Факультети
INSERT INTO Faculties (Name) VALUES
('Computer Science'),
('Software Engineering'),
('Mathematics');

-- Кафедри
INSERT INTO Departments (Building, Financing, Name, FacultyId) VALUES
(1, 50000, 'Programming', 1),
(2, 40000, 'Software Development', 2),
(3, 30000, 'Algebra', 3);

-- Групи
INSERT INTO Groups (Name, Year, DepartmentId) VALUES
('CS101', 1, 1),
('CS102', 2, 1),
('SE201', 2, 2),
('MATH101', 1, 3);

-- Куратори
INSERT INTO Curators (Name, Surname) VALUES
('Olga', 'Ivanova'),
('Pavel', 'Petrov');

-- Групи-Куратори
INSERT INTO GroupsCurators (CuratorId, GroupId) VALUES
(1, 1),
(2, 3);

-- Студенти
INSERT INTO Students (Name, Surname, Rating) VALUES
('Alice', 'Smith', 4),
('Bob', 'Johnson', 3),
('Charlie', 'Brown', 5),
('Diana', 'Lee', 2),
('Ethan', 'Clark', 4);

-- Групи-Студенти
INSERT INTO GroupsStudents (StudentId, GroupId) VALUES
(1, 1),
(2, 1),
(3, 2),
(4, 3),
(5, 4);

-- Дисципліни
INSERT INTO Subjects (Name) VALUES
('Databases'),
('Algorithms'),
('Software Engineering'),
('Linear Algebra');

-- Викладачі
INSERT INTO Teachers (IsProfessor, Name, Surname, Salary) VALUES
(1, 'Jack', 'Underhill', 2000),
(0, 'Dave', 'McQueen', 1500),
(1, 'Anna', 'Taylor', 2500);

-- Лекції
INSERT INTO Lectures (Date, SubjectId, TeacherId) VALUES
('2026-03-01', 1, 1),
('2026-03-02', 2, 2),
('2026-03-03', 3, 2),
('2026-03-04', 4, 3);

-- Групи-Лекції
INSERT INTO GroupsLectures (LectureId, GroupId) VALUES
(1, 1),
(2, 1),
(2, 2),
(3, 3),
(4, 4);


SELECT D.Building
FROM Departments AS D
GROUP BY D.Building
HAVING SUM(D.Financing) > 100000;

SELECT G.Name,COUNT(L.Id) AS LectureCount
FROM Groups AS G
INNER JOIN Departments AS D ON D.Id = G.DepartmentId
INNER JOIN GroupsLectures AS GL ON GL.GroupId = G.Id
INNER JOIN Lectures AS L ON L.Id = GL.LectureId
WHERE G.Year = 5 AND D.Name = 'Software Development'
GROUP BY G.Name
HAVING COUNT(L.Id) > 10;

SELECT G.Name, AVG(S.Rating) AS AvgRating
FROM Groups AS G
INNER JOIN GroupsStudents GS on G.Id = GS.GroupId
INNER JOIN Students AS S ON S.Id = GS.StudentId
GROUP BY G.Name
HAVING AVG(S.Rating) > (
    SELECT AVG(S2.Rating)
    FROM Groups AS G2
    INNER JOIN GroupsStudents AS GS2 ON G2.Id = GS2.GroupId
    INNER JOIN Students AS S2 ON S2.Id = GS2.StudentId
    WHERE G2.Name = 'D221'
    );

SELECT T.Surname AS TeacherSurname,T.Name AS TeacherName
FROM Teachers AS T
WHERE T.IsProfessor = 0 AND T.Salary > (
    SELECT AVG(T2.Salary)
    FROM Teachers AS T2
    WHERE T2.IsProfessor = 1
    );

SELECT G.Name AS GroupName
FROM Groups AS G
INNER JOIN GroupsCurators GC on G.Id = GC.GroupId
INNER JOIN Curators C on GC.CuratorId = C.Id
GROUP BY G.Name
HAVING COUNT(C.Id) > 1;

SELECT G.Name AS GroupName,AVG(S.Rating)
FROM Groups AS G
INNER JOIN GroupsStudents GS on G.Id = GS.GroupId
INNER JOIN Students S on GS.StudentId = S.Id
GROUP BY G.Name
HAVING AVG(S.Rating) < (
    SELECT MIN(S.Rating)
    FROM Groups AS G2
    INNER JOIN GroupsStudents GS2 on G2.Id = GS2.GroupId
    INNER JOIN Students S2 on GS2.StudentId = S2.Id
    WHERE G2.Year = 5
    );

SELECT F.Name AS FacultyName
FROM Faculties AS F
INNER JOIN Departments D on F.Id = D.FacultyId
WHERE F.Name <> 'Computer Science'
GROUP BY F.Name
HAVING SUM(D.Financing) > (
    SELECT SUM(D2.Financing)
    FROM Departments AS D2
    INNER JOIN Faculties AS F2 ON F2.Id = D2.FacultyId
    WHERE F2.Name = 'Computer Science'
    );

WITH LectureCounts AS (
    SELECT
        S.Id AS SubjectId,
        S.Name AS SubjectName,
        T.Id AS TeacherId,
        T.Name + ' ' + T.Surname AS TeacherFullName,
        COUNT(L.Id) AS LectureCount
    FROM Subjects AS S
    INNER JOIN Lectures L on S.Id = L.SubjectId
    INNER JOIN Teachers T on L.TeacherId = T.Id
    GROUP BY S.Id, S.Name, T.Id, T.Name, T.Surname
)
SELECT SubjectName, TeacherFullName
FROM LectureCounts AS LC
WHERE LectureCount = (
    SELECT MAX(LectureCount)
    FROM LectureCounts
    WHERE SubjectId = LC.SubjectId
);

WITH SubjectLectureCounts AS (
    SELECT
        S.Id AS SubjectId,
        S.Name AS SubjectName,
        COUNT(L.Id) AS LectureCount
    FROM Subjects AS S
    LEFT JOIN Lectures L ON S.Id = L.SubjectId
    GROUP BY S.Id, S.Name
)
SELECT SubjectName
FROM SubjectLectureCounts
WHERE LectureCount = (
    SELECT MIN(LectureCount)
    FROM SubjectLectureCounts
);

SELECT COUNT(DISTINCT  St.Id),COUNT(DISTINCT Su.Id)
FROM Subjects AS Su
INNER JOIN Lectures L on Su.Id = L.SubjectId
INNER JOIN GroupsLectures GL on L.Id = GL.LectureId
INNER JOIN Groups G on GL.GroupId = G.Id
INNER JOIN GroupsStudents GS on G.Id = GS.GroupId
INNER JOIN Students St on GS.StudentId = St.Id
INNER JOIN Departments D on G.DepartmentId = D.Id
WHERE D.Name = 'Software Development';



