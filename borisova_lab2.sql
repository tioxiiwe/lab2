-- Практическая работа №2. Создание запросов
-- Вариант 14. Борисова Александра, группа 25ис2-5
-- Выполнять в базе borisova_14 после практической №1.

-- 1. Выбрать технические факультеты, на которых обучается более 200 студентов.
-- В исходной базе нет фактической численности студентов. Здесь max_students
-- используется как приближение: это вместимость, а не число обучающихся.
-- Техническими считаем факультеты ИТ и инженерный по их названиям.
SELECT *
FROM faculties
WHERE (faculty_name = 'Информационных технологий' OR faculty_name = 'Инженерный')
AND max_students > 200;

-- 2. Выбрать группы, обучающиеся на факультете теоретической физики,
-- максимальное количество человек в которых больше 20.
SELECT g.*
FROM groups g
JOIN faculties f ON g.faculty_id = f.faculty_id
WHERE f.faculty_name ILIKE '%теоретическ%физик%'
AND g.max_people > 20;
-- Если такого факультета нет, результат пустой. Это не ошибка запроса.

-- 3. Создать таблицу, содержащую данные 1 запроса и номера групп,
-- относящихся к этим факультетам.
-- ВНИМАНИЕ: DROP TABLE удаляет предыдущую результирующую таблицу.
DROP TABLE IF EXISTS tech_faculties_groups;

SELECT f.faculty_id, f.faculty_name, f.foundation_date, f.activity_type,
       f.max_students, g.group_number, g.max_people, g.curator
INTO tech_faculties_groups
FROM faculties f
JOIN groups g ON f.faculty_id = g.faculty_id
WHERE (f.faculty_name = 'Информационных технологий' OR f.faculty_name = 'Инженерный')
AND f.max_students > 200;
-- SELECT INTO создаёт таблицу с результатом запроса.

SELECT * FROM tech_faculties_groups;

-- 4. Добавить в созданную таблицу группы, в которых должно обучаться меньше 15 человек.
INSERT INTO tech_faculties_groups
    (faculty_id, faculty_name, foundation_date, activity_type, max_students,
     group_number, max_people, curator)
SELECT f.faculty_id, f.faculty_name, f.foundation_date, f.activity_type,
       f.max_students, g.group_number, g.max_people, g.curator
FROM groups g
JOIN faculties f ON f.faculty_id = g.faculty_id
WHERE g.max_people < 15
AND NOT EXISTS (
    SELECT 1 FROM tech_faculties_groups r
    WHERE r.faculty_id = g.faculty_id
      AND (r.group_number = g.group_number
           OR (f.faculty_name IN ('Информационных технологий', 'Инженерный')
               AND r.group_number = 'Т' || SUBSTRING(g.group_number FROM 2)))
);
-- NOT EXISTS учитывает исходный и изменённый номер технической группы.
SELECT * FROM tech_faculties_groups;

-- Проверка на дубликаты номеров групп: пустой результат означает, что повторов нет.
SELECT group_number, COUNT(*) AS duplicates
FROM tech_faculties_groups
GROUP BY group_number
HAVING COUNT(*) > 1;

-- 5. В созданной таблице у всех групп, относящихся к техническим факультетам,
-- изменить первую букву на «Т».
UPDATE tech_faculties_groups
SET group_number = 'Т' || SUBSTRING(group_number FROM 2)
WHERE faculty_name = 'Информационных технологий' OR faculty_name = 'Инженерный'
RETURNING *;
-- SUBSTRING берёт часть строки со второго символа; || соединяет строки.

-- 6. Удалить из созданной таблицы все записи для групп, у которых отсутствует куратор.
DELETE FROM tech_faculties_groups
WHERE curator IS NULL OR TRIM(curator) = ''
RETURNING *;
-- IS NULL находит отсутствующее значение, TRIM проверяет пустое поле с пробелами.

-- 7. Посчитать количество групп и максимально возможное количество студентов
-- на каждом факультете.
SELECT f.faculty_id, f.faculty_name,
       COUNT(g.group_number) AS group_count,
       COALESCE(SUM(g.max_people), 0) AS max_students_in_groups
FROM faculties f
LEFT JOIN groups g ON g.faculty_id = f.faculty_id
GROUP BY f.faculty_id, f.faculty_name
ORDER BY f.faculty_id;
-- COUNT считает группы, SUM складывает максимальную вместимость групп.
-- LEFT JOIN выводит и факультеты без групп, COALESCE заменяет NULL на 0.

-- Дополнительно: агрегатные функции.
SELECT faculty_id, COUNT(*) AS group_count, SUM(max_people) AS total_people,
       AVG(max_people) AS average_people, MIN(max_people) AS min_people,
       MAX(max_people) AS max_people
FROM groups
GROUP BY faculty_id
ORDER BY faculty_id;
-- COUNT — количество, SUM — сумма, AVG — среднее, MIN — минимум, MAX — максимум.
