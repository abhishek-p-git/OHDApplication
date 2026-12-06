-- ---------------------------------------------------------------------------
-- OHD (Online Home Decor) — MySQL schema
-- Derived from the DAO / RowMapper SQL in src/main/java/com/yash/ohd.
--
--   mysql -u root -p < docs/schema.sql
-- ---------------------------------------------------------------------------

CREATE DATABASE IF NOT EXISTS contactapp;
USE contactapp;

-- role:        1 = ADMIN, 2 = USER (customer), 3 = VENDOR
-- loginStatus: 1 = ACTIVE, 2 = BLOCKED
CREATE TABLE IF NOT EXISTS user (
    userId       INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    phone        VARCHAR(20),
    email        VARCHAR(150),
    address      VARCHAR(255),
    loginName    VARCHAR(50)  NOT NULL UNIQUE,
    password     VARCHAR(100) NOT NULL,
    role         INT          NOT NULL DEFAULT 2,
    loginStatus  INT          NOT NULL DEFAULT 1
);

CREATE TABLE IF NOT EXISTS product (
    productId    INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(150) NOT NULL,
    description  TEXT,
    price        DOUBLE       NOT NULL,
    stock        INT          NOT NULL DEFAULT 0,
    vendor_id    INT,
    imagePath    VARCHAR(255),
    FOREIGN KEY (vendor_id) REFERENCES user(userId)
);

CREATE TABLE IF NOT EXISTS Cart (
    cart_id      INT AUTO_INCREMENT PRIMARY KEY,
    user_id      INT NOT NULL,
    product_id   INT NOT NULL,
    quantity     INT NOT NULL DEFAULT 1,
    FOREIGN KEY (user_id)    REFERENCES user(userId),
    FOREIGN KEY (product_id) REFERENCES product(productId)
);

CREATE TABLE IF NOT EXISTS Orders (
    order_id            INT AUTO_INCREMENT PRIMARY KEY,
    user_id             INT NOT NULL,
    address             VARCHAR(255),
    payment_method      VARCHAR(50),
    total_price         DOUBLE,
    status              VARCHAR(50) DEFAULT 'Pending',
    order_date          TIMESTAMP   DEFAULT CURRENT_TIMESTAMP,
    estimated_delivery  TIMESTAMP   NULL,
    FOREIGN KEY (user_id) REFERENCES user(userId)
);

CREATE TABLE IF NOT EXISTS OrderItems (
    order_item_id  INT AUTO_INCREMENT PRIMARY KEY,
    order_id       INT NOT NULL,
    product_id     INT NOT NULL,
    vendor_id      INT,
    quantity       INT NOT NULL,
    price          DOUBLE NOT NULL,
    FOREIGN KEY (order_id)   REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES product(productId)
);

-- Default admin account (change the password after first login)
INSERT INTO user (name, phone, email, address, loginName, password, role, loginStatus)
SELECT 'Administrator', '0000000000', 'admin@example.com', 'HQ', 'admin', 'admin123', 1, 1
WHERE NOT EXISTS (SELECT 1 FROM user WHERE loginName = 'admin');
