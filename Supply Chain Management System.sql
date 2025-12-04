create  database Supply_Chain_MS
use Supply_Chain_MS

/*SUPPLIERS:*/
create table suppliers(supplier_id INT PRIMARY KEY,
						Sname VARCHAR(50) NOT NULL,
                        contact_name VARCHAR(50) NOT NULL,
                        email VARCHAR(70) ,
                        phone_no VARCHAR(10) NOT NULL,
                        address VARCHAR(100))
                

/*PRODUCTS:*/
create table product(product_id INT PRIMARY KEY AUTO_INCREMENT,
			         pname VARCHAR(40) NOT NULL,
                     supplier_id INT,FOREIGN KEY(supplier_id) REFERENCES suppliers(supplier_id),
                     price  DECIMAL(10,2) NOT NULL,
                     created_at DATE NOT NULL)AUTO_INCREMENT=552101
  

/*WAREHOUSE:*/
create table warehouse(warehouse_id INT PRIMARY KEY AUTO_INCREMENT,
                       product_id INT,FOREIGN KEY(product_id) REFERENCES product(product_id),
					   war_name VARCHAR(20) NOT NULL,
                       location VARCHAR(50),
                       manager_name VARCHAR(20) NOT NULL DEFAULT "Manager",
                       create_at DATE)AUTO_INCREMENT=20620601
 
 
/*INVENTORY:*/
create table inventory(inventory_id VARCHAR(30) PRIMARY KEY NOT NULL,
                       product_id INT,FOREIGN KEY (product_id) REFERENCES product(product_id),
                       warehouse_id INT,FOREIGN KEY (warehouse_id) REFERENCES warehouse(warehouse_id),
                       quantity VARCHAR(40) NOT NULL,
                       last_update DATE)



 /*USERS:*/
 create table users(user_id INT PRIMARY KEY AUTO_INCREMENT,
					user_name VARCHAR(30) NOT NULL,
                    user_password VARCHAR(60) NOT NULL, 
                    email VARCHAR(30) NOT NULL,
                    role_user ENUM("manager","supplier","user") DEFAULT "user",
                    status_ac_user ENUM("active","inactive","log out") NOT NULL DEFAULT "active")  
                    AUTO_INCREMENT=2101


/*ORDERS:*/
 create table orders(order_id INT PRIMARY KEY AUTO_INCREMENT,
				     product_id INT,FOREIGN KEY (product_id) REFERENCES product(product_id),
					 warehouse_id INT,FOREIGN KEY(warehouse_id) REFERENCES warehouse(warehouse_id),
                     quantity INT NOT NULL,
                     status_order VARCHAR(30) NOT NULL DEFAULT "pending",
                     order_date DATETIME NOT NULL,
                     delivery_date DATETIME NOT NULL) AUTO_INCREMENT=48901
                     

/*SHIPMENTS:*/
create table shipment(shipment_id VARCHAR(50) PRIMARY KEY ,
                      order_id INT,FOREIGN KEY (order_id) REFERENCES orders(order_id),
                      shipment_date DATETIME NOT NULL,
                      arrival_date DATE NOT NULL,
                      status_shipment VARCHAR(30) NOT NULL DEFAULT "pending",
                      tracking_no VARCHAR(20) NOT NULL)
 
 
/*RETURNS_ORDERS:*/
create table return_order(return_id INT PRIMARY KEY AUTO_INCREMENT,
						  user_id INT,FOREIGN KEY(user_id) REFERENCES users(user_id),
						  order_id INT,FOREIGN KEY (order_id) REFERENCES orders(order_id),
                          product_id INT,FOREIGN KEY (product_id) REFERENCES product(product_id),
						  warehouse_id INT,FOREIGN KEY(warehouse_id) REFERENCES warehouse(warehouse_id),
                          return_date DATETIME NOT NULL,
                          return_reason ENUM("defective","worng item") NOT NULL,
                          payment_type ENUM("cash on delivery","gpay","paytem","UPI") NOT NULL,
                          return_status ENUM("requested","approved","COmpleted") DEFAULT "requested")
                          AUTO_INCREMENT=228501

SCENARIO:
/*1.Retrive the total number of active users.*/
QUERY:

SELECT count(user_id) FROM users WHERE status_ac_user='active'

/*2.Find total quantity in inventory per product.*/
QUERY:

SELECT product_id,sum(quantity) AS total_quantity FROM inventory 
GROUP BY product_id

/*3.Find users who returened a defective item.*/
QUERY:

