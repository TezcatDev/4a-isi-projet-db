CREATE TABLE users (
id INTEGER PRIMARY KEY AUTOINCREMENT,
name TEXT NOT NULL UNIQUE,
hashed_pw TEXT NOT NULL,
admin INTEGER NOT NULL DEFAULT 0,
blocked INTEGER NOT NULL DEFAULT 0,
CONSTRAINT users_admin CHECK (admin = 0 OR admin = 1),
CONSTRAINT users_blocked CHECK (blocked = 0 OR blocked = 1)
);


CREATE TABLE closure (
id INTEGER PRIMARY KEY AUTOINCREMENT,
start_date TEXT NOT NULL,
end_date TEXT NOT NULL,
id_admin INTEGER NOT NULL,
reason TEXT,
CONSTRAINT closure_dates CHECK (end_date >= start_date),
CONSTRAINT fk_closure_user FOREIGN KEY (id_admin) REFERENCES users(id) ON UPDATE CASCADE ON DELETE RESTRICT
);


CREATE TABLE product (
id INTEGER PRIMARY KEY AUTOINCREMENT,
name TEXT NOT NULL,
description TEXT,
quantity INTEGER NOT NULL DEFAULT 0,
price INTEGER NOT NULL DEFAULT 0,
available INTEGER NOT NULL DEFAULT 1,
CONSTRAINT product_quantity CHECK (quantity >= 0),
CONSTRAINT product_price CHECK (price >= 0),
CONSTRAINT product_available CHECK (available = 0 OR available = 1)
);


CREATE TABLE menu (
id INTEGER PRIMARY KEY AUTOINCREMENT,
name TEXT NOT NULL,
description TEXT,
quantity INTEGER NOT NULL DEFAULT 0,
price INTEGER NOT NULL DEFAULT 0,
CONSTRAINT menu_quantity CHECK (quantity >= 0),
CONSTRAINT menu_price CHECK (price >= 0)
);


CREATE TABLE availability (
id INTEGER PRIMARY KEY AUTOINCREMENT,
id_menu INTEGER NOT NULL,
start_date TEXT NOT NULL,
end_date TEXT NOT NULL,
weekday INTEGER NOT NULL,
CONSTRAINT availability_dates CHECK (end_date >= start_date),
CONSTRAINT availability_weekday CHECK (weekday BETWEEN 1 AND 7),
CONSTRAINT fk_availability_menu FOREIGN KEY (id_menu) REFERENCES menu(id) ON UPDATE CASCADE ON DELETE CASCADE
);


CREATE TABLE menu_product (
id_menu INTEGER NOT NULL,
id_product INTEGER NOT NULL,
quantity INTEGER NOT NULL DEFAULT 1,
PRIMARY KEY (id_menu, id_product),
CONSTRAINT menu_product_quantity CHECK (quantity > 0),
CONSTRAINT fk_menu_product_menu FOREIGN KEY (id_menu) REFERENCES menu(id) ON UPDATE CASCADE ON DELETE CASCADE,
CONSTRAINT fk_menu_product_product FOREIGN KEY (id_product) REFERENCES product(id) ON UPDATE CASCADE ON DELETE RESTRICT
);


CREATE TABLE orders (
id INTEGER PRIMARY KEY AUTOINCREMENT,
recovered INTEGER NOT NULL DEFAULT 0,
order_date TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
pickup_date TEXT NOT NULL,
recovered_date TEXT NULL,
id_user INTEGER NOT NULL,
price INTEGER NOT NULL DEFAULT 0,
CONSTRAINT orders_price CHECK (price >= 0),
CONSTRAINT orders_pickup CHECK (pickup_date >= order_date),
CONSTRAINT fk_orders_user FOREIGN KEY (id_user) REFERENCES users(id) ON UPDATE CASCADE ON DELETE RESTRICT,
CONSTRAINT orders_recovered CHECK (recovered = 0 OR recovered = 1)
);


CREATE TABLE orders_menu (
id_order INTEGER NOT NULL,
id_menu INTEGER NOT NULL,
quantity INTEGER NOT NULL DEFAULT 1,
price INTEGER NOT NULL DEFAULT 0,
PRIMARY KEY (id_order, id_menu),
CONSTRAINT orders_menu_quantity CHECK (quantity > 0),
CONSTRAINT orders_menu_price CHECK (price >= 0),
CONSTRAINT fk_orders_menu_order FOREIGN KEY (id_order) REFERENCES orders(id) ON UPDATE CASCADE ON DELETE CASCADE,
CONSTRAINT fk_orders_menu_menu FOREIGN KEY (id_menu) REFERENCES menu(id) ON UPDATE CASCADE ON DELETE RESTRICT
);


CREATE TABLE orders_product (
id_order INTEGER NOT NULL,
id_product INTEGER NOT NULL,
quantity INTEGER NOT NULL DEFAULT 1,
price INTEGER NOT NULL DEFAULT 0,
PRIMARY KEY (id_order, id_product),
CONSTRAINT orders_product_quantity CHECK (quantity > 0),
CONSTRAINT orders_product_price CHECK (price >= 0),
CONSTRAINT fk_orders_product_order FOREIGN KEY (id_order) REFERENCES orders(id) ON UPDATE CASCADE ON DELETE CASCADE,
CONSTRAINT fk_orders_product_product FOREIGN KEY (id_product) REFERENCES product(id) ON UPDATE CASCADE ON DELETE RESTRICT
);
