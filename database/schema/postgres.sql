--
-- PostgreSQL database dump
--

-- Dumped from database version 14.9 (Debian 14.9-1.pgdg120+1)
-- Dumped by pg_dump version 15.4

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

DROP DATABASE IF EXISTS rrb;

DROP ROLE IF EXISTS "rrb-meta";

CREATE ROLE "rrb-meta" WITH
  LOGIN
  NOSUPERUSER
  INHERIT
  NOCREATEDB
  NOCREATEROLE
  NOREPLICATION
  PASSWORD 'Nice1234!';

--
-- Name: rrb; Type: DATABASE; Schema: -; Owner: rrb-meta
--
CREATE DATABASE rrb ENCODING = 'UTF8' LOCALE = 'en_US.utf8';

ALTER DATABASE rrb OWNER TO "rrb-meta";

\connect rrb

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: postgres
--

-- *not* creating schema, since initdb creates it


ALTER SCHEMA public OWNER TO postgres;

--
-- Name: insert_player_attributes_row(); Type: FUNCTION; Schema: public; Owner: rrb-meta
--

CREATE FUNCTION public.insert_player_attributes_row() RETURNS trigger
    LANGUAGE plpgsql
AS $$
begin
    insert into player_attributes(identifier)
    values (NEW.identifier);
    return NEW;
end;
$$;


ALTER FUNCTION public.insert_player_attributes_row() OWNER TO "rrb-meta";

--
-- Name: insert_player_config_row(); Type: FUNCTION; Schema: public; Owner: rrb-meta
--

CREATE FUNCTION public.insert_player_config_row() RETURNS trigger
    LANGUAGE plpgsql
AS $$
begin
    insert into player_config(identifier)
    values (NEW.identifier);
    return NEW;
end;
$$;


ALTER FUNCTION public.insert_player_config_row() OWNER TO "rrb-meta";

--
-- Name: insert_player_status_row(); Type: FUNCTION; Schema: public; Owner: rrb-meta
--

CREATE FUNCTION public.insert_player_status_row() RETURNS trigger
    LANGUAGE plpgsql
AS $$
begin
    insert into player_status(identifier)
    values (NEW.identifier);
    return NEW;
end;
$$;


ALTER FUNCTION public.insert_player_status_row() OWNER TO "rrb-meta";

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: player_attributes; Type: TABLE; Schema: public; Owner: rrb-meta
--

CREATE TABLE public.player_attributes (
                                          identifier integer NOT NULL,
                                          rights smallint DEFAULT 0 NOT NULL,
                                          membership boolean DEFAULT false NOT NULL,
                                          run_energy integer DEFAULT 100 NOT NULL
);


ALTER TABLE public.player_attributes OWNER TO "rrb-meta";

--
-- Name: player_attributes_identifier_seq; Type: SEQUENCE; Schema: public; Owner: rrb-meta
--

CREATE SEQUENCE public.player_attributes_identifier_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.player_attributes_identifier_seq OWNER TO "rrb-meta";

--
-- Name: player_attributes_identifier_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rrb-meta
--

ALTER SEQUENCE public.player_attributes_identifier_seq OWNED BY public.player_attributes.identifier;


--
-- Name: player_config; Type: TABLE; Schema: public; Owner: rrb-meta
--

CREATE TABLE public.player_config (
                                      identifier integer NOT NULL,
                                      bank_noted_withdrawal boolean DEFAULT false NOT NULL,
                                      bank_item_swap boolean DEFAULT false,
                                      chat_effects boolean DEFAULT true,
                                      two_mouse_button boolean DEFAULT false
);


ALTER TABLE public.player_config OWNER TO "rrb-meta";

--
-- Name: player_config_identity_seq; Type: SEQUENCE; Schema: public; Owner: rrb-meta
--

CREATE SEQUENCE public.player_config_identity_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.player_config_identity_seq OWNER TO "rrb-meta";

--
-- Name: player_config_identity_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rrb-meta
--

ALTER SEQUENCE public.player_config_identity_seq OWNED BY public.player_config.identifier;


