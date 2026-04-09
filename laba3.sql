USE laba3

DROP TABLE IF EXISTS work;
DROP TABLE IF EXISTS process;
DROP TABLE IF EXISTS [hours];
DROP TABLE IF EXISTS subj;
DROP TABLE IF EXISTS teach;
DROP TABLE IF EXISTS stud;
DROP TABLE IF EXISTS form;
DROP TABLE IF EXISTS faculty;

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

--1
SELECT f.faculty_name,AVG(CAST(s.exm AS FLOAT)) AS AvgeExam
FROM stud s
JOIN (
    SELECT p.stud_id, h.faculty_id
    FROM process p
    JOIN [hours] h ON p.hours_id = h.id
    JOIN form fm ON h.form_id = fm.id
    WHERE fm.form_name = 'заочная'
) AS t ON s.id = t.stud_id
JOIN faculty f ON t.faculty_id = f.id
GROUP BY f.faculty_name;

--2
SELECT f.faculty_name AS Факультет,h.cours AS Курс,MAX(s.exm) AS Макс_средний_балл
FROM stud s, process p, [hours] h, faculty f
WHERE s.id = p.stud_id AND p.hours_id = h.id AND h.faculty_id = f.id         
GROUP BY f.faculty_name, h.cours
ORDER BY f.faculty_name, h.cours;

--3
SELECT f.faculty_name AS Факультет,AVG(CAST(s.exm AS FLOAT)) AS Общий_средний_балл
FROM stud s, process p, [hours] h, faculty f
WHERE s.id = p.stud_id AND p.hours_id = h.id AND h.faculty_id = f.id         
GROUP BY f.faculty_name
HAVING AVG(CAST(s.exm AS FLOAT)) > 7;  

--4
SELECT h.cours AS Курс,f.faculty_name AS Факультет,fm.form_name AS Форма_обучения,AVG(CAST(s.exm AS FLOAT)) AS Средний_балл
FROM stud s, process p, [hours] h, faculty f, form fm
WHERE s.id = p.stud_id              -- Связь студента с процессом
    AND p.hours_id = h.id         -- Связь процесса с часами
    AND h.faculty_id = f.id       -- Связь часов с факультетом
    AND h.form_id = fm.id         -- Связь часов с формой обучения
GROUP BY h.cours, f.faculty_name, fm.form_name
HAVING AVG(CAST(s.exm AS FLOAT)) > 7.5;

--5
SELECT f.faculty_name AS Факультет,h.cours AS Курс,MIN(s.exm) AS Мин_средний_балл
FROM stud s, process p, [hours] h, faculty f
WHERE s.id = p.stud_id AND p.hours_id = h.id AND h.faculty_id = f.id         
GROUP BY f.faculty_name, h.cours
ORDER BY f.faculty_name, h.cours;

--6
SELECT f.faculty_name AS Факультет, fm.form_name AS Форма_обучения, MIN(s.exm) AS Мин_средний_балл
FROM stud s, process p, [hours] h, faculty f, form fm
WHERE s.id = p.stud_id AND p.hours_id = h.id AND h.faculty_id = f.id AND h.form_id = fm.id
GROUP BY f.faculty_name, fm.form_name
HAVING MIN(s.exm) > 6
ORDER BY f.faculty_name, fm.form_name;

--7

SELECT 
    (h.all_h - h.inclass_h) AS Самостоятельная_подготовка_часов
FROM [hours] h, faculty f, form fm
WHERE h.faculty_id = f.id AND h.form_id = fm.id AND f.faculty_name = N'ФПК' AND h.cours = 3 AND fm.form_name = N'Заочная';

--8
SELECT f.faculty_name AS Факультет,h.cours AS Курс,fm.form_name AS Форма_обучения,(h.all_h - h.inclass_h) AS Самостоятельные_часы
FROM [hours] h,faculty f,form fm
WHERE h.faculty_id = f.id AND h.form_id = fm.id AND (h.all_h - h.inclass_h) = 150
ORDER BY f.faculty_name, h.cours, fm.form_name;

--9
SELECT t.last_name AS Фамилия,t.f_name AS Имя,t.s_name AS Отчество,COUNT(w.subj_id) AS Количество_предметов
FROM teach t,work w
WHERE t.id = w.teach_id
GROUP BY t.id, t.last_name, t.f_name, t.s_name
ORDER BY Количество_предметов DESC, t.last_name;

