use laba


CREATE TABLE faculty(
    id INT IDENTITY(1,1) PRIMARY KEY,
    faculty_name NVARCHAR(50)
);

CREATE TABLE form(
    id INT IDENTITY(1,1) PRIMARY KEY, 
    form_name NVARCHAR(30)
);

CREATE TABLE stud(
    id INT IDENTITY(1,1) PRIMARY KEY,
    last_name NVARCHAR(30),
    f_name NVARCHAR(30),
    s_name NVARCHAR(30),
    br_date DATE,
    in_date DATE,
    exm INT 
);

CREATE TABLE teach(
    id INT IDENTITY(1,1) PRIMARY KEY,
    last_name NVARCHAR(30),
    f_name NVARCHAR(30),
    s_name NVARCHAR(30),
    br_date DATE,
    start_work_date DATE
);

CREATE TABLE subj(
    id INT IDENTITY(1,1) PRIMARY KEY,
    subj NVARCHAR(100),
    [hours] INT
);

CREATE TABLE [hours](
    id INT IDENTITY(1,1) PRIMARY KEY,
    cours INT,
    faculty_id INT FOREIGN KEY REFERENCES faculty(id),
    form_id INT FOREIGN KEY REFERENCES form(id),   
    all_h INT,
    inclass_h INT
);

CREATE TABLE process(
    stud_id INT FOREIGN KEY REFERENCES stud(id),   
    hours_id INT FOREIGN KEY REFERENCES [hours](id),
    PRIMARY KEY (stud_id, hours_id) 
);

CREATE TABLE work(
    teach_id INT FOREIGN KEY REFERENCES teach(id),
    subj_id INT FOREIGN KEY REFERENCES subj(id),
    hours_id INT FOREIGN KEY REFERENCES [hours](id),
    PRIMARY KEY (teach_id, subj_id, hours_id)
);

-- 1.
SELECT f.faculty_name, AVG(s.exm) AS avg_score
FROM stud s
JOIN process p ON s.id = p.stud_id
JOIN [hours] h ON p.hours_id = h.id
JOIN faculty f ON h.faculty_id = f.id
JOIN form frm ON h.form_id = frm.id
WHERE frm.form_name = 'Заочная'
GROUP BY f.faculty_name;

-- 2.
SELECT f.faculty_name, h.cours, MAX(s.exm) AS max_score
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN process p ON h.id = p.hours_id
JOIN stud s ON p.stud_id = s.id
GROUP BY f.faculty_name, h.cours;

-- 3.
SELECT f.faculty_name, AVG(s.exm) AS total_avg
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN process p ON h.id = p.hours_id
JOIN stud s ON p.stud_id = s.id
GROUP BY f.id, f.faculty_name
HAVING AVG(s.exm) > 7;

-- 4.
SELECT h.cours, f.faculty_name, frm.form_name, AVG(s.exm) AS score
FROM [hours] h
JOIN faculty f ON h.faculty_id = f.id
JOIN form frm ON h.form_id = frm.id
JOIN process p ON h.id = p.hours_id
JOIN stud s ON p.stud_id = s.id
GROUP BY f.faculty_name, h.cours, frm.form_name
HAVING AVG(s.exm) > 7.5;

--5.
SELECT f.faculty_name, h.cours, MIN(s.exm) AS min_grade
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN process p ON h.id = p.hours_id
JOIN stud s ON p.stud_id = s.id
GROUP BY f.faculty_name, h.cours;

--6.
SELECT f.faculty_name, frm.form_name, MIN(s.exm) AS min_exm
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN form frm ON h.form_id = frm.id
JOIN process p ON h.id = p.hours_id
JOIN stud s ON p.stud_id = s.id
GROUP BY f.faculty_name, frm.form_name
HAVING MIN(s.exm) > 6;

-- 7.
SELECT s.s_name, s.f_name, (h.all_h - h.inclass_h) AS self_study_hours
FROM stud s
JOIN process p ON s.id = p.stud_id
JOIN [hours] h ON p.hours_id = h.id
JOIN faculty f ON h.faculty_id = f.id
JOIN form frm ON h.form_id = frm.id
WHERE f.faculty_name = 'ФПК' AND h.cours = 3 AND frm.form_name = 'Заочная';

