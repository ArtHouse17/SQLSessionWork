--Задание 1, Вывод всех производителей (maker) и моделей всех мотоциклов, которые имеют мощность более 150 лошадиных сил, стоят менее 20 тысяч долларов и являются спортивными (тип Sport)
select maker, v.model
from vehicle as v
         join motorcycle as m on v.model = m.model
where m.horsepower > 150 and m.price < 20000 and m.type = 'Sport';
/*2. Вывод информации о производителях и моделях различных типов транспортных средств (автомобили, мотоциклы и велосипеды), которые соответствуют заданным критериям:
2.1 Автомобили:
* Мощность двигателя более 150 лошадиных сил.
* Объем двигателя менее 3 литров.
* Цену менее 35 тысяч долларов.
2.2 Мотоциклы:
* Мощность двигателя более 150 лошадиных сил.
* Объем двигателя менее 1,5 литров.
* Цену менее 20 тысяч долларов.
2.3 Велосипеды:
* Количество передач больше 18.
* Цену менее 4 тысяч долларов.*/
with cte_motorcicle as (
    select v.maker, v.maker, m.engine_capacity, m.horsepower, 'Motorcycle' as Тип
        from motorcycle as m
        join vehicle as v on v.model = m.model
        where m.horsepower > 150 and m.engine_capacity < 1.5
        and price < 20000
),
cte_car as (
    select v.maker, v.model, c.engine_capacity, c.horsepower, 'Car' as Тип
    from car as c
             join vehicle as v on v.model = c.model
    where c.horsepower > 150 and c.engine_capacity < 3
      and c.price < 35000
),
 cte_bicycle as (
     select v.maker, v.model, cast(null as numeric) as engine_capacity, cast(null as numeric) as horsepower, 'Bicycle' as Тип
     from bicycle as b
              join vehicle as v on v.model = b.model
     where b.gear_count > 18 and b.price < 4000
 ),
cte_union as (
    select * from cte_car
             union all
    select * from cte_motorcicle
             union all
    select *
    from cte_bicycle
    ORDER BY horsepower desc nulls last
)
select *
from cte_union;