--10
SELECT f.faculty_name AS Факультет,COUNT(DISTINCT w.teach_id) AS Количество_преподавателей
FROM faculty f, [hours] h, work w
WHERE f.id = h.faculty_id AND h.id = w.hours_id   
GROUP BY f.faculty_name;

--11
SELECT s.subj AS Предмет,MAX(s.[hours]) AS Максимальное_количество_часов
FROM subj s
GROUP BY s.subj
ORDER BY s.subj;

--12
SELECT t.last_name AS Фамилия, t.f_name AS Имя
FROM teach t,work w
WHERE t.id = w.teach_id          
GROUP BY t.id, t.last_name, t.f_name 
HAVING COUNT(DISTINCT w.subj_id) > 1;

--13
SELECT f.faculty_name AS Факультет, h.cours AS Курс, SUM(h.all_h) AS Всего_часов
FROM faculty f, [hours] h
WHERE f.id = h.faculty_id  
GROUP BY f.faculty_name,h.cours;   

--14
SELECT f.faculty_name AS Факультет,COUNT(DISTINCT w.subj_id) AS Количество_предметов
FROM faculty f
    INNER JOIN [hours] h ON f.id = h.faculty_id 
    INNER JOIN work w ON h.id = w.hours_id 
    INNER JOIN teach t ON w.teach_id = t.id
WHERE (t.s_name IS NULL OR t.s_name = '')
GROUP BY f.faculty_name
ORDER BY f.faculty_name;

--15
SELECT f.faculty_name AS Факультет, COUNT(DISTINCT w.subj_id) AS Количество_предметов
FROM faculty f,[hours] h,work w,teach t
WHERE f.id = h.faculty_id AND h.id = w.hours_id AND w.teach_id = t.id AND (t.s_name IS NULL OR t.s_name = '') 
GROUP BY f.faculty_name;  

--join
--1
SELECT faculty.faculty_name, [hours].cours FROM [hours]
	JOIN faculty ON faculty.id = [hours].faculty_id
	JOIN process ON process.hours_id = [hours].id
	JOIN stud ON stud.id = process.stud_id
	WHERE DATEDIFF(DAY, stud.br_date, GETDATE()) <= 37 * 365.25
	GROUP BY faculty.faculty_name, [hours].cours

--2
SELECT faculty.faculty_name, COUNT(stud.id) from process
	JOIN stud ON stud.id = process.stud_id
	JOIN [hours] ON [hours].id = process.hours_id
	JOIN faculty ON faculty.id = [hours].faculty_id
	GROUP BY faculty.faculty_name

--3
SELECT form.form_name, COUNT(stud.id) from process
	JOIN stud ON stud.id = process.stud_id
	JOIN [hours] ON [hours].id = process.hours_id
	JOIN form ON form.id = [hours].form_id
	GROUP BY form.form_name

--4
SELECT faculty.faculty_name, AVG(DATEDIFF(DAY, stud.br_date, DATEFROMPARTS(YEAR(GETDATE()), 12, 31)) / 365.25) from process
	JOIN stud ON stud.id = process.stud_id
	JOIN [hours] ON [hours].id = process.hours_id
	JOIN faculty ON faculty.id = [hours].faculty_id
	GROUP BY faculty.faculty_name

--5
SELECT stud.in_date, faculty.faculty_name, [hours].cours, form.form_name FROM [hours]
	JOIN form ON form.id = [hours].form_id
	JOIN faculty ON faculty.id = [hours].faculty_id
	JOIN process ON process.hours_id = [hours].id
	JOIN stud ON stud.id = process.stud_id
	WHERE stud.s_name IS NULL

--6
SELECT TOP (1) faculty.faculty_name, COUNT(stud.id) AS students FROM [hours]
	JOIN faculty ON faculty.id = [hours].faculty_id
	JOIN process ON process.hours_id = [hours].id
	JOIN stud ON stud.id = process.stud_id
	WHERE YEAR(stud.in_date) = 2015
	GROUP BY faculty.faculty_name
	ORDER BY students DESC

--7
SELECT faculty.faculty_name, form.form_name, COUNT(stud.id) FROM [hours]
	JOIN form ON form.id = [hours].form_id
	JOIN faculty ON faculty.id = [hours].faculty_id
	JOIN process ON process.hours_id = [hours].id
	JOIN stud ON stud.id = process.stud_id
	WHERE YEAR(stud.in_date) = 2014
	GROUP BY faculty.faculty_name, form.form_name

