CREATE DATABASE order_management;
USE order_management; 

CREATE TABLE customers(
	customer_id int auto_increment primary key,
    full_name varchar(50) not null,
    email varchar(50) unique,
    gender varchar(20),
    dob date 
);

CREATE TABLE categories(
	category_id int auto_increment primary key,
    category_name varchar(100) not null
);

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price INT NOT NULL,
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE order_detail (
    order_id INT,
    product_id INT,
    quantity INT,
    price INT,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO customers (full_name, email, gender, dob) VALUES
('Nguyễn Văn A', 'a@gmail.com', 'Nam', '2000-01-01'),
('Trần Thị B', 'b@gmail.com', 'Nữ', '1999-05-10'),
('Lê Văn C', 'c@gmail.com', 'Nam', '2001-03-15'),
('Phạm Thị D', 'd@gmail.com', 'Nữ', '1998-07-20');

INSERT INTO categories (category_name) VALUES
('Điện thoại'),
('Laptop'),
('Phụ kiện');

INSERT INTO products(product_name, price, category_id) VALUES
('iPhone 13', 20000000, 1),
('Samsung S22', 18000000, 1),
('MacBook Air', 25000000, 2),
('Dell XPS', 23000000, 2),
('Tai nghe', 500000, 3),
('Chuột', 300000, 3);

INSERT INTO orders (customer_id, order_date) VALUES
(1, '2024-01-05'),
(1, '2024-01-10'),
(2, '2024-01-15'),
(2, '2024-01-20'),
(2, '2024-01-25'),
(3, '2024-01-08'),
(4, '2024-02-01');

INSERT INTO order_detail (order_id, product_id, quantity, price) VALUES
(1, 1, 1, 20000000),
(1, 5, 2, 500000),
(2, 2, 1, 18000000),
(3, 3, 1, 25000000),
(4, 1, 1, 20000000),
(4, 6, 1, 300000),
(5, 4, 1, 23000000),
(6, 5, 3, 500000),
(7, 2, 1, 18000000);

-- CẬP NHẬT 
update products
set product_name = 'Iphone 18'
where product_id = 1;

update customers 
set email = 'ntvu@gmail.com'
where full_name like'Nguyễn%'
and customer_id > 0;     -- phải thêm dòng này vì đang bật chế độ cập nhật an toàn ( trong where phải có khóa chính)

-- XÓA 
delete from order_detail 
where price < 100;

-- 5.1
SELECT full_name, email, 
case 
	when gender = 'Nam' then 'Man'
    when gender = 'Nữ' then 'Woman'
    else 'Khác' 
    End as 'Giới tính'
from customers ;

-- 5.2
select full_name, email, (YEar(now()) - year(dob)) age
from customers
order by age desc 
limit 3;

-- 5.3
select o.order_id, o.order_date, c.full_name
from orders o
inner join customers c 
on o.customer_id = c.customer_id;

-- 5.4
select c.category_name, count(p.product_id) as total_products
from categories c
join products p on c.category_id = p.category_id
group by c.category_name
having count(p.product_id) >= 2;

-- 5.5
select product_name, price
from products
where price > (select avg(price) from products);

-- 5.6
select *
from customers
where customer_id not in (
	select customer_id from orders
);

-- 5.7
select c.category_name,
       sum(od.quantity * od.price) as revenue
from categories c
join products p on c.category_id = p.category_id
join order_detail od on p.product_id = od.product_id
group by c.category_name
having sum(od.quantity * od.price) > 
(
	select avg(total_rev) * 1.2
	from (
		select sum(od.quantity * od.price) as total_rev
		from categories c
		join products p on c.category_id = p.category_id
		join order_detail od on p.product_id = od.product_id
		group by c.category_id
	) as temp
);

-- 5.8
select *
from products p1
where price = (
	select max(p2.price)
	from products p2
	where p2.category_id = p1.category_id
);

-- 5.9
select full_name
from customers
where customer_id in (
	select customer_id
	from orders
	where order_id in (
		select order_id
		from order_detail
		where product_id in (
			select product_id
			from products
			where category_id = (
				select category_id
				from categories
				where category_name = 'Điện thoại'
			)
		)
	)
);





