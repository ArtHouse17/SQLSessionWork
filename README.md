# [Сессионное задание] Итоговый проект. База данных

В рамках сессионого задания были выполены запросы включающие:

- Рекурсивную обработку данных
- Использования CASE операций
- Использование традиционных SQL операций
- Агрегация данных
---

## Цели и задачи

### Цели

- Анализ входных данных
- Закрепление знаний по изучению синтаксиса SQL

### Задачи

- Выполнить поставленные задачи по поиску и агрегации данных

## Архитектура проекта

```
SQLSession
 ├── bd1vehicle
 │   ├── createtables.sql  # Скрипт создания таблиц
 │   ├── insertdatatables.sql # Скрипт заполнения таблиц данными
 │   └── result.sql   # Скрипты решения задачи
 │
 ├── bd2race          
 │   ├── createTable.sql # Скрипт создания таблиц
 │   ├── insertdata.sql # Скрипт заполнения таблиц данными
 │   └── result.sql # Скрипты решения задачи
 ├── bd3hotel          
 │   ├── createdb.sql # Скрипт создания таблиц
 │   ├── filldata.sql # Скрипт заполнения таблиц данными
 │   └── result.sql # Скрипты решения задачи
 └── test
     ├── createdb.sql # Скрипт создания таблиц
     ├── filldata.sql # Скрипт заполнения таблиц данными
     └── result.sql # Скрипты решения задачи
```


---

# Cтруктура баз данных и основные функции

## База данных 1. Транспортные средства

### Vehicle

| Column | Type | Description          |
|--------|------|----------------------|
| maker | VARCHAR(100) | Производитель        |
| model | VARCHAR(100) | Модель (Primary Key) |
| type | ENUM('Car', 'Motorcycle', 'Bicycle') | Тип техники          |

**Primary Key:** model

---

### Car

| Column | Type | Description                          |
|--------|------|--------------------------------------|
| vin | VARCHAR(17) | Уникальный VIN (Primary Key)         |
| model | VARCHAR(100) | Модель (Foreign Key → Vehicle.model) |
| engine_capacity | DECIMAL(4,2) | Объем двигателя (liters)             |
| horsepower | INT | Мощность двигателя                   |
| price | DECIMAL(10,2) | Стоимость (USD)                      |
| transmission | ENUM('Automatic', 'Manual') | Тип трансмиссии                      |

**Primary Key:** vin  
**Foreign Key:** model → Vehicle(model)

---

### Motorcycle

| Column | Type | Description                          |
|--------|------|--------------------------------------|
| vin | VARCHAR(17) | Уникальный VIN (Primary Key)         |
| model | VARCHAR(100) | Модель (Foreign Key → Vehicle.model) |
| engine_capacity | DECIMAL(4,2) | Объем двигателя (liters)             |
| horsepower | INT | Мощность                             |
| price | DECIMAL(10,2) | Стоимость (USD)                      |
| type | ENUM('Sport', 'Cruiser', 'Touring') | Тип мотоцикла                        |

**Primary Key:** vin  
**Foreign Key:** model → Vehicle(model)

---

### Bicycle

| Column | Type | Description                          |
|--------|------|--------------------------------------|
| serial_number | VARCHAR(20) | Серийный номер (Primary Key)         |
| model | VARCHAR(100) | Модель (Foreign Key → Vehicle.model) |
| gear_count | INT | Кол-во передач                       |
| price | DECIMAL(10,2) | Стоимость (USD)                      |
| type | ENUM('Mountain', 'Road', 'Hybrid') | Тип                                  |

**Primary Key:** serial_number  
**Foreign Key:** model → Vehicle(model)

---

## Отношения

- Vehicle родительсткая таблица
- Car, Motorcycle, Bicycle потомки
- Связь один ко многим

---
## База данных 2. Автомобильные гонки

### Classes

| Column | Type | Description              |
|--------|------|--------------------------|
| class | VARCHAR(100) | Имя класса (Primary Key) |
| type | ENUM('Racing', 'Street') | Тип                      |
| country | VARCHAR(100) | Страна-производитель     |
| numDoors | INT | Кол-во дверей            |
| engineSize | DECIMAL(3,1) | Объем двигателя (liters) |
| weight | INT | Вес (kg)                 |

**Primary Key:** class

---

### Cars

| Column | Type | Description                         |
|--------|------|-------------------------------------|
| name | VARCHAR(100) | Название (Primary Key)              |
| class | VARCHAR(100) | Класс (Foreign Key → Classes.class) |
| year | INT | Год производства                    |

**Primary Key:** name  
**Foreign Key:** class → Classes(class)

---

### Races

