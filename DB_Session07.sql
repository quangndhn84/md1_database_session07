create table old_customer
(
    id   serial primary key,
    name varchar(100),
    city varchar(50)
);
create table new_customer
(
    id   serial primary key,
    name varchar(100),
    city varchar(50)
);

-- Tìm thành phố có nhiều khách hàng nhất
select oc.city, count(oc.id)
from old_customer oc
group by oc.city
having count(oc.city) >= ALl (select max(cities."Quantity")
                              from (select count(oc.id) as "Quantity"
                                    from old_customer oc
                                    group by oc.city
                                    UNION
                                    select count(nc.city) as "Quantity"
                                    from new_customer nc
                                    group by nc.city) cities)
UNION
select nc.city, count(nc.id)
from new_customer nc
group by nc.city
having count(nc.city) >= ALl (select max(cities."Quantity")
                              from (select a.city, sum(a."Quantity") as "Quantity"
                                    from (select oc.city, count(oc.id) as "Quantity"
                                          from old_customer oc
                                          group by oc.city
                                          UNION
                                          select nc.city, count(nc.city) as "Quantity"
                                          from new_customer nc
                                          group by nc.city) a
                                    group by a.city) cities);

select a.city, sum(a."Quantity") as "Quantity"
from (select oc.city, count(oc.id) as "Quantity"
      from old_customer oc
      group by oc.city
      UNION
      select nc.city, count(nc.city) as "Quantity"
      from new_customer nc
      group by nc.city) a
group by a.city
having sum(a."Quantity") >= ALL
       (select max(b."Quantity")
        from (select a.city, sum(a."Quantity") as "Quantity"
              from (select oc.city, count(oc.id) as "Quantity"
                    from old_customer oc
                    group by oc.city
                    UNION
                    select nc.city, count(nc.city) as "Quantity"
                    from new_customer nc
                    group by nc.city) a
              group by a.city) b);
select *
from old_customer;

-- Tạo chỉ mục cho cột city của bảng new_customer;
create index idx_city on new_customer (city);
-- drop index idx_name_city;
create index idx_city on new_customer (city);

-- Đánh giá câu lệnh truy vấn sau khi đánh chỉ mục
explain analyse
select *
from new_customer
where city like 'Hà %';
explain analyse
update new_customer
set name = 'Test'
where city like 'Hà Nội';

create table categories
(
    catalog_id     serial primary key,
    catalog_name   varchar(100),
    catalog_status boolean
);
create table products
(
    product_id     char(4) primary key,
    product_name   varchar(100),
    product_price  float,
    product_title  varchar(200),
    catalog_id     int,
    foreign key (catalog_id) references categories (catalog_id),
    product_status boolean
);
insert into categories(catalog_name, catalog_status)
values ('Quần áo', true),
       ('Giầy dép', true),
       ('Trang sức', false);
insert into products
values ('P001', 'Áo polo', 15, 'Áo polo', 1, true),
       ('P002', 'Váy nữ', 20, 'Váy nữ', 1, true),
       ('P003', 'Dép tổ ong', 5, 'Dép tổ ong', 2, true);
update products
set product_name = 'Dép xăng đan'
where product_id = 'P003';

-- Lấy thông tin sản phẩm gồm mã, tên, giá và tên danh mục
select p.product_id, p.product_name, p.product_price, c.catalog_name
from products p
         join categories c on p.catalog_id = c.catalog_id;
create or replace view vw_categories_product
AS
select p.product_id, p.product_name, p.product_price, c.catalog_name
from products p
         join categories c on p.catalog_id = c.catalog_id
where p.product_price >= 10;
select *
from vw_categories_product;

drop view vw_categories_product;

update vw_categories_product
set product_name = 'Dép tổ ong'
where product_id = 'P003';

CREATE TABLE customer
(
    customer_id SERIAL PRIMARY KEY,
    full_name   VARCHAR(100),
    country     VARCHAR(50),
    age         INT
);

-- Bảng tour du lịch
CREATE TABLE tour
(
    tour_id    SERIAL PRIMARY KEY,
    tour_name  VARCHAR(100),
    category   VARCHAR(50),
    base_price DECIMAL(10, 2)
);

-- Bảng đặt tour
CREATE TABLE booking
(
    booking_id   SERIAL PRIMARY KEY,
    customer_id  INT REFERENCES customer (customer_id),
    tour_id      INT REFERENCES tour (tour_id),
    booking_date DATE,
    num_people   INT,
    total_cost   DECIMAL(10, 2),
    status       VARCHAR(20) -- 'confirmed' hoặc 'canceled'
);