--8
SELECT faculty.faculty_name FROM [hours]
	JOIN form ON form.id = [hours].form_id
	JOIN faculty ON faculty.id = [hours].faculty_id
	WHERE form.form_name = 'Заочная'
	GROUP BY faculty.faculty_name

--9
SELECT faculty.faculty_name, form.form_name, [hours].cours FROM [hours]
	JOIN form ON form.id = [hours].form_id
	JOIN faculty ON faculty.id = [hours].faculty_id
	GROUP BY faculty.faculty_name, form.form_name, [hours].cours
	
--10
SELECT faculty.faculty_name, form.form_name, COUNT(stud.id) FROM [hours]
	JOIN form ON form.id = [hours].form_id
	JOIN faculty ON faculty.id = [hours].faculty_id
	JOIN process ON process.hours_id = [hours].id
	JOIN stud ON stud.id = process.stud_id
	GROUP BY faculty.faculty_name, form.form_name

--11
SELECT COUNT(stud.id), faculty.faculty_name, form.form_name, [hours].cours FROM [hours]
	JOIN form ON form.id = [hours].form_id
	JOIN faculty ON faculty.id = [hours].faculty_id
	JOIN process ON process.hours_id = [hours].id
	JOIN stud ON stud.id = process.stud_id
	WHERE [hours].cours = 1 OR [hours].cours = 3
	GROUP BY faculty.faculty_name, form.form_name, [hours].cours

--12
SELECT COUNT(stud.id), faculty.faculty_name, [hours].cours FROM [hours]
	JOIN faculty ON faculty.id = [hours].faculty_id
	JOIN process ON process.hours_id = [hours].id
	JOIN stud ON stud.id = process.stud_id
	WHERE stud.s_name IS NULL
	GROUP BY faculty.faculty_name, [hours].cours

--13
SELECT COUNT(stud.id), faculty.faculty_name, [hours].cours FROM [hours]
	JOIN faculty ON faculty.id = [hours].faculty_id
	JOIN process ON process.hours_id = [hours].id
	JOIN stud ON stud.id = process.stud_id
	WHERE stud.exm >= 7.5
	GROUP BY faculty.faculty_name, [hours].cours

--14
SELECT faculty.faculty_name, form.form_name, COUNT(stud.id) FROM [hours]
	JOIN form ON form.id = [hours].form_id
	JOIN faculty ON faculty.id = [hours].faculty_id
	JOIN process ON process.hours_id = [hours].id
	JOIN stud ON stud.id = process.stud_id
	WHERE DATEDIFF(DAY, stud.br_date, GETDATE()) >= 45 * 365.25
	GROUP BY faculty.faculty_name, form.form_name

--15
SELECT faculty.faculty_name, form.form_name, [hours].cours, COUNT(stud.id) FROM [hours]
	JOIN form ON form.id = [hours].form_id
	JOIN faculty ON faculty.id = [hours].faculty_id
	JOIN process ON process.hours_id = [hours].id
	JOIN stud ON stud.id = process.stud_id
	WHERE DATEDIFF(DAY, stud.br_date, GETDATE()) <= 27 * 365.25
	GROUP BY faculty.faculty_name, form.form_name, [hours].cours

--16
SELECT faculty.faculty_name, COUNT(stud.id) FROM [hours]
	JOIN faculty ON faculty.id = [hours].faculty_id
	JOIN process ON process.hours_id = [hours].id
	JOIN stud ON stud.id = process.stud_id
	WHERE stud.last_name LIKE 'С%'
	GROUP BY faculty.faculty_name, stud.last_name

--подзапоссы
--1
SELECT last_name, f_name, s_name, exm
FROM stud
WHERE exm >= (SELECT MAX(exm) * 0.8 FROM stud);

--2
SELECT last_name, f_name, s_name, exm
FROM stud
WHERE exm = (SELECT MAX(exm) FROM stud);

--3
SELECT s.last_name,
FROM stud s
JOIN process p ON s.id = p.stud_id
JOIN [hours] h ON p.hours_id = h.id
JOIN faculty f ON h.faculty_id = f.id
WHERE f.id = ( SELECT TOP 1 faculty_id FROM [hours] h
JOIN process p ON h.id = p.hours_id GROUP BY faculty_id ORDER BY COUNT(DISTINCT p.stud_id) DESC
);