-- 8.
SELECT f.faculty_name, h.cours, frm.form_name, (h.all_h - h.inclass_h) AS diff
FROM [hours] h
JOIN faculty f ON h.faculty_id = f.id
JOIN form frm ON h.form_id = frm.id
WHERE (h.all_h - h.inclass_h) > 150;

-- 9.
SELECT t.s_name, t.f_name, COUNT(w.subj_id) AS count_subj
FROM teach t
LEFT JOIN work w ON t.id = w.teach_id
GROUP BY t.id, t.s_name, t.f_name;

-- 10.
SELECT f.faculty_name, COUNT(DISTINCT w.teach_id) AS staff_count
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN work w ON h.id = w.hours_id
GROUP BY f.id, f.faculty_name;

-- 11.
SELECT sj.subj, MAX(h.all_h) AS max_hours
FROM subj sj
JOIN work w ON sj.id = w.subj_id
JOIN [hours] h ON w.hours_id = h.id
GROUP BY sj.subj;

-- 12.
SELECT t.s_name, t.f_name, COUNT(DISTINCT w.subj_id) AS qty
FROM teach t
JOIN work w ON t.id = w.teach_id
GROUP BY t.id, t.s_name, t.f_name
HAVING COUNT(DISTINCT w.subj_id) > 1;

-- 13.
SELECT f.faculty_name, h.cours, SUM(sj.hours) AS total_subject_hours
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN work w ON h.id = w.hours_id
JOIN subj sj ON w.subj_id = sj.id
GROUP BY f.faculty_name, h.cours;

-- 14.
SELECT f.faculty_name, h.cours, COUNT(DISTINCT w.subj_id) AS items
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN work w ON h.id = w.hours_id
WHERE h.cours = 2
GROUP BY f.faculty_name, h.cours
ORDER BY f.faculty_name DESC, h.cours ASC;

-- 15.
SELECT f.faculty_name, COUNT(DISTINCT w.subj_id) AS foreign_subj_count
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN work w ON h.id = w.hours_id
JOIN teach t ON w.teach_id = t.id
WHERE ISNULL(t.last_name, '') = ''
GROUP BY f.faculty_name;


--join

-- 1. Информация о студентах заочной формы обучения младше 37 лет.
SELECT s.s_name, s.f_name, f.faculty_name, h.cours
FROM stud s
INNER JOIN process p ON s.id = p.stud_id
INNER JOIN [hours] h ON p.hours_id = h.id
INNER JOIN faculty f ON h.faculty_id = f.id
INNER JOIN form frm ON h.form_id = frm.id
WHERE frm.form_name = 'Заочная' 
  AND (DATEDIFF(YEAR, s.br_date, GETDATE()) < 37);

-- 2. Количество студентов на каждом факультете.
SELECT f.faculty_name, COUNT(p.stud_id) AS total_students
FROM faculty f
LEFT JOIN [hours] h ON f.id = h.faculty_id
LEFT JOIN process p ON h.id = p.hours_id
GROUP BY f.id, f.faculty_name;

-- 3. Количество студентов на каждой форме обучения.
SELECT frm.form_name, COUNT(p.stud_id) AS count_st
FROM form frm
JOIN [hours] h ON frm.id = h.form_id
JOIN process p ON h.id = p.hours_id
GROUP BY frm.form_name;

-- 4. Средний возраст студентов для каждого факультета на конец года.
SELECT f.faculty_name, AVG(DATEDIFF(YEAR, s.br_date, GETDATE())) AS avg_age
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN process p ON h.id = p.hours_id
JOIN stud s ON p.stud_id = s.id
GROUP BY f.faculty_name;

-- 5. Найти всех студентов-иностранцев (без отчества) и вывести сведения о них.
SELECT s.f_name, s.s_name, s.in_date, f.faculty_name, h.cours, frm.form_name
FROM stud s
JOIN process p ON s.id = p.stud_id
JOIN [hours] h ON p.hours_id = h.id
JOIN faculty f ON h.faculty_id = f.id
JOIN form frm ON h.form_id = frm.id
WHERE ISNULL(s.last_name, '') = '';