-- 1. Tạo bảng Khách hàng (customer)
CREATE TABLE customer
(
    customer_id SERIAL PRIMARY KEY,
    full_name   VARCHAR(100),
    country     VARCHAR(50),
    age         INT
);

---

-- 2. Tạo bảng Tour du lịch (tour)
CREATE TABLE tour
(
    tour_id    SERIAL PRIMARY KEY,
    tour_name  VARCHAR(100),
    category   VARCHAR(50),
    base_price DECIMAL(10, 2)
);

---

-- 3. Tạo bảng Đặt tour (booking)
CREATE TABLE booking
(
    booking_id   SERIAL PRIMARY KEY,
    customer_id  INT REFERENCES customer (customer_id), -- Khóa ngoại liên kết với customer
    tour_id      INT REFERENCES tour (tour_id),         -- Khóa ngoại liên kết với tour
    booking_date DATE,
    num_people   INT,
    total_cost   DECIMAL(10, 2),
    status       VARCHAR(20)                            -- Ví dụ: 'confirmed' hoặc 'canceled'
);

INSERT INTO customer (full_name, country, age)
SELECT 'Customer ' || i,
       CASE (i % 3)
           WHEN 0 THEN 'Vietnam'
           WHEN 1 THEN 'USA'
           ELSE 'Germany'
           END,
       (20 + (i % 40)) -- Tuổi từ 20 đến 59
FROM generate_series(1, 20) AS i;

INSERT INTO tour (tour_id, tour_name, category, base_price)
SELECT i,
       'Tour Destination ' || i,
       CASE (i % 5)
           WHEN 0 THEN 'Adventure'
           WHEN 1 THEN 'Culture'
           WHEN 2 THEN 'Beach'
           ELSE 'Relaxation'
           END,
       (100.00 + (i * 10))::DECIMAL(10, 2) -- Giá từ 110.00 đến 300.00
FROM generate_series(1, 20) AS i
ON CONFLICT (tour_id) DO NOTHING;
-- Chỉ định tour_id để dễ dàng tham chiếu sau này

-- (Lưu ý: Tour_id được chỉ định rõ ràng trong INSERT để đảm bảo nó khớp với i từ 1 đến 20)

INSERT INTO booking (customer_id, tour_id, booking_date, num_people, total_cost, status)
SELECT (i % 20) + 1,                                                     -- customer_id từ 1 đến 20
       (i % 20) + 1,                                                     -- tour_id từ 1 đến 20 (Giả định mỗi booking cho 1 tour và 1 customer khác nhau theo thứ tự)
       (CURRENT_DATE - (i * 7)),                                         -- Ngày đặt tour cách nhau 7 ngày
       (1 + (i % 4)),                                                    -- Số người từ 1 đến 4
       ((100.00 + ((i % 20) + 1) * 10) * (1 + (i % 4)))::DECIMAL(10, 2), -- total_cost = (base_price * num_people)
       CASE (i % 5)
           WHEN 0 THEN 'canceled'
           ELSE 'confirmed'
           END
FROM generate_series(1, 20) AS i;

-- 1.
create index idx_id_status on booking (tour_id, status);
create index idx_status on booking (status) where status = 'confirmed';
create index idx_tour_name on tour (lower(tour_name));
-- 2. Tao view phan tich doanh thu
create view v_tour_revenue as
select t.category,
       sum(b.total_cost)             as total_revenue,
       count(DISTINCT b.customer_id) as num_customers
from tour t
         join booking b on t.tour_id = b.tour_id
where b.status = 'confirmed'
group by t.category;
-- 3. Tao Materialized view
---- Layer 1
create materialized view mv_tour_revenue_monthly
as
select to_char(b.booking_date, 'YYYY-MM') as "Month", sum(b.total_cost) as "Revenue"
from booking b
group by to_char(b.booking_date, 'YYYY-MM');
---- Layer 2
create materialized view mv_top_month
as
select *
from mv_tour_revenue_monthly mtvm
order by mtvm."Revenue" DESC
limit 3;
REFRESH MATERIALIZED VIEW mv_tour_revenue_monthly;
select *
from mv_tour_revenue_monthly;
REFRESH MATERIALIZED VIEW mv_top_month;
select *
from mv_top_month;

-- 4.
create view vw_revenue_country
as
select c.country, avg(b.total_cost) as "avg_revenue"
from customer c
         join booking b on c.customer_id = b.customer_id
         join tour t on b.tour_id = t.tour_id
where b.status like 'confirmed'
group by c.country;
create view vw_total_booking_Pending
as
select b.status, count(b.booking_id)
from booking b
where b.status like 'canceled'
group by b.status;

select * from booking
