
-- Задание 1. Вывод всех сотрудников, подчиняющихся Ивану Иванову (с EmployeeID = 1), включая их подчиненных и подчиненных подчиненных, а также самого Ивана Иванова
WITH RECURSIVE employeehierarchy AS (

    SELECT e.employeeid, e.managerid, d.departmentid, r.roleid
    FROM employees e
    join roles r on r.roleid = e.roleid
    join departments d on e.departmentid = d.departmentid
    WHERE employeeid = 1

    UNION ALL

    SELECT e.employeeid, e.managerid, d.departmentid, r.roleid

    FROM employees e
             join roles r on r.roleid = e.roleid
             join departments d on e.departmentid = d.departmentid
            join employeehierarchy eh on e.managerid = eh.employeeid
)
SELECT eh.employeeid, e.name, eh.managerid, d.departmentname, r.rolename,
       string_agg(DISTINCT p.projectname, ','), string_agg(t.taskname, ',')
FROM employeehierarchy eh
join employees e on eh.employeeid = e.employeeid
LEFT join departments d on d.departmentid = eh.departmentid
join roles r on r.roleid = eh.roleid
LEFT join projects p on p.departmentid = eh.departmentid
LEFT join tasks t on t.assignedto = eh.employeeid and t.projectid = p.projectid
group by eh.employeeid, e.name, eh.managerid, d.departmentid, r.roleid
order by e.name;

-- Задание 2. Вывод всех сотрудников, подчиняющихся Ивану Иванову с EmployeeID = 1, включая их подчиненных и подчиненных подчиненных, а также самого Ивана Иванова, c учетом общего кол-ва задач сотрундника и подчиненных конкретного сотрудника
WITH RECURSIVE employeehierarchy AS (

    SELECT e.employeeid, e.managerid, d.departmentid, r.roleid
    FROM employees e
             join roles r on r.roleid = e.roleid
             join departments d on e.departmentid = d.departmentid
    WHERE employeeid = 1

    UNION ALL

    SELECT e.employeeid, e.managerid, d.departmentid, r.roleid

    FROM employees e
             join roles r on r.roleid = e.roleid
             join departments d on e.departmentid = d.departmentid
             join employeehierarchy eh on e.managerid = eh.employeeid
)
select eh.employeeid, e.name, eh.managerid, d.departmentname, r.rolename,
       string_agg(DISTINCT p.projectname, ',') as ProjectNames, string_agg(t.taskname, ',') as TaskNames,
       count(t.taskname) as TotalTasks, coalesce(tt.TotalSubordinates, 0)
from employeehierarchy eh
         join employees e on eh.employeeid = e.employeeid
         join departments d on d.departmentid = eh.departmentid
         join roles r on r.roleid = eh.roleid
         LEFT join projects p on p.departmentid = eh.departmentid
         LEFT join tasks t on t.assignedto = eh.employeeid and t.projectid = p.projectid
         LEFT join (
            select e.managerid, count(eh.employeeid) as TotalSubordinates
            from employees e join employeehierarchy eh on eh.employeeid = e.employeeid
            where e.managerid IS NOT NULL
            group by e.managerid

        ) tt on e.employeeid = tt.managerid
group by eh.employeeid, e.name, eh.managerid, d.departmentid, r.roleid, tt.TotalSubordinates
order by e.name;

-- Задание 3. Вывод Найти всех сотрудников, которые занимают роль менеджера и имеют подчиненных (то есть число подчиненных больше 0).
WITH RECURSIVE employeehierarchy AS (

    SELECT e.employeeid, e.managerid, d.departmentid, r.roleid
    FROM employees e
             join roles r on r.roleid = e.roleid
             join departments d on e.departmentid = d.departmentid
    WHERE employeeid = 1

    UNION ALL

    SELECT e.employeeid, e.managerid, d.departmentid, r.roleid

    FROM employees e
             join roles r on r.roleid = e.roleid
             join departments d on e.departmentid = d.departmentid
             join employeehierarchy eh on e.managerid = eh.employeeid
)
select eh.employeeid, e.name, eh.managerid, d.departmentname, r.rolename,
       string_agg(DISTINCT p.projectname, ',') as ProjectNames, string_agg(t.taskname, ',') as TaskNames,
       coalesce(tt.TotalSubordinates, 0) as TotalSubordinates
from employeehierarchy eh
         join employees e on eh.employeeid = e.employeeid
         join departments d on d.departmentid = eh.departmentid
         join roles r on r.roleid = eh.roleid
         LEFT join projects p on p.departmentid = eh.departmentid
         LEFT join tasks t on t.assignedto = eh.employeeid and t.projectid = p.projectid
         LEFT join (
    select e.managerid, count(eh.employeeid) as TotalSubordinates
    from employees e join employeehierarchy eh on eh.employeeid = e.employeeid
    where e.managerid IS NOT NULL
    group by e.managerid

) tt on e.employeeid = tt.managerid
where coalesce(tt.TotalSubordinates, 0) > 0 and r.rolename = 'Менеджер'
group by eh.employeeid, e.name, eh.managerid, d.departmentid, r.roleid, tt.TotalSubordinates
order by e.name;
