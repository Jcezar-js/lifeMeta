CREATE TABLE account (
    id       INTEGER PRIMARY KEY AUTOINCREMENT,
    name     TEXT NOT NULL,
    type     TEXT NOT NULL CHECK (type IN ('CHECKING', 'SAVINGS', 'CREDIT_CARD')),
    currency TEXT NOT NULL DEFAULT 'BRL'
);

CREATE TABLE category (
    id        INTEGER PRIMARY KEY AUTOINCREMENT,
    name      TEXT NOT NULL,
    parent_id INTEGER REFERENCES category (id)
);

-- Imutável após importação: só category_id pode mudar (regra de negócio #2)
CREATE TABLE transactions (
    id              INTEGER PRIMARY KEY AUTOINCREMENT,
    account_id      INTEGER NOT NULL REFERENCES account (id),
    amount          REAL    NOT NULL,
    date            TEXT    NOT NULL,  -- formato ISO-8601: YYYY-MM-DD
    raw_description TEXT    NOT NULL,
    category_id     INTEGER REFERENCES category (id)
);

CREATE TABLE budget (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    category_id  INTEGER NOT NULL REFERENCES category (id),
    period_start TEXT    NOT NULL,  -- ISO-8601
    period_end   TEXT    NOT NULL,
    limit_amount REAL    NOT NULL
);

-- cost é obrigatório: objetivo sem custo não existe (regra de negócio #1)
CREATE TABLE objective (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    name        TEXT NOT NULL,
    description TEXT,
    cost        REAL NOT NULL,
    deadline    TEXT NOT NULL  -- ISO-8601
);

CREATE TABLE key_result (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    objective_id INTEGER NOT NULL REFERENCES objective (id),
    description  TEXT    NOT NULL,
    deadline     TEXT    NOT NULL,
    target_value REAL    NOT NULL,
    unit         TEXT    NOT NULL
);

CREATE TABLE shopping_list (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    name         TEXT    NOT NULL,
    category_id  INTEGER REFERENCES category (id),
    period_start TEXT    NOT NULL,
    period_end   TEXT    NOT NULL
);

-- price pode ser zero: item planejado ainda não comprado (regra de negócio #4)
CREATE TABLE shopping_item (
    id               INTEGER PRIMARY KEY AUTOINCREMENT,
    shopping_list_id INTEGER NOT NULL REFERENCES shopping_list (id),
    name             TEXT    NOT NULL,
    price            REAL    NOT NULL DEFAULT 0,
    checked          INTEGER NOT NULL DEFAULT 0  -- 0 = false, 1 = true
);