| Column | Type | Description                  |
|--------|------|------------------------------|
| name | VARCHAR(100) | Название гонки (Primary Key) |
| date | DATE | Дата                         |

**Primary Key:** name

---

### Results

| Column | Type | Description                     |
|--------|------|---------------------------------|
| car | VARCHAR(100) | Машина (Foreign Key → Cars.name) |
| race | VARCHAR(100) | Гонка (Foreign Key → Races.name) |
| position | INT | Позиция                         |

**Primary Key:** (car, race)  
**Foreign Keys:**
- car → Cars(name)
- race → Races(name)

---

## Отношения

- Classes — Cars: связь один-ко-многим  
  Один класс может содержать множество автомобилей, но каждый автомобиль принадлежит только одному классу.

- Cars — Results: связь один-ко-многим  
  Один автомобиль может участвовать во многих гонках (и иметь несколько результатов).

- Races — Results: связь один-ко-многим  
  Одна гонка содержит результаты для множества автомобилей.

- Cars — Races: связь многие-ко-многим (через Results)  
  Один автомобиль может участвовать в нескольких гонках, и в одной гонке участвует несколько автомобилей.  
  Таблица Results выступает связующей (junction table) и дополнительно хранит атрибут связи — позицию (position).
---
## База данных 3. Бронирование отелей

### Hotel

| Column | Type | Description |
|--------|------|-------------|
| ID_hotel | INT | Идентификатор отеля (Primary Key) |
| name | VARCHAR(255) | Название отеля |
| location | VARCHAR(255) | Местоположение |

**Primary Key:** ID_hotel

---

### Room

| Column | Type | Description |
|--------|------|-------------|
| ID_room | INT | Идентификатор номера (Primary Key) |
| ID_hotel | INT | Отель (Foreign Key → Hotel.ID_hotel) |
| room_type | ENUM('Single', 'Double', 'Suite') | Тип номера |
| price | DECIMAL(10,2) | Цена |
| capacity | INT | Вместимость |

**Primary Key:** ID_room  
**Foreign Key:** ID_hotel → Hotel(ID_hotel)

---

### Customer

| Column | Type | Description |
|--------|------|-------------|
| ID_customer | INT | Идентификатор клиента (Primary Key) |
| name | VARCHAR(255) | Имя клиента |
| email | VARCHAR(255) | Email (уникальный) |
| phone | VARCHAR(20) | Телефон |

**Primary Key:** ID_customer  
**Unique:** email

---

### Booking

| Column | Type | Description |
|--------|------|-------------|
| ID_booking | INT | Идентификатор бронирования (Primary Key) |
| ID_room | INT | Номер (Foreign Key → Room.ID_room) |
| ID_customer | INT | Клиент (Foreign Key → Customer.ID_customer) |
| check_in_date | DATE | Дата заезда |
| check_out_date | DATE | Дата выезда |

**Primary Key:** ID_booking  
**Foreign Keys:**
- ID_room → Room(ID_room)
- ID_customer → Customer(ID_customer)

---

## Связи

- Hotel — Room: связь один-ко-многим  
  Один отель содержит множество номеров, каждый номер принадлежит одному отелю.

- Room — Booking: связь один-ко-многим  
  Один номер может участвовать в нескольких бронированиях (в разные даты).

- Customer — Booking: связь один-ко-многим  
  Один клиент может сделать несколько бронирований.

- Customer — Room: связь многие-ко-многим (через Booking)  
  Клиенты могут бронировать разные номера, а один номер может быть забронирован разными клиентами в разное время.  
  Таблица Booking является связующей и хранит дополнительные атрибуты — даты заезда и выезда.
---
## База данных 4. Структура организации

### Departments

| Column | Type | Description |
|--------|------|-------------|
| DepartmentID | INT | Идентификатор отдела (Primary Key) |
| DepartmentName | VARCHAR(100) | Название отдела |

**Primary Key:** DepartmentID

---

### Roles

| Column | Type | Description |
|--------|------|-------------|
| RoleID | INT | Идентификатор роли (Primary Key) |
| RoleName | VARCHAR(100) | Название роли |

**Primary Key:** RoleID

---

### Employees

| Column | Type | Description |
|--------|------|-------------|
| EmployeeID | INT | Идентификатор сотрудника (Primary Key) |
| Name | VARCHAR(100) | Имя сотрудника |
| Position | VARCHAR(100) | Должность |
| ManagerID | INT | Руководитель (Foreign Key → Employees.EmployeeID) |
| DepartmentID | INT | Отдел (Foreign Key → Departments.DepartmentID) |
| RoleID | INT | Роль (Foreign Key → Roles.RoleID) |

