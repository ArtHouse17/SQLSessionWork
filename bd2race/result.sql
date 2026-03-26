-- Задание 1. Вывод автомобилей из каждого класса которые имеют наименьшую среднюю позицию в гонках,
select cars.name, cars.class, avg(results.position) as average_position, count(races.name)
from cars
join results on cars.name = results.car
join races on races.name = results.race
group by cars.name, cars.class
ORDER BY average_position;
-- Задание 2. Вывод автомобиля, который имеет наименьшую среднюю позицию в гонках среди всех автомобилей
select cars.name, cars.class, avg(results.position) as average_position, count(races.name), classes.country
from cars
         join results on cars.name = results.car
         join races on races.name = results.race
        join classes on cars.class = classes.class
group by cars.name, cars.class, classes.country
ORDER BY cars.class, cars.name
LIMIT 1;
-- Задание 3. Вывод классов автомобилей, которые имеют наименьшую среднюю позицию в гонках
WITH cte_total_races_by_class as (
    select cars.class, count(races.name) as total_races
    from races
             join results on races.name = results.race
             join cars on cars.name = results.car
    group by cars.class
)

select cars.name, cars.class, avg(results.position) as average_position,
       count(races.name), classes.country, ctrbc.total_races
from cars
         join results on cars.name = results.car
         join races on races.name = results.race
         join classes on cars.class = classes.class
        join cte_total_races_by_class as ctrbc on cars.class = ctrbc.class
group by cars.name, cars.class, classes.country, ctrbc.total_races
having avg(results.position) = (
        select avg(results.position) as total_races
        from cars
        join results on cars.name = results.car
        group by cars.class
        limit 1
 ) ORDER BY average_position;


-- Задание 4. Вывод какие автомобили имеют среднюю позицию лучше (меньше) средней позиции всех автомобилей в своем классе

 with cte_multiplte_cars as (
    select c.class, min(results.position) as avg_position
    from cars as c
    join results on c.name = results.car
    group by c.class
    having count(c.class) > 1
 )
select cars.name, cte_multiplte_cars.class, avg(results.position) as avarage_position,
       count(races.name), classes.country
    from cars
join results on cars.name = results.car
join cte_multiplte_cars on cte_multiplte_cars.class = cars.class
join races on races.name = results.race
join classes on cars.class = classes.class
group by cars.name, cte_multiplte_cars.class, avg_position, classes.country
having avg_position = avg(results.position)
order by avarage_position desc;

--Задание 5. Вывод какие классы автомобилей имеют наибольшее количество автомобилей с низкой средней позицией (больше 3.0)

WITH car_stats AS (
    SELECT
        c.name,
        c.class,
        AVG(r.position) AS avg_position,
        COUNT(*) AS race_count
    FROM cars c
             JOIN results r ON c.name = r.car
    GROUP BY c.name, c.class
),
     class_stats AS (
         SELECT
             class,
             COUNT(*) FILTER (WHERE avg_position >= 3) AS low_position_count,
             SUM(race_count) AS total_races
         FROM car_stats
         GROUP BY class
     )
SELECT
    cs.name,
    cs.avg_position,
    cs.race_count,
    cl.country,
    cls.total_races,
    cls.low_position_count
FROM car_stats cs
         JOIN class_stats cls ON cs.class = cls.class
         JOIN classes cl ON cl.class = cs.class
WHERE cs.avg_position > 3
ORDER BY cls.low_position_count DESC;