-- 6. Определить, на какой факультет поступило наибольшее количество человек в 2015 году.
SELECT TOP 1 f.faculty_name, COUNT(s.id) AS enrolled
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN process p ON h.id = p.hours_id
JOIN stud s ON p.stud_id = s.id
WHERE YEAR(s.in_date) = 2015
GROUP BY f.faculty_name
ORDER BY enrolled DESC;

-- 7. Число студентов, поступивших на каждый факультет и форму обучения в 2014 году.
SELECT f.faculty_name, frm.form_name, COUNT(s.id) AS cnt
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN form frm ON h.form_id = frm.id
JOIN process p ON h.id = p.hours_id
JOIN stud s ON p.stud_id = s.id
WHERE YEAR(s.in_date) = 2014
GROUP BY f.faculty_name, frm.form_name;

-- 8. Вывести список всех факультетов, на которых доступна заочная форма обучения.
SELECT DISTINCT f.faculty_name
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN form frm ON h.form_id = frm.id
WHERE frm.form_name = 'Заочная';

-- 9. Список факультетов с указанием форм обучения и номеров курсов.
SELECT f.faculty_name, frm.form_name, h.cours
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN form frm ON h.form_id = frm.id;

-- 10. Список факультетов с числом студентов на каждой форме обучения.
SELECT f.faculty_name, frm.form_name, COUNT(p.stud_id) AS students
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN form frm ON h.form_id = frm.id
JOIN process p ON h.id = p.hours_id
GROUP BY f.faculty_name, frm.form_name;

-- 11. Число всех студентов первого и третьего курсов для всех факультетов и форм.
SELECT f.faculty_name, frm.form_name, h.cours, COUNT(p.stud_id) AS student_count
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN form frm ON h.form_id = frm.id
JOIN process p ON h.id = p.hours_id
WHERE h.cours IN (1, 3)
GROUP BY f.faculty_name, frm.form_name, h.cours;

-- 12. Для всех факультетов и курсов найти число иностранцев, которое на них учится.
SELECT f.faculty_name, h.cours, COUNT(s.id) AS foreigners
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN process p ON h.id = p.hours_id
JOIN stud s ON p.stud_id = s.id
WHERE ISNULL(s.last_name, '') = ''
GROUP BY f.faculty_name, h.cours;

-- 13. Для каждого курса и факультета найти количество студентов, средний балл которых больше 7.5.
SELECT f.faculty_name, h.cours, COUNT(s.id) AS high_score_students
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN process p ON h.id = p.hours_id
JOIN stud s ON p.stud_id = s.id
WHERE s.exm > 7.5
GROUP BY f.faculty_name, h.cours;

-- 14. Список всех факультетов и форм с указанием числа студентов старше 45.
SELECT f.faculty_name, frm.form_name, COUNT(s.id) AS senior_students
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN form frm ON h.form_id = frm.id
JOIN process p ON h.id = p.hours_id
JOIN stud s ON p.stud_id = s.id
WHERE DATEDIFF(YEAR, s.br_date, GETDATE()) > 45
GROUP BY f.faculty_name, frm.form_name;

-- 15. Инфо для каждого факультета, формы и курса о количестве студентов младше 27.
SELECT f.faculty_name, frm.form_name, h.cours, COUNT(s.id) AS young_students
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN form frm ON h.form_id = frm.id
JOIN process p ON h.id = p.hours_id
JOIN stud s ON p.stud_id = s.id
WHERE DATEDIFF(YEAR, s.br_date, GETDATE()) < 27
GROUP BY f.faculty_name, frm.form_name, h.cours;

-- 16. Определить, сколько студентов с фамилиями на 'С' на каждом факультете.
SELECT f.faculty_name, COUNT(s.id) AS 'S_Family_Count'
FROM faculty f
JOIN [hours] h ON f.id = h.faculty_id
JOIN process p ON h.id = p.hours_id
JOIN stud s ON p.stud_id = s.id
WHERE s.s_name LIKE 'С%'
GROUP BY f.faculty_name;

--podzaprossy