SELECT DISTINCT u.user_name FROM  users AS u
JOIN return_order AS r ON u.user_id=r.user_id
WHERE r.return_reason='defective'

/*4.List suppliers and how many products they supply.*/
QUERY:

SELECT s.sname,count(p.product_id) AS product_count FROM suppliers AS s
JOIN product AS p ON s.supplier_id=p.supplier_id
GROUP BY s.supplier_id

/*5.Find all orders and their corresponding shipments status.*/
QUERY:

SELECT  o.order_id,o.status_order,s.status_shipment FROM orders AS o
JOIN shipment AS s ON o.order_id=s.order_id

/*6.Get number of returns by reason*/
QUERY:

SELECT return_reason,count(*) AS total FROM return_order
GROUP BY return_reason

/*7.List of products never ordered.*/
QUERY:

SELECT p.product_id,p.pname FROM product AS p
LEFT JOIN orders AS o ON p.product_id=o.product_id
WHERE o.product_id IS NULL

/*8.List users and their total number of return orders.*/
QUERY:

SELECT u.user_name,count(r.return_id) AS total_returns FROM users AS u
LEFT JOIN return_order AS r ON u.user_id=r.user_id
GROUP BY u.user_id

/*9.Retrive the total numbers of users by role:*/
QUERY:

SELECT role_user,count(*) AS user_count FROM users 
GROUP BY role_user

/*10.List of users who made at least 3 return order:*/
QUERY:

SELECT u.user_id,count(*) AS return_count FROM return_order AS r
JOIN users AS u ON u.user_id=r.user_id
GROUP BY user_id
HAVING return_count>=3

/*11.Total revenue generated per product(price x quatity).*/
QUERY:

SELECT p.product_id,p.pname,sum(o.quantity * p.price) AS total_revenue FROM orders as o
JOIN product AS p ON o.product_id=p.product_id
GROUP BY p.product_id

/*12.Show all orders that were delivered late (delivery_dates.arrival_date)*/
QUERY:

SELECT o.order_id,o.delivery_date, s.arrival_date FROM orders AS o
JOIN shipment AS s ON o.order_id=s.order_id
WHERE o.delivery_date>s.arrival_date

/*13.Monthly order summary .*/
QUERY:

SELECT date_format(order_date,'%Y-%M') AS month,
count(*) AS order_count FROM orders
GROUP BY month
ORDER BY month

/*14.Show the orders that are status with delayed.*/
QUERY:

SELECT * FROM orders WHERE order_id IN(SELECT order_id FROM shipment
WHERE status_shipment='delayed')

/*15.Find products with the most returns.*/
QUERY:

SELECT pname FROM product WHERE product_id=(SELECT product_id FROM return_order 
GROUP BY product_id ORDER BY count(*) DESC LIMIT 1)

/*16.Return orders that are approved and paid via UPI.*/
QUERY:

SELECT * FROM return_order WHERE return_status='approved' AND payment_type='UPI'

/*17.Show shipment that are either pending or delayed.*/
QUERY:

SELECT * FROM shipment WHERE status_shipment ='pending' OR status_shipment='delayed'

/*18.Show orders that are not yet shipped.*/
QUERY:

SELECT * FROM warehouse orders WHERE NOT status_order='shipped'

/*19.Order summary with product and warehouse info.(VIEW)*/
QUERY:

CREATE VIEW order_summary AS 
SELECT
    o.order_id,p.pname ,w.war_name,o.quantity,o.status_order,
    o.order_date,o.delivery_date FROM orders AS o
JOIN product AS p ON o.product_id=p.product_id
JOIN warehouse AS w ON o.warehouse_id=w.warehouse_id    

/*20.Log deleted orders to an qudit table*/
QUERY:

CREATE TABLE order_audit (
  audit_id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT,
  action VARCHAR(20),
  deleted_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

DELIMITER $$

CREATE TRIGGER trg_log_order_delete
AFTER DELETE ON orders
FOR EACH ROW
BEGIN
  INSERT INTO order_audit (order_id, action, deleted_at)
  VALUES (OLD.order_id, 'deleted', NOW());
END$$

DELIMITER ;

/*21.Update order status.*/

DELIMITER $$

CREATE PROCEDURE UpdateOrderStatus(
  IN p_order_id INT,
  IN p_status VARCHAR(30)
)
BEGIN
  UPDATE orders
  SET status_order = p_status
  WHERE order_id = p_order_id;
END $$

DELIMITER ;

CALL UpdateOrderStatus(101, 'Shipped');
