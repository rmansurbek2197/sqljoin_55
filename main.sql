CREATE TABLE customers (
  customer_id INT PRIMARY KEY,
  name VARCHAR(255),
  email VARCHAR(255)
);

CREATE TABLE orders (
  order_id INT PRIMARY KEY,
  customer_id INT,
  order_date DATE,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

INSERT INTO customers (customer_id, name, email) 
VALUES (1, 'John Doe', 'john@example.com'),
       (2, 'Jane Doe', 'jane@example.com'),
       (3, 'Bob Smith', 'bob@example.com');

INSERT INTO orders (order_id, customer_id, order_date) 
VALUES (1, 1, '2022-01-01'),
       (2, 1, '2022-01-15'),
       (3, 2, '2022-02-01'),
       (4, 3, '2022-03-01');

CREATE TABLE order_items (
  order_id INT,
  product_id INT,
  quantity INT,
  FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

INSERT INTO order_items (order_id, product_id, quantity) 
VALUES (1, 1, 2),
       (1, 2, 3),
       (2, 3, 1),
       (3, 1, 1),
       (4, 2, 2);

CREATE TABLE products (
  product_id INT PRIMARY KEY,
  name VARCHAR(255),
  price DECIMAL(10, 2)
);

INSERT INTO products (product_id, name, price) 
VALUES (1, 'Product A', 10.99),
       (2, 'Product B', 9.99),
       (3, 'Product C', 12.99);

CREATE TABLE customer_orders (
  customer_id INT,
  order_id INT,
  order_date DATE,
  total_cost DECIMAL(10, 2),
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

MERGE INTO customer_orders AS co
USING (
  SELECT c.customer_id, o.order_id, o.order_date, SUM(oi.quantity * p.price) AS total_cost
  FROM customers c
  JOIN orders o ON c.customer_id = o.customer_id
  JOIN order_items oi ON o.order_id = oi.order_id
  JOIN products p ON oi.product_id = p.product_id
  GROUP BY c.customer_id, o.order_id, o.order_date
) AS subquery
ON co.customer_id = subquery.customer_id AND co.order_id = subquery.order_id
WHEN MATCHED THEN 
  UPDATE SET co.order_date = subquery.order_date, co.total_cost = subquery.total_cost
WHEN NOT MATCHED THEN 
  INSERT (customer_id, order_id, order_date, total_cost)
  VALUES (subquery.customer_id, subquery.order_id, subquery.order_date, subquery.total_cost);

SELECT * FROM customer_orders;