--
-- Name: player_profile; Type: TABLE; Schema: public; Owner: rrb-meta
--

CREATE TABLE public.player_profile (
                                       identifier integer NOT NULL,
                                       username character varying(20) DEFAULT 'player'::character varying NOT NULL,
                                       password text DEFAULT 'passw0rd!'::text NOT NULL,
                                       friends character varying(20)[] DEFAULT (ARRAY[]::character varying[])::character varying(20)[] NOT NULL,
                                       ignores character varying(20)[] DEFAULT (ARRAY[]::character varying[])::character varying(20)[]
);


ALTER TABLE public.player_profile OWNER TO "rrb-meta";

--
-- Name: player_profile_identifier_seq; Type: SEQUENCE; Schema: public; Owner: rrb-meta
--

CREATE SEQUENCE public.player_profile_identifier_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.player_profile_identifier_seq OWNER TO "rrb-meta";

--
-- Name: player_profile_identifier_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rrb-meta
--

ALTER SEQUENCE public.player_profile_identifier_seq OWNED BY public.player_profile.identifier;


--
-- Name: player_status; Type: TABLE; Schema: public; Owner: rrb-meta
--

CREATE TABLE public.player_status (
                                      identifier integer NOT NULL,
                                      banned boolean DEFAULT false NOT NULL,
                                      muted boolean DEFAULT false NOT NULL,
                                      last_login_time timestamp without time zone DEFAULT now() NOT NULL,
                                      last_login_address inet DEFAULT '127.0.0.1'::inet NOT NULL
);


ALTER TABLE public.player_status OWNER TO "rrb-meta";

--
-- Name: player_status_identity_seq; Type: SEQUENCE; Schema: public; Owner: rrb-meta
--

CREATE SEQUENCE public.player_status_identity_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.player_status_identity_seq OWNER TO "rrb-meta";

--
-- Name: player_status_identity_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: rrb-meta
--

ALTER SEQUENCE public.player_status_identity_seq OWNED BY public.player_status.identifier;


--
-- Name: player_attributes identifier; Type: DEFAULT; Schema: public; Owner: rrb-meta
--

ALTER TABLE ONLY public.player_attributes ALTER COLUMN identifier SET DEFAULT nextval('public.player_attributes_identifier_seq'::regclass);


--
-- Name: player_config identifier; Type: DEFAULT; Schema: public; Owner: rrb-meta
--

ALTER TABLE ONLY public.player_config ALTER COLUMN identifier SET DEFAULT nextval('public.player_config_identity_seq'::regclass);


--
-- Name: player_profile identifier; Type: DEFAULT; Schema: public; Owner: rrb-meta
--

ALTER TABLE ONLY public.player_profile ALTER COLUMN identifier SET DEFAULT nextval('public.player_profile_identifier_seq'::regclass);


--
-- Name: player_status identifier; Type: DEFAULT; Schema: public; Owner: rrb-meta
--

ALTER TABLE ONLY public.player_status ALTER COLUMN identifier SET DEFAULT nextval('public.player_status_identity_seq'::regclass);


--
-- Data for Name: player_attributes; Type: TABLE DATA; Schema: public; Owner: rrb-meta
--



--
-- Data for Name: player_config; Type: TABLE DATA; Schema: public; Owner: rrb-meta
--



--
-- Data for Name: player_profile; Type: TABLE DATA; Schema: public; Owner: rrb-meta
--



--
-- Data for Name: player_status; Type: TABLE DATA; Schema: public; Owner: rrb-meta
--



--
-- Name: player_attributes_identifier_seq; Type: SEQUENCE SET; Schema: public; Owner: rrb-meta
--

SELECT pg_catalog.setval('public.player_attributes_identifier_seq', 1, false);


--
-- Name: player_config_identity_seq; Type: SEQUENCE SET; Schema: public; Owner: rrb-meta
--

SELECT pg_catalog.setval('public.player_config_identity_seq', 1, false);


--
-- Name: player_profile_identifier_seq; Type: SEQUENCE SET; Schema: public; Owner: rrb-meta
--

SELECT pg_catalog.setval('public.player_profile_identifier_seq', 2, true);


