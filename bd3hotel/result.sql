
-- Задание 1. Вывод клиентов сделали более двух бронирований в разных отеля
select c.name, c.email, c.phone, count(c.id_customer) as reserv_count, string_agg( DISTINCT h.name, ',' ), avg(b.check_out_date-b.check_in_date)
from customer c
join public.booking b on c.id_customer = b.id_customer
join room r on r.id_room = b.id_room
join hotel h on h.id_hotel = r.id_hotel
group by c.name, c.email, c.phone
having count(DISTINCT h.id_hotel) >= 2 and count(c.id_customer) > 2
order by reserv_count desc;
-- Задание 2. 2. Вывод данных для анализа клиентов, которые сделали более двух бронирований в разных отелях и потратили более 500 долларов на свои бронирования
with cte_clients_avg as (
    select c.id_customer, c.name, count(*) as total_bookings,
           count(DISTINCT h.id_hotel) as unique_hotels, sum(r.price) as total_spent
    from customer c
             join public.booking b on c.id_customer = b.id_customer
             join room r on r.id_room = b.id_room
             join hotel h on h.id_hotel = r.id_hotel
    group by c.id_customer, c.name
    having count(DISTINCT h.id_hotel) >= 2 and count(c.id_customer) > 2
    order by total_bookings desc
), cte_more_than_500 as (
    select c.id_customer, c.name, sum(r.price) as total_spent, count(*) as total_bookings
        from customer c
                 join public.booking b on c.id_customer = b.id_customer
                 join room r on r.id_room = b.id_room
                 join hotel h on h.id_hotel = r.id_hotel
        group by c.id_customer, c.name
        having sum(r.price) > 500
),cte_union_all as (
    select cca.id_customer, cca.name, cca.total_bookings, cca.total_spent, unique_hotels
    from cte_clients_avg cca
    join cte_more_than_500 cmt on cmt.id_customer = cca.id_customer and cca.name = cca.name and cca.total_spent = cca.total_spent and cca.total_bookings = cca.total_bookings
    order by cca.total_spent
    )
select * from cte_union_all;

-- Задание 3. Вывод данных для анализа данных о бронированиях в отелях и определения предпочтения клиентов по типу отелей
select h.name, case
    when avg(r.price) < 175 then 'Дешевый'
    when avg(r.price) > 300 then 'Дорогой'
    else 'Средний'
end
from hotel h
join public.room r on h.id_hotel = r.id_hotel
group by h.name;

select * from (
  select c.id_customer, c.name, case
                                    when MAX(CASE when hc.category = 'Дорогой' then 1 else 0 end) = 1
                                        then 'Дорогой'
                                    when MAX(CASE when hc.category = 'Средний' then 1 else 0 end) = 1
                                        then 'Средний'
                                    else 'Дешевый'
      end as preffered_category, string_agg( DISTINCT h.name, ',' )
  FROM customer c
            JOIN booking b ON c.id_customer = b.id_customer
            JOIN room r ON r.id_room = b.id_room
            join hotel h ON h.id_hotel = r.id_hotel
            join (select h.name, case
                     when avg(r.price) < 175 then 'Дешевый'
                     when avg(r.price) > 300 then 'Дорогой'
                     else 'Средний'
                    end as category
                    from hotel h
                    join public.room r on h.id_hotel = r.id_hotel
                    group by h.name) hc on h.name = hc.name
  GROUP BY c.name, c.id_customer
) analyzes
order by CASE when analyzes.preffered_category = 'Дешевый' then 0
when analyzes.preffered_category = 'Средний' then 1 else 3 end, id_customer