-- 1. Вывести список студентов, средняя оценка которых на 20% меньше максимальной по университету.
SELECT s_name, f_name, exm FROM stud
WHERE exm <= (SELECT MAX(exm) * 0.8 FROM stud);

-- 2. Вывести список студентов, средняя оценка которых равна максимальной по университету.
SELECT s_name, f_name, exm FROM stud
WHERE exm = (SELECT MAX(exm) FROM stud);

-- 3. Вывести список фамилий студентов, которые учатся на самом многочисленном факультете.
SELECT s_name FROM stud WHERE id IN (
    SELECT stud_id FROM process WHERE hours_id IN (
        SELECT id FROM [hours] WHERE faculty_id = (
            SELECT TOP 1 faculty_id FROM [hours] h
            JOIN process p ON h.id = p.hours_id
            GROUP BY faculty_id ORDER BY COUNT(stud_id) DESC
        )
    )
);

-- 4. Список студентов для формы, курса и факультета, где число иностранцев равно 0.
SELECT s.s_name, s.f_name FROM stud s
JOIN process p ON s.id = p.stud_id
WHERE p.hours_id NOT IN (
    SELECT h2.id FROM [hours] h2
    JOIN process p2 ON h2.id = p2.hours_id
    JOIN stud s2 ON p2.stud_id = s2.id
    WHERE ISNULL(s2.last_name, '') = ''
);

-- 5. Определить всех сокурсников студента Ботяновского.
SELECT s_name, f_name FROM stud s
JOIN process p ON s.id = p.stud_id
WHERE p.hours_id IN (
    SELECT p2.hours_id FROM process p2
    JOIN stud s2 ON p2.stud_id = s2.id
    WHERE s2.s_name = 'Ботяновский'
) AND s.s_name <> 'Ботяновский';

-- 6. Найти студентов, которые учатся на тех же курсах, что Зингель и Зайцева.
SELECT DISTINCT s.s_name, s.f_name FROM stud s
JOIN process p ON s.id = p.stud_id
JOIN [hours] h ON p.hours_id = h.id
WHERE h.cours IN (
    SELECT h1.cours FROM [hours] h1 
    JOIN process p1 ON h1.id = p1.hours_id 
    JOIN stud s1 ON p1.stud_id = s1.id 
    WHERE s1.s_name IN ('Зингель', 'Зайцева')
) AND s.s_name NOT IN ('Зингель', 'Зайцева');

-- 7. Список студентов, обучающихся там, где учится более одного иностранца.
SELECT s.s_name, s.f_name, f.faculty_name
FROM stud s
JOIN process p ON s.id = p.stud_id
JOIN [hours] h ON p.hours_id = h.id
JOIN faculty f ON h.faculty_id = f.id
WHERE (SELECT COUNT(*) FROM stud s2 
       JOIN process p2 ON s2.id = p2.stud_id 
       WHERE p2.hours_id = p.hours_id AND ISNULL(s2.last_name, '') = '') > 1;

-- 8. Вывести список иностранцев с указанием общего числа студентов на их потоке.
SELECT s.s_name, s.f_name, 
       (SELECT COUNT(*) FROM process p2 WHERE p2.hours_id = p.hours_id) AS total_on_stream
FROM stud s
JOIN process p ON s.id = p.stud_id
WHERE ISNULL(s.last_name, '') = '';

--procedure

-- 1. Создать процедуру для подсчета студентов на факультете и форме обучения.
GO
CREATE OR ALTER PROCEDURE GetStudentCount 
    @facName NVARCHAR(50), 
    @frmName NVARCHAR(30)
AS
BEGIN
    SELECT f.faculty_name, frm.form_name, COUNT(p.stud_id) as cnt
    FROM faculty f
    JOIN [hours] h ON f.id = h.faculty_id
    JOIN form frm ON h.form_id = frm.id
    JOIN process p ON h.id = p.hours_id
    WHERE f.faculty_name = @facName AND frm.form_name = @frmName
    GROUP BY f.faculty_name, frm.form_name;
END;
GO

