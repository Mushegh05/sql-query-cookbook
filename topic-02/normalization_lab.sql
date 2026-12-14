CREATE DATABASE normalization_lab;
\c normalization_lab

CREATE TABLE booking_raw (
    guest_email  TEXT NOT NULL,
    guest_name   TEXT NOT NULL,
    guest_phones TEXT NOT NULL,
    class_id     INTEGER NOT NULL,
    class_title  TEXT NOT NULL,
    class_date   DATE NOT NULL,
    price_eur    NUMERIC(8,2) NOT NULL,
    chef_id      INTEGER NOT NULL,
    chef_name    TEXT NOT NULL,
    chef_city    TEXT NOT NULL,
    seats        INTEGER NOT NULL,
    booked_on    DATE NOT NULL,
    PRIMARY KEY (guest_email, class_id)
);

INSERT INTO booking_raw VALUES
('ani@example.com',   'Ani Hakobyan',    '091-111111, 055-222222', 1, 'Pasta from scratch', '2026-12-10', 45.00, 1, 'Marco Rossi',   'Rome',  2, '2026-11-20'),
('ani@example.com',   'Ani Hakobyan',    '091-111111, 055-222222', 2, 'Sourdough basics',   '2026-12-12', 38.00, 2, 'Elena Petrova', 'Sofia', 1, '2026-11-21'),
('davit@example.com', 'Davit Sargsyan',  '077-333333',             1, 'Pasta from scratch', '2026-12-10', 45.00, 1, 'Marco Rossi',   'Rome',  1, '2026-11-22'),
('davit@example.com', 'Davit Sargsyan',  '077-333333',             3, 'Knife skills',       '2026-12-15', 30.00, 1, 'Marco Rossi',   'Rome',  1, '2026-11-24'),
('lilit@example.com', 'Lilit Avetisyan', '093-444444, 099-555555', 1, 'Pasta from scratch', '2026-12-10', 45.00, 1, 'Marco Rossi',   'Rome',  3, '2026-11-23'),
('lilit@example.com', 'Lilit Avetisyan', '093-444444, 099-555555', 2, 'Sourdough basics',   '2026-12-12', 38.00, 2, 'Elena Petrova', 'Sofia', 2, '2026-11-23');