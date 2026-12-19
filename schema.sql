-- Music Store Database Schema (PostgreSQL 12+)
-- Column names and order match the CSV files in ./dataset/.
-- Note: The legacy pgAdmin dump (music_store_db_backup) uses `birth_date` on
-- `employee` and `billing_postal` on `invoice`, plus VARCHAR IDs and CHAR names.

BEGIN;

CREATE TABLE public.artist (
    artist_id integer NOT NULL,
    name character varying(150) NOT NULL,
    PRIMARY KEY (artist_id)
);

CREATE TABLE public.album (
    album_id integer NOT NULL,
    title character varying(150) NOT NULL,
    artist_id integer NOT NULL,
    PRIMARY KEY (album_id)
);

CREATE TABLE public.employee (
    employee_id integer NOT NULL,
    last_name character varying(50) NOT NULL,
    first_name character varying(50) NOT NULL,
    title character varying(100),
    reports_to integer,
    levels character varying(10),
    birthdate timestamp without time zone,
    hire_date timestamp without time zone,
    address character varying(120),
    city character varying(50),
    state character varying(50),
    country character varying(50),
    postal_code character varying(30),
    phone character varying(30),
    fax character varying(30),
    email character varying(100),
    PRIMARY KEY (employee_id)
);

CREATE TABLE public.customer (
    customer_id integer NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    company character varying(150),
    address character varying(250),
    city character varying(50),
    state character varying(50),
    country character varying(50),
    postal_code character varying(30),
    phone character varying(30),
    fax character varying(30),
    email character varying(100) NOT NULL,
    support_rep_id integer,
    PRIMARY KEY (customer_id)
);

CREATE TABLE public.genre (
    genre_id integer NOT NULL,
    name character varying(50) NOT NULL,
    PRIMARY KEY (genre_id)
);

CREATE TABLE public.media_type (
    media_type_id integer NOT NULL,
    name character varying(50) NOT NULL,
    PRIMARY KEY (media_type_id)
);

CREATE TABLE public.track (
    track_id integer NOT NULL,
    name character varying(250) NOT NULL,
    album_id integer,
    media_type_id integer NOT NULL,
    genre_id integer,
    composer character varying(250),
    milliseconds bigint NOT NULL,
    bytes integer,
    unit_price numeric(10, 2) NOT NULL,
    PRIMARY KEY (track_id)
);

CREATE TABLE public.invoice (
    invoice_id integer NOT NULL,
    customer_id integer NOT NULL,
    invoice_date timestamp without time zone NOT NULL,
    billing_address character varying(120),
    billing_city character varying(50),
    billing_state character varying(50),
    billing_country character varying(50),
    billing_postal_code character varying(30),
    total numeric(10, 2) NOT NULL,
    PRIMARY KEY (invoice_id)
);

CREATE TABLE public.invoice_line (
    invoice_line_id integer NOT NULL,
    invoice_id integer NOT NULL,
    track_id integer NOT NULL,
    unit_price numeric(10, 2) NOT NULL,
    quantity integer NOT NULL,
    PRIMARY KEY (invoice_line_id)
);

CREATE TABLE public.playlist (
    playlist_id integer NOT NULL,
    name character varying(100) NOT NULL,
    PRIMARY KEY (playlist_id)
);

CREATE TABLE public.playlist_track (
    playlist_id integer NOT NULL,
    track_id integer NOT NULL,
    PRIMARY KEY (playlist_id, track_id)
);

ALTER TABLE public.album
    ADD CONSTRAINT fk_album_artist
    FOREIGN KEY (artist_id) REFERENCES public.artist (artist_id)
    ON DELETE CASCADE;

ALTER TABLE public.customer
    ADD CONSTRAINT fk_customer_support_rep
    FOREIGN KEY (support_rep_id) REFERENCES public.employee (employee_id)
    ON DELETE SET NULL;

-- Deferred so employee.csv can be imported cleanly even though row 1 reports to row 9.
ALTER TABLE public.employee
    ADD CONSTRAINT fk_employee_reports_to
    FOREIGN KEY (reports_to) REFERENCES public.employee (employee_id)
    ON DELETE SET NULL
    DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE public.invoice
    ADD CONSTRAINT fk_invoice_customer
    FOREIGN KEY (customer_id) REFERENCES public.customer (customer_id)
    ON DELETE CASCADE;

ALTER TABLE public.invoice_line
    ADD CONSTRAINT fk_invoice_line_invoice
    FOREIGN KEY (invoice_id) REFERENCES public.invoice (invoice_id)
    ON DELETE CASCADE;

ALTER TABLE public.invoice_line
    ADD CONSTRAINT fk_invoice_line_track
    FOREIGN KEY (track_id) REFERENCES public.track (track_id)
    ON DELETE CASCADE;

ALTER TABLE public.playlist_track
    ADD CONSTRAINT fk_playlist_track_playlist
    FOREIGN KEY (playlist_id) REFERENCES public.playlist (playlist_id)
    ON DELETE CASCADE;

ALTER TABLE public.playlist_track
    ADD CONSTRAINT fk_playlist_track_track
    FOREIGN KEY (track_id) REFERENCES public.track (track_id)
    ON DELETE CASCADE;

ALTER TABLE public.track
    ADD CONSTRAINT fk_track_album
    FOREIGN KEY (album_id) REFERENCES public.album (album_id)
    ON DELETE CASCADE;

ALTER TABLE public.track
    ADD CONSTRAINT fk_track_genre
    FOREIGN KEY (genre_id) REFERENCES public.genre (genre_id)
    ON DELETE SET NULL;

ALTER TABLE public.track
    ADD CONSTRAINT fk_track_media_type
    FOREIGN KEY (media_type_id) REFERENCES public.media_type (media_type_id)
    ON DELETE CASCADE;

COMMIT;
