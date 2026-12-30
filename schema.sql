-- Made-up online shop schema for practice (PostgreSQL).

CREATE TABLE customers (
    id          BIGSERIAL PRIMARY KEY,
    name        TEXT        NOT NULL,
    email       TEXT        NOT NULL UNIQUE,
    city        TEXT,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE products (
    id        BIGSERIAL PRIMARY KEY,
    name      TEXT           NOT NULL,
    category  TEXT           NOT NULL,
    price     NUMERIC(10, 2) NOT NULL CHECK (price >= 0)
);

CREATE TABLE orders (
    id           BIGSERIAL PRIMARY KEY,
    customer_id  BIGINT      NOT NULL REFERENCES customers (id),
    state        TEXT        NOT NULL DEFAULT 'pending'
                 CHECK (state IN ('pending', 'paid', 'shipped', 'cancelled')),
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE order_items (
    order_id    BIGINT         NOT NULL REFERENCES orders (id) ON DELETE CASCADE,
    product_id  BIGINT         NOT NULL REFERENCES products (id),
    quantity    INT            NOT NULL CHECK (quantity > 0),
    unit_price  NUMERIC(10, 2) NOT NULL,
    PRIMARY KEY (order_id, product_id)
);

-- Indexes for the usual lookups: orders of a customer, recent orders by state.
CREATE INDEX idx_orders_customer ON orders (customer_id);
CREATE INDEX idx_orders_state_created ON orders (state, created_at);

-- Sample data
INSERT INTO customers (name, email, city) VALUES
    ('Ada',   'ada@example.com',   'Istanbul'),
    ('Berk',  'berk@example.com',  'Ankara'),
    ('Ceren', 'ceren@example.com', 'Istanbul'),
    ('Deniz', 'deniz@example.com', NULL);

INSERT INTO products (name, category, price) VALUES
    ('Keyboard', 'accessories', 45.00),
    ('Mouse',    'accessories', 20.00),
    ('Monitor',  'displays',   180.00),
    ('Cable',    'accessories',  5.50);

INSERT INTO orders (customer_id, state, created_at) VALUES
    (1, 'paid',      now() - interval '5 days'),
    (1, 'shipped',   now() - interval '2 days'),
    (2, 'pending',   now() - interval '1 day'),
    (3, 'cancelled', now() - interval '3 days'),
    (3, 'paid',      now() - interval '1 hour');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 1, 45.00), (1, 2, 2, 20.00),
    (2, 3, 1, 180.00),
    (3, 4, 10, 5.50),
    (4, 1, 1, 45.00),
    (5, 3, 2, 180.00), (5, 2, 1, 20.00);
