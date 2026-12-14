CREATE TABLE guest (
    guest_email TEXT PRIMARY KEY,
    guest_name  TEXT NOT NULL
);

CREATE TABLE guest_phone (
    guest_email TEXT NOT NULL REFERENCES guest(guest_email),
    phone       TEXT NOT NULL,
    PRIMARY KEY (guest_email, phone)
);

CREATE TABLE chef (
    chef_id   INTEGER PRIMARY KEY,
    chef_name TEXT NOT NULL,
    chef_city TEXT NOT NULL
);

CREATE TABLE class (
    class_id    INTEGER PRIMARY KEY,
    class_title TEXT NOT NULL,
    class_date  DATE NOT NULL,
    price_eur   NUMERIC(8,2) NOT NULL,
    chef_id     INTEGER NOT NULL REFERENCES chef(chef_id)
);

CREATE TABLE booking (
    guest_email TEXT NOT NULL REFERENCES guest(guest_email),
    class_id    INTEGER NOT NULL REFERENCES class(class_id),
    seats       INTEGER NOT NULL,
    booked_on   DATE NOT NULL,
    PRIMARY KEY (guest_email, class_id)
);