--4
SELECT DISTINCT s.last_name, s.f_name, s.s_name, f.faculty_name, fo.form_name, h.cours
FROM stud s
JOIN process p ON s.id = p.stud_id
JOIN [hours] h ON p.hours_id = h.id
JOIN faculty f ON h.faculty_id = f.id
JOIN form fo ON h.form_id = fo.id
-- Соединяем с подзапросом, который фильтрует группы без пустых отчеств
INNER JOIN (
    SELECT h2.faculty_id, h2.form_id, h2.cours
    FROM stud s2
    JOIN process p2 ON s2.id = p2.stud_id
    JOIN [hours] h2 ON p2.hours_id = h2.id
    GROUP BY h2.faculty_id, h2.form_id, h2.cours
    HAVING COUNT(CASE WHEN s2.s_name IS NULL OR s2.s_name = '' THEN 1 END) = 0
) AS ValidGroups ON h.faculty_id = ValidGroups.faculty_id AND h.form_id = ValidGroups.form_id AND h.cours = ValidGroups.cours;

--5
SELECT DISTINCT s.last_name, s.f_name, s.s_name, f.faculty_name, fo.form_name, h.cours
FROM stud s
JOIN process p ON s.id = p.stud_id
JOIN [hours] h ON p.hours_id = h.id
JOIN faculty f ON h.faculty_id = f.id
JOIN form fo ON h.form_id = fo.id
WHERE h.cours IN (
    SELECT h2.cours 
    FROM [hours] h2
    JOIN process p2 ON h2.id = p2.hours_id
    JOIN stud s2 ON p2.stud_id = s2.id
    WHERE s2.last_name = N'Ботяновский'
)
AND s.last_name <> N'Ботяновский'
ORDER BY h.cours, s.last_name;

--6
SELECT DISTINCT s.last_name, s.f_name, s.s_name, f.faculty_name, fo.form_name, h.cours
FROM stud s
JOIN process p ON s.id = p.stud_id
JOIN [hours] h ON p.hours_id = h.id
JOIN faculty f ON h.faculty_id = f.id
JOIN form fo ON h.form_id = fo.id
WHERE h.cours IN (
    SELECT h2.cours 
    FROM [hours] h2
    JOIN process p2 ON h2.id = p2.hours_id
    JOIN stud s2 ON p2.stud_id = s2.id
    WHERE s2.last_name IN (N'Зингель', N'Зайцева')
)
AND s.last_name NOT IN (N'Зингель', N'Зайцева')
ORDER BY h.cours, s.last_name;

--7
SELECT last_name, f_name, faculty_name, cours
FROM stud
JOIN process ON stud.id = process.stud_id
JOIN [hours] ON process.hours_id = [hours].id
JOIN faculty ON [hours].faculty_id = faculty.id
WHERE (s_name IS NULL OR s_name = '') 
  AND hours_id IN (
      SELECT hours_id 
      FROM stud 
      JOIN process ON stud.id = process.stud_id
      WHERE s_name IS NULL OR s_name = ''
      GROUP BY hours_id
      HAVING COUNT(*) > 1
  );

--8
SELECT s.last_name, s.f_name, f.faculty_name, h.cours, t.total_count FROM stud s
JOIN process p ON s.id = p.stud_id
JOIN [hours] h ON p.hours_id = h.id
JOIN faculty f ON h.faculty_id = f.id
JOIN (
    SELECT h2.faculty_id, h2.cours, COUNT(DISTINCT p2.stud_id) total_count FROM process p2
    JOIN [hours] h2 ON p2.hours_id = h2.id
    GROUP BY h2.faculty_id, h2.cours
) t ON h.faculty_id = t.faculty_id AND h.cours = t.cours
WHERE s.s_name IS NULL OR s.s_name = ''
GROUP BY s.last_name, s.f_name, f.faculty_name, h.cours, 

--процедуры
--1 подсчет колличества студентов на факультете и форме обучения (входные данные название факультета и наименование формы обучения. Результат вывести в процессе выполнения процедуры)

go
create procedure insert_procedure
count(stud.id)
faculty_name
form_name
as
    insert into stud values ()
go

--2подсчет числа предмета на факультетатх (наименования) а так же числа одинаковых предметов (без вхоных данных результат вывести через выхдные переменные отдельно для каждого факультета использовать их при форммировании результата с вида: Для ФПК читается_предметов, для ФПМ читается_предметов всего_предметов(_из которых идентичны)) (print)


--3