**Primary Key:** EmployeeID  
**Foreign Keys:**
- ManagerID → Employees(EmployeeID)
- DepartmentID → Departments(DepartmentID)
- RoleID → Roles(RoleID)

---

### Projects

| Column | Type | Description |
|--------|------|-------------|
| ProjectID | INT | Идентификатор проекта (Primary Key) |
| ProjectName | VARCHAR(100) | Название проекта |
| StartDate | DATE | Дата начала |
| EndDate | DATE | Дата окончания |
| DepartmentID | INT | Отдел (Foreign Key → Departments.DepartmentID) |

**Primary Key:** ProjectID  
**Foreign Key:** DepartmentID → Departments(DepartmentID)

---

### Tasks

| Column | Type | Description |
|--------|------|-------------|
| TaskID | INT | Идентификатор задачи (Primary Key) |
| TaskName | VARCHAR(100) | Название задачи |
| AssignedTo | INT | Назначено сотруднику (Foreign Key → Employees.EmployeeID) |
| ProjectID | INT | Проект (Foreign Key → Projects.ProjectID) |

**Primary Key:** TaskID  
**Foreign Keys:**
- AssignedTo → Employees(EmployeeID)
- ProjectID → Projects(ProjectID)

---

## Связи

- Departments — Employees: связь один-ко-многим  
  Один отдел может включать множество сотрудников, каждый сотрудник принадлежит одному отделу.

- Roles — Employees: связь один-ко-многим  
  Одна роль может быть назначена многим сотрудникам, но у каждого сотрудника только одна роль.

- Employees — Employees (иерархия): связь один-ко-многим  
  Один сотрудник (менеджер) может управлять несколькими сотрудниками.  
  Поле ManagerID реализует самоссылочную связь.

- Departments — Projects: связь один-ко-многим  
  Один отдел может вести несколько проектов, каждый проект относится к одному отделу.

- Projects — Tasks: связь один-ко-многим  
  Один проект содержит множество задач.

- Employees — Tasks: связь один-ко-многим  
  Один сотрудник может быть назначен на несколько задач.

- Employees — Projects: связь многие-ко-многим (неявная)  
  Сотрудники участвуют в проектах через задачи.  
  Один сотрудник может работать над несколькими проектами, и в одном проекте участвует несколько сотрудников.
---

# Основные функции

## База данных 1. Транспортные средства

```
1. Вывод всех производителей (maker) и моделей всех мотоциклов, которые имеют мощность более 150 лошадиных сил, стоят менее 20 тысяч долларов и являются спортивными (тип Sport)
2. Вывод информации о производителях и моделях различных типов транспортных средств (автомобили, мотоциклы и велосипеды), которые соответствуют заданным критериям:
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
* Цену менее 4 тысяч долларов.
```

## База данных 2. Автомобильные гонки

```
1. Вывод автомобилей из каждого класса которые имеют наименьшую среднюю позицию в гонках,
2. Вывод автомобиля, который имеет наименьшую среднюю позицию в гонках среди всех автомобилей 
3. Вывод классов автомобилей, которые имеют наименьшую среднюю позицию в гонках
4. Вывод какие автомобили имеют среднюю позицию лучше (меньше) средней позиции всех автомобилей в своем классе
5. Вывод какие классы автомобилей имеют наибольшее количество автомобилей с низкой средней позицией (больше 3.0)
```
## База данных 3. Бронирование отелей

```
1. Вывод клиентов сделали более двух бронирований в разных отеля
2. Вывод данных для анализа клиентов, которые сделали более двух бронирований в разных отелях и потратили более 500 долларов на свои бронирования
3. Вывод данных для анализа данных о бронированиях в отелях и определения предпочтения клиентов по типу отелей
```
## База данных 4. Структура организации

```
1. Вывод всех сотрудников, подчиняющихся Ивану Иванову (с EmployeeID = 1), включая их подчиненных и подчиненных подчиненных, а также самого Ивана Иванова
2. Вывод всех сотрудников, подчиняющихся Ивану Иванову с EmployeeID = 1, включая их подчиненных и подчиненных подчиненных, а также самого Ивана Иванова, c учетом общего кол-ва задач сотрундника и подчиненных конкретного сотрудника
3. Вывод Найти всех сотрудников, которые занимают роль менеджера и имеют подчиненных (то есть число подчиненных больше 0).
```
# Инструкция по запуску проекта

```
Для запуска и тестирования проекта необходимо:
1. Запустить базу данных используя docker-compose.yml;
2. Запустить скрипты создания БД;
3. Заполнить бд данными;
4. Поочередно исполнять скрипты для вывода данных;
5. Удалить таблицы перед проверкой других скриптов
```
---