-- 2. Создать процедуру для подсчета числа предметов на факультетах и числа одинаковых предметов.
GO
CREATE OR ALTER PROCEDURE CalculateSubjects
AS
BEGIN
    DECLARE @fpk INT, @fpm INT, @total INT, @shared INT;
    SELECT @fpk = COUNT(DISTINCT w.subj_id) FROM work w JOIN [hours] h ON w.hours_id = h.id JOIN faculty f ON h.faculty_id = f.id WHERE f.faculty_name = 'ФПК';
    SELECT @fpm = COUNT(DISTINCT w.subj_id) FROM work w JOIN [hours] h ON w.hours_id = h.id JOIN faculty f ON h.faculty_id = f.id WHERE f.faculty_name = 'ФПМ';
    SELECT @total = COUNT(DISTINCT id) FROM subj;
    SELECT @shared = COUNT(DISTINCT w1.subj_id)
    FROM work w1 JOIN [hours] h1 ON w1.hours_id = h1.id JOIN faculty f1 ON h1.faculty_id = f1.id
    JOIN work w2 ON w1.subj_id = w2.subj_id JOIN [hours] h2 ON w2.hours_id = h2.id JOIN faculty f2 ON h2.faculty_id = f2.id
    WHERE f1.faculty_name = 'ФПК' AND f2.faculty_name = 'ФПМ';
    PRINT 'Для ФПК читается ' + CAST(@fpk AS VARCHAR) + ' предметов, для ФПМ читается ' + CAST(@fpm AS VARCHAR) + 
          ' предметов, всего ' + CAST(@total AS VARCHAR) + ' предметов (' + CAST(@shared AS VARCHAR) + ' из которых идентичны)';
END;
GO

-- 3. Создать процедуру добавления студента на первый курс.
GO
CREATE OR ALTER PROCEDURE AddNewStudent
    @fName NVARCHAR(30), @sName NVARCHAR(30), @lName NVARCHAR(30),
    @bDate DATE, @iDate DATE, @facName NVARCHAR(50), @frmName NVARCHAR(30)
AS
BEGIN
    DECLARE @hId INT;
    SELECT @hId = h.id FROM [hours] h 
    JOIN faculty f ON h.faculty_id = f.id 
    JOIN form frm ON h.form_id = frm.id
    WHERE f.faculty_name = @facName AND frm.form_name = @frmName AND h.cours = 1;
    IF @hId IS NULL
        THROW 50001, 'Ошибка: Комбинация факультета и формы не найдена!', 1;
    ELSE
    BEGIN
        INSERT INTO stud (f_name, s_name, last_name, br_date, in_date, exm)
        VALUES (@fName, @sName, @lName, @bDate, @iDate, 0);
        INSERT INTO process (stud_id, hours_id) VALUES (SCOPE_IDENTITY(), @hId);
    END
END;
GO

--function

-- 1. Создать скалярную функцию: возвращает "иностранец" или "гражданин".
GO
CREATE OR ALTER FUNCTION GetCitizenship(@lName NVARCHAR(30))
RETURNS NVARCHAR(20)
AS
BEGIN
    RETURN CASE WHEN @lName IS NULL OR @lName = '' THEN 'Иностранец' ELSE 'Гражданин' END;
END;
GO

-- 2. Создать функцию, выводящую нагрузку (сумму часов) для каждого преподавателя.
GO
CREATE OR ALTER FUNCTION GetTeacherLoad()
RETURNS TABLE
AS
RETURN (
    SELECT t.s_name, t.f_name, SUM(sj.hours) as total_h
    FROM teach t
    JOIN work w ON t.id = w.teach_id
    JOIN subj sj ON w.subj_id = sj.id
    GROUP BY t.id, t.s_name, t.f_name
);
GO

--view

-- 1. Создать представления: ФПК, Часы заочников, Отличники, Слабоуспевающие.
GO
CREATE VIEW V_FPK_Students AS
SELECT s.s_name + ' ' + s.f_name AS FullName, h.cours, frm.form_name
FROM stud s JOIN process p ON s.id = p.stud_id JOIN [hours] h ON p.hours_id = h.id
JOIN faculty f ON h.faculty_id = f.id JOIN form frm ON h.form_id = frm.id
WHERE f.faculty_name = 'ФПК';
GO

