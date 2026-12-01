-- MPD - Atelier Phénix (SQLite)
-- Une table par entité et une table d'association pour USES (N,N).
PRAGMA foreign_keys = ON;

CREATE TABLE customer (
    customer_id INTEGER PRIMARY KEY AUTOINCREMENT,
    last_name   TEXT NOT NULL,
    first_name  TEXT NOT NULL,
    phone       TEXT NOT NULL
);

CREATE TABLE supplier (
    supplier_id INTEGER PRIMARY KEY AUTOINCREMENT,
    name        TEXT NOT NULL UNIQUE,
    phone       TEXT
);

CREATE TABLE technician (
    technician_id INTEGER PRIMARY KEY AUTOINCREMENT,
    last_name     TEXT NOT NULL,
    first_name    TEXT NOT NULL
);

CREATE TABLE spare_part (
    spare_part_id  INTEGER PRIMARY KEY AUTOINCREMENT,
    name           TEXT    NOT NULL,
    -- Règle 8 : le stock d'une pièce ne peut pas devenir négatif.
    stock_quantity INTEGER NOT NULL DEFAULT 0 CHECK (stock_quantity >= 0),
    -- Règle 9 : chaque pièce a exactement un fournisseur attitré.
    supplier_id    INTEGER NOT NULL,
    FOREIGN KEY (supplier_id) REFERENCES supplier (supplier_id)
);

CREATE TABLE device (
    device_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    brand       TEXT NOT NULL,
    model       TEXT NOT NULL,
    imei        TEXT UNIQUE,
    -- Règle 1 : un appareil appartient à un seul client (donc client obligatoire).
    customer_id INTEGER NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
);

CREATE TABLE repair_ticket (
    ticket_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    created_at     TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    issue          TEXT NOT NULL,
    -- Règle 4 : statuts autorisés uniquement.
    status         TEXT NOT NULL DEFAULT 'deposited'
                   CHECK (status IN ('deposited', 'diagnosed', 'waiting_part',
                                     'repairing', 'ready', 'returned')),
    -- Règle 5 : le devis, lorsqu'il existe, a un montant positif ou nul.
    quote_amount   REAL CHECK (quote_amount IS NULL OR quote_amount >= 0),
    -- Règle 5 : le devis est accepté (1), refusé (0) ou pas encore rendu (NULL).
    quote_accepted INTEGER CHECK (quote_accepted IN (0, 1)),
    -- Règle 6 : forfait de diagnostic fictif fixé à 19 €.
    diagnostic_fee REAL CHECK (diagnostic_fee IS NULL OR diagnostic_fee = 19),
    -- Règle 2 : un ticket concerne un seul appareil.
    device_id      INTEGER NOT NULL,
    -- Règle 3 : un ticket est confié à au plus un technicien (NULL = il attend).
    technician_id  INTEGER,
    -- Règle 5 : la réparation ne commence qu'après acceptation du devis.
    CHECK (status NOT IN ('repairing', 'ready') OR COALESCE(quote_accepted, 0) = 1),
    FOREIGN KEY (device_id)     REFERENCES device (device_id),
    FOREIGN KEY (technician_id) REFERENCES technician (technician_id)
);

CREATE TABLE ticket_part (
    ticket_id     INTEGER NOT NULL,
    spare_part_id INTEGER NOT NULL,
    -- Règle 7 : la quantité utilisée d'une pièce est strictement positive.
    quantity      INTEGER NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (ticket_id, spare_part_id),
    FOREIGN KEY (ticket_id)     REFERENCES repair_ticket (ticket_id),
    FOREIGN KEY (spare_part_id) REFERENCES spare_part (spare_part_id)
);
