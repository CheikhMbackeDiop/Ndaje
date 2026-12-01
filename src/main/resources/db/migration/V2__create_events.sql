-- V2 : lieux, événements et catégories de billets

CREATE TABLE venues (
    id       BIGSERIAL    PRIMARY KEY,
    name     VARCHAR(150) NOT NULL,
    address  VARCHAR(255) NOT NULL,
    city     VARCHAR(100) NOT NULL,
    capacity INTEGER      NOT NULL CHECK (capacity > 0)
);

CREATE TABLE events (
    id          BIGSERIAL     PRIMARY KEY,
    title       VARCHAR(150)  NOT NULL,
    description VARCHAR(2000),
    starts_at   TIMESTAMPTZ   NOT NULL,
    ends_at     TIMESTAMPTZ   NOT NULL,
    status      VARCHAR(20)   NOT NULL CHECK (status IN ('DRAFT', 'PUBLISHED', 'CANCELLED')),
    venue_id    BIGINT        NOT NULL REFERENCES venues (id),
    CHECK (ends_at > starts_at)
);

CREATE TABLE ticket_categories (
    id       BIGSERIAL      PRIMARY KEY,
    name     VARCHAR(50)    NOT NULL,
    price    NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    quantity INTEGER        NOT NULL CHECK (quantity > 0),
    event_id BIGINT         NOT NULL REFERENCES events (id) ON DELETE CASCADE
);

CREATE INDEX idx_events_venue ON events (venue_id);
CREATE INDEX idx_events_starts_at ON events (starts_at);
CREATE INDEX idx_ticket_categories_event ON ticket_categories (event_id);