CREATE VIEW V_ZaochnoHours AS
SELECT f.faculty_name, h.cours, SUM(h.all_h) as total_all_hours
FROM faculty f JOIN [hours] h ON f.id = h.faculty_id JOIN form frm ON h.form_id = frm.id
WHERE frm.form_name = 'Заочная' GROUP BY f.faculty_name, h.cours;
GO

CREATE VIEW V_TopStudents AS
SELECT f.faculty_name, h.cours, frm.form_name, COUNT(s.id) as excellence_count
FROM stud s JOIN process p ON s.id = p.stud_id JOIN [hours] h ON p.hours_id = h.id
JOIN faculty f ON h.faculty_id = f.id JOIN form frm ON h.form_id = frm.id
WHERE s.exm > 8 GROUP BY f.faculty_name, h.cours, frm.form_name;
GO

CREATE VIEW V_WeakStudents AS
SELECT s.s_name, s.f_name, s.exm FROM stud s WHERE s.exm < 6;
GO

-- 2. Определить тип представлений (модифицирующие или только чтение) и почему.
/* Ответ: Данные представления являются "Только для чтения", так как используют JOIN, GROUP BY и агрегатные функции. */

--union

-- 1. Вывести список преподавателей с указанием надбавки за часы.
SELECT s_name, f_name, '20%' as bonus FROM teach t JOIN work w ON t.id = w.teach_id JOIN subj s ON w.subj_id = s.id GROUP BY t.id, s_name, f_name HAVING SUM(s.hours) > 450
UNION
SELECT s_name, f_name, '10%' FROM teach t JOIN work w ON t.id = w.teach_id JOIN subj s ON w.subj_id = s.id GROUP BY t.id, s_name, f_name HAVING SUM(s.hours) BETWEEN 301 AND 450
UNION
SELECT s_name, f_name, '0%' FROM teach t JOIN work w ON t.id = w.teach_id JOIN subj s ON w.subj_id = s.id GROUP BY t.id, s_name, f_name HAVING SUM(s.hours) <= 300;

-- 2. Список фамилий студентов и преподавателей с указанием гражданства.
SELECT s_name, 'РБ' as Country FROM stud WHERE ISNULL(last_name, '') <> ''
UNION
SELECT s_name, 'Иностранное' FROM stud WHERE ISNULL(last_name, '') = ''
UNION
SELECT s_name, 'РБ' FROM teach WHERE ISNULL(last_name, '') <> ''
UNION
SELECT s_name, 'Иностранное' FROM teach WHERE ISNULL(last_name, '') = '';

-- 3. Список преподавателей, работающих и на ФПК, и на ФПМ.
SELECT t.s_name FROM teach t JOIN work w ON t.id = w.teach_id JOIN [hours] h ON w.hours_id = h.id JOIN faculty f ON h.faculty_id = f.id WHERE f.faculty_name = 'ФПК'
INTERSECT
SELECT t.s_name FROM teach t JOIN work w ON t.id = w.teach_id JOIN [hours] h ON w.hours_id = h.id JOIN faculty f ON h.faculty_id = f.id WHERE f.faculty_name = 'ФПМ';

-- 4. Список преподавателей ФПК, которые не работают на ФПМ.
SELECT t.s_name FROM teach t JOIN work w ON t.id = w.teach_id JOIN [hours] h ON w.hours_id = h.id JOIN faculty f ON h.faculty_id = f.id WHERE f.faculty_name = 'ФПК'
EXCEPT
SELECT t.s_name FROM teach t JOIN work w ON t.id = w.teach_id JOIN [hours] h ON w.hours_id = h.id JOIN faculty f ON h.faculty_id = f.id WHERE f.faculty_name = 'ФПМ';

-- 5. Запрос, который вернет количество студентов, преподавателей и всего человек.
SELECT 'Студентов' as Category, COUNT(*) as Total FROM stud
UNION ALL
SELECT 'Преподавателей', COUNT(*) FROM teach
UNION ALL
SELECT 'Всего человек', (SELECT COUNT(*) FROM stud) + (SELECT COUNT(*) FROM teach);