--
-- Name: player_status_identity_seq; Type: SEQUENCE SET; Schema: public; Owner: rrb-meta
--

SELECT pg_catalog.setval('public.player_status_identity_seq', 1, false);


--
-- Name: player_attributes player_attributes_pk; Type: CONSTRAINT; Schema: public; Owner: rrb-meta
--

ALTER TABLE ONLY public.player_attributes
    ADD CONSTRAINT player_attributes_pk PRIMARY KEY (identifier);


--
-- Name: player_config player_config_pk; Type: CONSTRAINT; Schema: public; Owner: rrb-meta
--

ALTER TABLE ONLY public.player_config
    ADD CONSTRAINT player_config_pk PRIMARY KEY (identifier);


--
-- Name: player_profile player_profile_pk; Type: CONSTRAINT; Schema: public; Owner: rrb-meta
--

ALTER TABLE ONLY public.player_profile
    ADD CONSTRAINT player_profile_pk PRIMARY KEY (identifier);


--
-- Name: player_profile player_profile_pk2; Type: CONSTRAINT; Schema: public; Owner: rrb-meta
--

ALTER TABLE ONLY public.player_profile
    ADD CONSTRAINT player_profile_pk2 UNIQUE (username);


--
-- Name: player_status player_status_pk; Type: CONSTRAINT; Schema: public; Owner: rrb-meta
--

ALTER TABLE ONLY public.player_status
    ADD CONSTRAINT player_status_pk PRIMARY KEY (identifier);


--
-- Name: player_profile_identifier_uindex; Type: INDEX; Schema: public; Owner: rrb-meta
--

CREATE UNIQUE INDEX player_profile_identifier_uindex ON public.player_profile USING btree (identifier DESC);


--
-- Name: player_profile_username_uindex; Type: INDEX; Schema: public; Owner: rrb-meta
--

CREATE UNIQUE INDEX player_profile_username_uindex ON public.player_profile USING btree (username);


--
-- Name: player_profile attributes_after_insert; Type: TRIGGER; Schema: public; Owner: rrb-meta
--

CREATE TRIGGER attributes_after_insert AFTER INSERT ON public.player_profile FOR EACH ROW EXECUTE FUNCTION public.insert_player_attributes_row();


--
-- Name: player_profile config_after_insert; Type: TRIGGER; Schema: public; Owner: rrb-meta
--

CREATE TRIGGER config_after_insert AFTER INSERT ON public.player_profile FOR EACH ROW EXECUTE FUNCTION public.insert_player_config_row();


--
-- Name: player_profile status_after_insert; Type: TRIGGER; Schema: public; Owner: rrb-meta
--

CREATE TRIGGER status_after_insert AFTER INSERT ON public.player_profile FOR EACH ROW EXECUTE FUNCTION public.insert_player_status_row();


--
-- Name: player_attributes player_attributes_player_profile_identifier_fk; Type: FK CONSTRAINT; Schema: public; Owner: rrb-meta
--

ALTER TABLE ONLY public.player_attributes
    ADD CONSTRAINT player_attributes_player_profile_identifier_fk FOREIGN KEY (identifier) REFERENCES public.player_profile(identifier) ON DELETE CASCADE;


--
-- Name: player_config player_config_player_profile_identifier_fk; Type: FK CONSTRAINT; Schema: public; Owner: rrb-meta
--

ALTER TABLE ONLY public.player_config
    ADD CONSTRAINT player_config_player_profile_identifier_fk FOREIGN KEY (identifier) REFERENCES public.player_profile(identifier) ON DELETE CASCADE;


--
-- Name: player_status player_status_player_profile_identifier_fk; Type: FK CONSTRAINT; Schema: public; Owner: rrb-meta
--

ALTER TABLE ONLY public.player_status
    ADD CONSTRAINT player_status_player_profile_identifier_fk FOREIGN KEY (identifier) REFERENCES public.player_profile(identifier) ON DELETE CASCADE;


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: postgres
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;
GRANT ALL ON SCHEMA public TO PUBLIC;


--
-- PostgreSQL database dump complete
--