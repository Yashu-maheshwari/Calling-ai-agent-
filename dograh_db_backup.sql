--
-- PostgreSQL database dump
--

\restrict 8YPvDbXOYY2mXU1QwwZbepSG2fNIiiumAijNptYOlpDsNfUhaLjTsG0fveAQXTY

-- Dumped from database version 17.11 (Debian 17.11-1.pgdg12+2)
-- Dumped by pg_dump version 17.11 (Debian 17.11-1.pgdg12+2)

-- Started on 2026-08-24 16:39:39 UTC

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 2 (class 3079 OID 17172)
-- Name: vector; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;


--
-- TOC entry 4088 (class 0 OID 0)
-- Dependencies: 2
-- Name: EXTENSION vector; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION vector IS 'vector data type and ivfflat and hnsw access methods';


--
-- TOC entry 1052 (class 1247 OID 16695)
-- Name: campaign_state; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.campaign_state AS ENUM (
    'created',
    'syncing',
    'running',
    'paused',
    'completed',
    'failed'
);


ALTER TYPE public.campaign_state OWNER TO postgres;

--
-- TOC entry 1106 (class 1247 OID 17501)
-- Name: document_processing_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.document_processing_status AS ENUM (
    'pending',
    'processing',
    'completed',
    'failed'
);


ALTER TYPE public.document_processing_status OWNER TO postgres;

--
-- TOC entry 1115 (class 1247 OID 17566)
-- Name: queued_run_state; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.queued_run_state AS ENUM (
    'queued',
    'processed',
    'processing',
    'failed'
);


ALTER TYPE public.queued_run_state OWNER TO postgres;

--
-- TOC entry 1043 (class 1247 OID 16639)
-- Name: quota_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.quota_type AS ENUM (
    'monthly',
    'annual'
);


ALTER TYPE public.quota_type OWNER TO postgres;

--
-- TOC entry 1118 (class 1247 OID 17659)
-- Name: recording_storage_backend; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.recording_storage_backend AS ENUM (
    's3',
    'minio'
);


ALTER TYPE public.recording_storage_backend OWNER TO postgres;

--
-- TOC entry 1067 (class 1247 OID 16839)
-- Name: storage_backend; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.storage_backend AS ENUM (
    's3',
    'minio'
);


ALTER TYPE public.storage_backend OWNER TO postgres;

--
-- TOC entry 1130 (class 1247 OID 17888)
-- Name: tool_category; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.tool_category AS ENUM (
    'http_api',
    'end_call',
    'transfer_call',
    'calculator',
    'native',
    'integration',
    'mcp'
);


ALTER TYPE public.tool_category OWNER TO postgres;

--
-- TOC entry 1091 (class 1247 OID 17068)
-- Name: tool_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.tool_status AS ENUM (
    'active',
    'archived',
    'draft'
);


ALTER TYPE public.tool_status OWNER TO postgres;

--
-- TOC entry 1079 (class 1247 OID 17007)
-- Name: trigger_state; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.trigger_state AS ENUM (
    'active',
    'archived'
);


ALTER TYPE public.trigger_state OWNER TO postgres;

--
-- TOC entry 1085 (class 1247 OID 17033)
-- Name: webhook_credential_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.webhook_credential_type AS ENUM (
    'none',
    'api_key',
    'bearer_token',
    'basic_auth',
    'custom_header'
);


ALTER TYPE public.webhook_credential_type OWNER TO postgres;

--
-- TOC entry 1139 (class 1247 OID 17964)
-- Name: webhook_delivery_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.webhook_delivery_status AS ENUM (
    'pending',
    'succeeded',
    'dead_letter'
);


ALTER TYPE public.webhook_delivery_status OWNER TO postgres;

--
-- TOC entry 1097 (class 1247 OID 17140)
-- Name: workflow_call_type; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.workflow_call_type AS ENUM (
    'inbound',
    'outbound'
);


ALTER TYPE public.workflow_call_type OWNER TO postgres;

--
-- TOC entry 1076 (class 1247 OID 16998)
-- Name: workflow_run_state; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.workflow_run_state AS ENUM (
    'initialized',
    'running',
    'completed'
);


ALTER TYPE public.workflow_run_state OWNER TO postgres;

--
-- TOC entry 1061 (class 1247 OID 16805)
-- Name: workflow_status; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.workflow_status AS ENUM (
    'active',
    'archived'
);


ALTER TYPE public.workflow_status OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 251 (class 1259 OID 17012)
-- Name: agent_triggers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.agent_triggers (
    id integer NOT NULL,
    trigger_path character varying(36) NOT NULL,
    workflow_id integer NOT NULL,
    organization_id integer NOT NULL,
    state public.trigger_state DEFAULT 'active'::public.trigger_state NOT NULL,
    created_at timestamp with time zone
);


ALTER TABLE public.agent_triggers OWNER TO postgres;

--
-- TOC entry 250 (class 1259 OID 17011)
-- Name: agent_triggers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.agent_triggers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.agent_triggers_id_seq OWNER TO postgres;

--
-- TOC entry 4089 (class 0 OID 0)
-- Dependencies: 250
-- Name: agent_triggers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.agent_triggers_id_seq OWNED BY public.agent_triggers.id;


--
-- TOC entry 218 (class 1259 OID 16388)
-- Name: alembic_version; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.alembic_version (
    version_num character varying(32) NOT NULL
);


ALTER TABLE public.alembic_version OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 16815)
-- Name: api_keys; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.api_keys (
    id integer NOT NULL,
    organization_id integer NOT NULL,
    name character varying NOT NULL,
    key_hash character varying NOT NULL,
    key_prefix character varying NOT NULL,
    is_active boolean NOT NULL,
    created_by integer,
    last_used_at timestamp with time zone,
    created_at timestamp with time zone,
    archived_at timestamp with time zone
);


ALTER TABLE public.api_keys OWNER TO postgres;

--
-- TOC entry 244 (class 1259 OID 16814)
-- Name: api_keys_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.api_keys_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.api_keys_id_seq OWNER TO postgres;

--
-- TOC entry 4090 (class 0 OID 0)
-- Dependencies: 244
-- Name: api_keys_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.api_keys_id_seq OWNED BY public.api_keys.id;


--
-- TOC entry 241 (class 1259 OID 16706)
-- Name: campaigns; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.campaigns (
    id integer NOT NULL,
    name character varying NOT NULL,
    organization_id integer NOT NULL,
    workflow_id integer NOT NULL,
    created_by integer NOT NULL,
    source_type character varying NOT NULL,
    source_id character varying NOT NULL,
    state public.campaign_state NOT NULL,
    total_rows integer,
    processed_rows integer NOT NULL,
    failed_rows integer NOT NULL,
    created_at timestamp with time zone,
    started_at timestamp with time zone,
    completed_at timestamp with time zone,
    updated_at timestamp with time zone,
    rate_limit_per_second integer NOT NULL,
    max_retries integer NOT NULL,
    source_sync_status character varying NOT NULL,
    source_last_synced_at timestamp with time zone,
    source_sync_error character varying,
    retry_config json DEFAULT '{"enabled": true, "max_retries": 2, "retry_on_busy": true, "retry_on_no_answer": true, "retry_on_voicemail": true, "retry_delay_seconds": 120}'::jsonb NOT NULL,
    last_batch_scheduled_at timestamp with time zone,
    last_activity_at timestamp with time zone,
    orchestrator_metadata json DEFAULT '{}'::json NOT NULL,
    telephony_configuration_id integer,
    logs json DEFAULT '[]'::json NOT NULL
);


ALTER TABLE public.campaigns OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 16705)
-- Name: campaigns_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.campaigns_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.campaigns_id_seq OWNER TO postgres;

--
-- TOC entry 4091 (class 0 OID 0)
-- Dependencies: 240
-- Name: campaigns_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.campaigns_id_seq OWNED BY public.campaigns.id;


--
-- TOC entry 249 (class 1259 OID 16922)
-- Name: embed_sessions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.embed_sessions (
    id integer NOT NULL,
    session_token character varying(255) NOT NULL,
    embed_token_id integer NOT NULL,
    workflow_run_id integer,
    client_ip character varying(45),
    user_agent character varying(500),
    origin character varying(255),
    created_at timestamp with time zone,
    expires_at timestamp with time zone NOT NULL
);


ALTER TABLE public.embed_sessions OWNER TO postgres;

--
-- TOC entry 248 (class 1259 OID 16921)
-- Name: embed_sessions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.embed_sessions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.embed_sessions_id_seq OWNER TO postgres;

--
-- TOC entry 4092 (class 0 OID 0)
-- Dependencies: 248
-- Name: embed_sessions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.embed_sessions_id_seq OWNED BY public.embed_sessions.id;


--
-- TOC entry 247 (class 1259 OID 16894)
-- Name: embed_tokens; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.embed_tokens (
    id integer NOT NULL,
    token character varying(255) NOT NULL,
    workflow_id integer NOT NULL,
    organization_id integer NOT NULL,
    allowed_domains json,
    settings json,
    is_active boolean NOT NULL,
    usage_limit integer,
    usage_count integer NOT NULL,
    expires_at timestamp with time zone,
    created_at timestamp with time zone,
    created_by integer NOT NULL,
    updated_at timestamp with time zone
);


ALTER TABLE public.embed_tokens OWNER TO postgres;

--
-- TOC entry 246 (class 1259 OID 16893)
-- Name: embed_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.embed_tokens_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.embed_tokens_id_seq OWNER TO postgres;

--
-- TOC entry 4093 (class 0 OID 0)
-- Dependencies: 246
-- Name: embed_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.embed_tokens_id_seq OWNED BY public.embed_tokens.id;


--
-- TOC entry 253 (class 1259 OID 17044)
-- Name: external_credentials; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.external_credentials (
    id integer NOT NULL,
    credential_uuid character varying(36) NOT NULL,
    organization_id integer NOT NULL,
    name character varying NOT NULL,
    description character varying,
    credential_type public.webhook_credential_type NOT NULL,
    credential_data json NOT NULL,
    created_by integer NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    is_active boolean NOT NULL
);


ALTER TABLE public.external_credentials OWNER TO postgres;

--
-- TOC entry 252 (class 1259 OID 17043)
-- Name: external_credentials_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.external_credentials_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.external_credentials_id_seq OWNER TO postgres;

--
-- TOC entry 4094 (class 0 OID 0)
-- Dependencies: 252
-- Name: external_credentials_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.external_credentials_id_seq OWNED BY public.external_credentials.id;


--
-- TOC entry 268 (class 1259 OID 17936)
-- Name: folders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.folders (
    id integer NOT NULL,
    organization_id integer NOT NULL,
    name character varying NOT NULL,
    created_at timestamp with time zone
);


ALTER TABLE public.folders OWNER TO postgres;

--
-- TOC entry 267 (class 1259 OID 17935)
-- Name: folders_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.folders_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.folders_id_seq OWNER TO postgres;

--
-- TOC entry 4095 (class 0 OID 0)
-- Dependencies: 267
-- Name: folders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.folders_id_seq OWNED BY public.folders.id;


--
-- TOC entry 233 (class 1259 OID 16552)
-- Name: integrations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.integrations (
    id integer NOT NULL,
    integration_id character varying NOT NULL,
    organization_id integer NOT NULL,
    is_active boolean NOT NULL,
    created_at timestamp with time zone,
    created_by integer,
    provider character varying NOT NULL,
    connection_details json NOT NULL,
    action character varying NOT NULL
);


ALTER TABLE public.integrations OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 16551)
-- Name: integrations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.integrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.integrations_id_seq OWNER TO postgres;

--
-- TOC entry 4096 (class 0 OID 0)
-- Dependencies: 232
-- Name: integrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.integrations_id_seq OWNED BY public.integrations.id;


--
-- TOC entry 259 (class 1259 OID 17535)
-- Name: knowledge_base_chunks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.knowledge_base_chunks (
    id integer NOT NULL,
    document_id integer NOT NULL,
    organization_id integer NOT NULL,
    chunk_text text NOT NULL,
    contextualized_text text,
    chunk_index integer NOT NULL,
    chunk_metadata json NOT NULL,
    embedding_model character varying(200) NOT NULL,
    embedding_dimension integer NOT NULL,
    embedding public.vector(1536),
    token_count integer,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.knowledge_base_chunks OWNER TO postgres;

--
-- TOC entry 258 (class 1259 OID 17534)
-- Name: knowledge_base_chunks_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.knowledge_base_chunks_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.knowledge_base_chunks_id_seq OWNER TO postgres;

--
-- TOC entry 4097 (class 0 OID 0)
-- Dependencies: 258
-- Name: knowledge_base_chunks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.knowledge_base_chunks_id_seq OWNED BY public.knowledge_base_chunks.id;


--
-- TOC entry 257 (class 1259 OID 17510)
-- Name: knowledge_base_documents; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.knowledge_base_documents (
    id integer NOT NULL,
    document_uuid character varying(36) NOT NULL,
    organization_id integer NOT NULL,
    filename character varying(500) NOT NULL,
    file_size_bytes integer,
    file_hash character varying(64),
    mime_type character varying(100),
    source_url character varying,
    total_chunks integer NOT NULL,
    processing_status public.document_processing_status DEFAULT 'pending'::public.document_processing_status NOT NULL,
    processing_error text,
    docling_metadata json NOT NULL,
    custom_metadata json NOT NULL,
    created_by integer NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    is_active boolean NOT NULL,
    archived_at timestamp with time zone,
    retrieval_mode character varying(20) DEFAULT 'chunked'::character varying NOT NULL,
    full_text text
);


ALTER TABLE public.knowledge_base_documents OWNER TO postgres;

--
-- TOC entry 256 (class 1259 OID 17509)
-- Name: knowledge_base_documents_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.knowledge_base_documents_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.knowledge_base_documents_id_seq OWNER TO postgres;

--
-- TOC entry 4098 (class 0 OID 0)
-- Dependencies: 256
-- Name: knowledge_base_documents_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.knowledge_base_documents_id_seq OWNED BY public.knowledge_base_documents.id;


--
-- TOC entry 239 (class 1259 OID 16677)
-- Name: organization_configurations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.organization_configurations (
    id integer NOT NULL,
    organization_id integer NOT NULL,
    key character varying NOT NULL,
    value json NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    last_validated_at timestamp with time zone
);


ALTER TABLE public.organization_configurations OWNER TO postgres;

--
-- TOC entry 238 (class 1259 OID 16676)
-- Name: organization_configurations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.organization_configurations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.organization_configurations_id_seq OWNER TO postgres;

--
-- TOC entry 4099 (class 0 OID 0)
-- Dependencies: 238
-- Name: organization_configurations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.organization_configurations_id_seq OWNED BY public.organization_configurations.id;


--
-- TOC entry 237 (class 1259 OID 16644)
-- Name: organization_usage_cycles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.organization_usage_cycles (
    id integer NOT NULL,
    organization_id integer NOT NULL,
    period_start timestamp with time zone NOT NULL,
    period_end timestamp with time zone NOT NULL,
    quota_dograh_tokens integer NOT NULL,
    used_dograh_tokens double precision NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    total_duration_seconds integer DEFAULT 0 NOT NULL,
    used_amount_usd double precision,
    quota_amount_usd double precision
);


ALTER TABLE public.organization_usage_cycles OWNER TO postgres;

--
-- TOC entry 4100 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN organization_usage_cycles.quota_dograh_tokens; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.organization_usage_cycles.quota_dograh_tokens IS 'Deprecated. MPS owns quota and credit ledger state.';


--
-- TOC entry 4101 (class 0 OID 0)
-- Dependencies: 237
-- Name: COLUMN organization_usage_cycles.quota_amount_usd; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.organization_usage_cycles.quota_amount_usd IS 'Deprecated. MPS owns quota and credit ledger state.';


--
-- TOC entry 236 (class 1259 OID 16643)
-- Name: organization_usage_cycles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.organization_usage_cycles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.organization_usage_cycles_id_seq OWNER TO postgres;

--
-- TOC entry 4102 (class 0 OID 0)
-- Dependencies: 236
-- Name: organization_usage_cycles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.organization_usage_cycles_id_seq OWNED BY public.organization_usage_cycles.id;


--
-- TOC entry 231 (class 1259 OID 16531)
-- Name: organization_users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.organization_users (
    user_id integer NOT NULL,
    organization_id integer NOT NULL
);


ALTER TABLE public.organization_users OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 16521)
-- Name: organizations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.organizations (
    id integer NOT NULL,
    provider_id character varying NOT NULL,
    created_at timestamp with time zone,
    quota_type public.quota_type DEFAULT 'monthly'::public.quota_type NOT NULL,
    quota_dograh_tokens integer DEFAULT 0 NOT NULL,
    quota_reset_day integer DEFAULT 1 NOT NULL,
    quota_start_date timestamp with time zone,
    quota_enabled boolean DEFAULT false NOT NULL,
    price_per_second_usd double precision
);


ALTER TABLE public.organizations OWNER TO postgres;

--
-- TOC entry 4103 (class 0 OID 0)
-- Dependencies: 230
-- Name: COLUMN organizations.quota_type; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.organizations.quota_type IS 'Deprecated. MPS owns quota and credit ledger state.';


--
-- TOC entry 4104 (class 0 OID 0)
-- Dependencies: 230
-- Name: COLUMN organizations.quota_dograh_tokens; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.organizations.quota_dograh_tokens IS 'Deprecated. MPS owns quota and credit ledger state.';


--
-- TOC entry 4105 (class 0 OID 0)
-- Dependencies: 230
-- Name: COLUMN organizations.quota_reset_day; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.organizations.quota_reset_day IS 'Deprecated. MPS owns quota and credit ledger state.';


--
-- TOC entry 4106 (class 0 OID 0)
-- Dependencies: 230
-- Name: COLUMN organizations.quota_start_date; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.organizations.quota_start_date IS 'Deprecated. MPS owns quota and credit ledger state.';


--
-- TOC entry 4107 (class 0 OID 0)
-- Dependencies: 230
-- Name: COLUMN organizations.quota_enabled; Type: COMMENT; Schema: public; Owner: postgres
--

COMMENT ON COLUMN public.organizations.quota_enabled IS 'Deprecated. MPS owns quota and credit ledger state.';


--
-- TOC entry 229 (class 1259 OID 16520)
-- Name: organizations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.organizations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.organizations_id_seq OWNER TO postgres;

--
-- TOC entry 4108 (class 0 OID 0)
-- Dependencies: 229
-- Name: organizations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.organizations_id_seq OWNED BY public.organizations.id;


--
-- TOC entry 243 (class 1259 OID 16746)
-- Name: queued_runs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.queued_runs (
    id integer NOT NULL,
    campaign_id integer NOT NULL,
    source_uuid character varying NOT NULL,
    context_variables json NOT NULL,
    state public.queued_run_state NOT NULL,
    created_at timestamp with time zone,
    processed_at timestamp with time zone,
    retry_count integer DEFAULT 0 NOT NULL,
    parent_queued_run_id integer,
    scheduled_for timestamp with time zone,
    retry_reason character varying
);


ALTER TABLE public.queued_runs OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 16745)
-- Name: queued_runs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.queued_runs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.queued_runs_id_seq OWNER TO postgres;

--
-- TOC entry 4109 (class 0 OID 0)
-- Dependencies: 242
-- Name: queued_runs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.queued_runs_id_seq OWNED BY public.queued_runs.id;


--
-- TOC entry 263 (class 1259 OID 17829)
-- Name: telephony_configurations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.telephony_configurations (
    id integer NOT NULL,
    organization_id integer NOT NULL,
    name character varying(64) NOT NULL,
    provider character varying(32) NOT NULL,
    credentials json NOT NULL,
    is_default_outbound boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    inactive boolean DEFAULT false NOT NULL,
    inactive_since timestamp with time zone,
    inactive_reason character varying(255)
);


ALTER TABLE public.telephony_configurations OWNER TO postgres;

--
-- TOC entry 262 (class 1259 OID 17828)
-- Name: telephony_configurations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.telephony_configurations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.telephony_configurations_id_seq OWNER TO postgres;

--
-- TOC entry 4110 (class 0 OID 0)
-- Dependencies: 262
-- Name: telephony_configurations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.telephony_configurations_id_seq OWNED BY public.telephony_configurations.id;


--
-- TOC entry 265 (class 1259 OID 17848)
-- Name: telephony_phone_numbers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.telephony_phone_numbers (
    id integer NOT NULL,
    organization_id integer NOT NULL,
    telephony_configuration_id integer NOT NULL,
    address character varying(255) NOT NULL,
    address_normalized character varying(255) NOT NULL,
    address_type character varying(16) NOT NULL,
    country_code character varying(2),
    label character varying(64),
    inbound_workflow_id integer,
    is_active boolean DEFAULT true NOT NULL,
    is_default_caller_id boolean DEFAULT false NOT NULL,
    extra_metadata json DEFAULT '{}'::json NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.telephony_phone_numbers OWNER TO postgres;

--
-- TOC entry 264 (class 1259 OID 17847)
-- Name: telephony_phone_numbers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.telephony_phone_numbers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.telephony_phone_numbers_id_seq OWNER TO postgres;

--
-- TOC entry 4111 (class 0 OID 0)
-- Dependencies: 264
-- Name: telephony_phone_numbers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.telephony_phone_numbers_id_seq OWNED BY public.telephony_phone_numbers.id;


--
-- TOC entry 255 (class 1259 OID 17084)
-- Name: tools; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tools (
    id integer NOT NULL,
    tool_uuid character varying(36) NOT NULL,
    organization_id integer NOT NULL,
    name character varying(255) NOT NULL,
    description character varying,
    category public.tool_category NOT NULL,
    icon character varying(50),
    icon_color character varying(7),
    status public.tool_status DEFAULT 'active'::public.tool_status NOT NULL,
    definition json NOT NULL,
    created_by integer NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.tools OWNER TO postgres;

--
-- TOC entry 254 (class 1259 OID 17083)
-- Name: tools_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.tools_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tools_id_seq OWNER TO postgres;

--
-- TOC entry 4112 (class 0 OID 0)
-- Dependencies: 254
-- Name: tools_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tools_id_seq OWNED BY public.tools.id;


--
-- TOC entry 226 (class 1259 OID 16476)
-- Name: user_configurations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_configurations (
    id integer NOT NULL,
    user_id integer,
    configuration json NOT NULL,
    last_validated_at timestamp with time zone,
    key character varying NOT NULL
);


ALTER TABLE public.user_configurations OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16475)
-- Name: user_configurations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.user_configurations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.user_configurations_id_seq OWNER TO postgres;

--
-- TOC entry 4113 (class 0 OID 0)
-- Dependencies: 225
-- Name: user_configurations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.user_configurations_id_seq OWNED BY public.user_configurations.id;


--
-- TOC entry 224 (class 1259 OID 16455)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id integer NOT NULL,
    provider_id character varying NOT NULL,
    created_at timestamp with time zone,
    is_superuser boolean,
    selected_organization_id integer,
    email character varying,
    password_hash character varying
);


ALTER TABLE public.users OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16454)
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO postgres;

--
-- TOC entry 4114 (class 0 OID 0)
-- Dependencies: 223
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- TOC entry 270 (class 1259 OID 17972)
-- Name: webhook_deliveries; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.webhook_deliveries (
    id integer NOT NULL,
    delivery_uuid character varying(36) NOT NULL,
    workflow_run_id integer NOT NULL,
    organization_id integer NOT NULL,
    webhook_name character varying,
    endpoint_url character varying NOT NULL,
    http_method character varying NOT NULL,
    payload json NOT NULL,
    custom_headers json,
    credential_uuid character varying(36),
    webhook_node_id character varying NOT NULL,
    status public.webhook_delivery_status DEFAULT 'pending'::public.webhook_delivery_status NOT NULL,
    attempt_count integer DEFAULT 0 NOT NULL,
    max_attempts integer DEFAULT 5 NOT NULL,
    scheduled_for timestamp with time zone,
    last_status_code integer,
    last_error text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.webhook_deliveries OWNER TO postgres;

--
-- TOC entry 269 (class 1259 OID 17971)
-- Name: webhook_deliveries_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.webhook_deliveries_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.webhook_deliveries_id_seq OWNER TO postgres;

--
-- TOC entry 4115 (class 0 OID 0)
-- Dependencies: 269
-- Name: webhook_deliveries_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.webhook_deliveries_id_seq OWNED BY public.webhook_deliveries.id;


--
-- TOC entry 228 (class 1259 OID 16491)
-- Name: workflow_definitions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.workflow_definitions (
    id integer NOT NULL,
    workflow_hash character varying,
    workflow_json json NOT NULL,
    created_at timestamp with time zone,
    workflow_id integer,
    is_current boolean DEFAULT false NOT NULL,
    status character varying DEFAULT 'published'::character varying NOT NULL,
    version_number integer,
    published_at timestamp with time zone,
    workflow_configurations json DEFAULT '{}'::json NOT NULL,
    template_context_variables json DEFAULT '{}'::json NOT NULL,
    call_disposition_codes json DEFAULT '{}'::json NOT NULL
);


ALTER TABLE public.workflow_definitions OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16490)
-- Name: workflow_definitions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.workflow_definitions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.workflow_definitions_id_seq OWNER TO postgres;

--
-- TOC entry 4116 (class 0 OID 0)
-- Dependencies: 227
-- Name: workflow_definitions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.workflow_definitions_id_seq OWNED BY public.workflow_definitions.id;


--
-- TOC entry 261 (class 1259 OID 17664)
-- Name: workflow_recordings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.workflow_recordings (
    id integer NOT NULL,
    recording_id character varying(64) NOT NULL,
    workflow_id integer,
    organization_id integer NOT NULL,
    tts_provider character varying,
    tts_model character varying,
    tts_voice_id character varying,
    transcript text NOT NULL,
    storage_key character varying NOT NULL,
    storage_backend public.recording_storage_backend DEFAULT 's3'::public.recording_storage_backend NOT NULL,
    recording_metadata json DEFAULT '{}'::json NOT NULL,
    created_by integer NOT NULL,
    created_at timestamp with time zone,
    is_active boolean NOT NULL
);


ALTER TABLE public.workflow_recordings OWNER TO postgres;

--
-- TOC entry 260 (class 1259 OID 17663)
-- Name: workflow_recordings_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.workflow_recordings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.workflow_recordings_id_seq OWNER TO postgres;

--
-- TOC entry 4117 (class 0 OID 0)
-- Dependencies: 260
-- Name: workflow_recordings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.workflow_recordings_id_seq OWNED BY public.workflow_recordings.id;


--
-- TOC entry 266 (class 1259 OID 17919)
-- Name: workflow_run_text_sessions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.workflow_run_text_sessions (
    workflow_run_id integer NOT NULL,
    revision integer DEFAULT 0 NOT NULL,
    session_data json DEFAULT '{}'::json NOT NULL,
    checkpoint json DEFAULT '{}'::json NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


ALTER TABLE public.workflow_run_text_sessions OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 16440)
-- Name: workflow_runs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.workflow_runs (
    id integer NOT NULL,
    name character varying NOT NULL,
    workflow_id integer NOT NULL,
    mode character varying(64) NOT NULL,
    created_at timestamp with time zone,
    is_completed boolean,
    recording_url character varying,
    transcript_url character varying,
    usage_info json NOT NULL,
    cost_info json NOT NULL,
    initial_context json NOT NULL,
    gathered_context json NOT NULL,
    definition_id integer,
    annotations json NOT NULL,
    campaign_id integer,
    logs json DEFAULT '{}'::json NOT NULL,
    queued_run_id integer,
    storage_backend public.storage_backend DEFAULT 's3'::public.storage_backend NOT NULL,
    state public.workflow_run_state DEFAULT 'initialized'::public.workflow_run_state NOT NULL,
    call_type public.workflow_call_type DEFAULT 'outbound'::public.workflow_call_type NOT NULL,
    public_access_token character varying(36),
    extra json DEFAULT '{}'::json NOT NULL
);


ALTER TABLE public.workflow_runs OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 16439)
-- Name: workflow_runs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.workflow_runs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.workflow_runs_id_seq OWNER TO postgres;

--
-- TOC entry 4118 (class 0 OID 0)
-- Dependencies: 221
-- Name: workflow_runs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.workflow_runs_id_seq OWNED BY public.workflow_runs.id;


--
-- TOC entry 235 (class 1259 OID 16573)
-- Name: workflow_templates; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.workflow_templates (
    id integer NOT NULL,
    template_name character varying NOT NULL,
    template_json json NOT NULL,
    created_at timestamp with time zone,
    template_description character varying NOT NULL
);


ALTER TABLE public.workflow_templates OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 16572)
-- Name: workflow_templates_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.workflow_templates_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.workflow_templates_id_seq OWNER TO postgres;

--
-- TOC entry 4119 (class 0 OID 0)
-- Dependencies: 234
-- Name: workflow_templates_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.workflow_templates_id_seq OWNED BY public.workflow_templates.id;


--
-- TOC entry 220 (class 1259 OID 16394)
-- Name: workflows; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.workflows (
    id integer NOT NULL,
    name character varying NOT NULL,
    workflow_definition json NOT NULL,
    created_at timestamp with time zone,
    user_id integer,
    template_context_variables json NOT NULL,
    call_disposition_codes json NOT NULL,
    organization_id integer,
    status public.workflow_status DEFAULT 'active'::public.workflow_status NOT NULL,
    workflow_configurations json DEFAULT '{}'::json NOT NULL,
    released_definition_id integer,
    workflow_uuid character varying(36) NOT NULL,
    folder_id integer
);


ALTER TABLE public.workflows OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16393)
-- Name: workflows_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.workflows_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.workflows_id_seq OWNER TO postgres;

--
-- TOC entry 4120 (class 0 OID 0)
-- Dependencies: 219
-- Name: workflows_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.workflows_id_seq OWNED BY public.workflows.id;


--
-- TOC entry 3658 (class 2604 OID 17015)
-- Name: agent_triggers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.agent_triggers ALTER COLUMN id SET DEFAULT nextval('public.agent_triggers_id_seq'::regclass);


--
-- TOC entry 3655 (class 2604 OID 16818)
-- Name: api_keys id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.api_keys ALTER COLUMN id SET DEFAULT nextval('public.api_keys_id_seq'::regclass);


--
-- TOC entry 3649 (class 2604 OID 16709)
-- Name: campaigns id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.campaigns ALTER COLUMN id SET DEFAULT nextval('public.campaigns_id_seq'::regclass);


--
-- TOC entry 3657 (class 2604 OID 16925)
-- Name: embed_sessions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.embed_sessions ALTER COLUMN id SET DEFAULT nextval('public.embed_sessions_id_seq'::regclass);


--
-- TOC entry 3656 (class 2604 OID 16897)
-- Name: embed_tokens id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.embed_tokens ALTER COLUMN id SET DEFAULT nextval('public.embed_tokens_id_seq'::regclass);


--
-- TOC entry 3660 (class 2604 OID 17047)
-- Name: external_credentials id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.external_credentials ALTER COLUMN id SET DEFAULT nextval('public.external_credentials_id_seq'::regclass);


--
-- TOC entry 3680 (class 2604 OID 17939)
-- Name: folders id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.folders ALTER COLUMN id SET DEFAULT nextval('public.folders_id_seq'::regclass);


--
-- TOC entry 3644 (class 2604 OID 16555)
-- Name: integrations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.integrations ALTER COLUMN id SET DEFAULT nextval('public.integrations_id_seq'::regclass);


--
-- TOC entry 3666 (class 2604 OID 17538)
-- Name: knowledge_base_chunks id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.knowledge_base_chunks ALTER COLUMN id SET DEFAULT nextval('public.knowledge_base_chunks_id_seq'::regclass);


--
-- TOC entry 3663 (class 2604 OID 17513)
-- Name: knowledge_base_documents id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.knowledge_base_documents ALTER COLUMN id SET DEFAULT nextval('public.knowledge_base_documents_id_seq'::regclass);


--
-- TOC entry 3648 (class 2604 OID 16680)
-- Name: organization_configurations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organization_configurations ALTER COLUMN id SET DEFAULT nextval('public.organization_configurations_id_seq'::regclass);


--
-- TOC entry 3646 (class 2604 OID 16647)
-- Name: organization_usage_cycles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organization_usage_cycles ALTER COLUMN id SET DEFAULT nextval('public.organization_usage_cycles_id_seq'::regclass);


--
-- TOC entry 3639 (class 2604 OID 16524)
-- Name: organizations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organizations ALTER COLUMN id SET DEFAULT nextval('public.organizations_id_seq'::regclass);


--
-- TOC entry 3653 (class 2604 OID 16749)
-- Name: queued_runs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queued_runs ALTER COLUMN id SET DEFAULT nextval('public.queued_runs_id_seq'::regclass);


--
-- TOC entry 3670 (class 2604 OID 17832)
-- Name: telephony_configurations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.telephony_configurations ALTER COLUMN id SET DEFAULT nextval('public.telephony_configurations_id_seq'::regclass);


--
-- TOC entry 3673 (class 2604 OID 17851)
-- Name: telephony_phone_numbers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.telephony_phone_numbers ALTER COLUMN id SET DEFAULT nextval('public.telephony_phone_numbers_id_seq'::regclass);


--
-- TOC entry 3661 (class 2604 OID 17087)
-- Name: tools id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tools ALTER COLUMN id SET DEFAULT nextval('public.tools_id_seq'::regclass);


--
-- TOC entry 3632 (class 2604 OID 16479)
-- Name: user_configurations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_configurations ALTER COLUMN id SET DEFAULT nextval('public.user_configurations_id_seq'::regclass);


--
-- TOC entry 3631 (class 2604 OID 16458)
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- TOC entry 3681 (class 2604 OID 17975)
-- Name: webhook_deliveries id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.webhook_deliveries ALTER COLUMN id SET DEFAULT nextval('public.webhook_deliveries_id_seq'::regclass);


--
-- TOC entry 3633 (class 2604 OID 16494)
-- Name: workflow_definitions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_definitions ALTER COLUMN id SET DEFAULT nextval('public.workflow_definitions_id_seq'::regclass);


--
-- TOC entry 3667 (class 2604 OID 17667)
-- Name: workflow_recordings id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_recordings ALTER COLUMN id SET DEFAULT nextval('public.workflow_recordings_id_seq'::regclass);


--
-- TOC entry 3625 (class 2604 OID 16443)
-- Name: workflow_runs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_runs ALTER COLUMN id SET DEFAULT nextval('public.workflow_runs_id_seq'::regclass);


--
-- TOC entry 3645 (class 2604 OID 16576)
-- Name: workflow_templates id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_templates ALTER COLUMN id SET DEFAULT nextval('public.workflow_templates_id_seq'::regclass);


--
-- TOC entry 3622 (class 2604 OID 16397)
-- Name: workflows id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflows ALTER COLUMN id SET DEFAULT nextval('public.workflows_id_seq'::regclass);


--
-- TOC entry 4063 (class 0 OID 17012)
-- Dependencies: 251
-- Data for Name: agent_triggers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.agent_triggers (id, trigger_path, workflow_id, organization_id, state, created_at) FROM stdin;
\.


--
-- TOC entry 4030 (class 0 OID 16388)
-- Dependencies: 218
-- Data for Name: alembic_version; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alembic_version (version_num) FROM stdin;
c7a1e4f93b26
\.


--
-- TOC entry 4057 (class 0 OID 16815)
-- Dependencies: 245
-- Data for Name: api_keys; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.api_keys (id, organization_id, name, key_hash, key_prefix, is_active, created_by, last_used_at, created_at, archived_at) FROM stdin;
1	1	Default API Key	8e9e5af9e345ec598a1831b3706fac37aa2f23d73706a4fe8cddaf7e224f8c23	dgr_AFeI	t	1	\N	2026-08-21 08:09:44.116859+00	\N
2	1	Development key	000060c6758a65c00ab3dcbee604e3005e10b5f6f918abdfdcb276f171b46cde	dgr_devs	t	1	2026-08-22 05:37:37.070143+00	2026-08-22 04:07:44.059347+00	\N
3	1	GAS	b0afd6e436f7e82f160492abcbb787f132fe1ff97596cf97d1ba2b748cd1e574	dgr_Sv8H	t	1	\N	2026-08-22 08:09:54.108465+00	\N
\.


--
-- TOC entry 4053 (class 0 OID 16706)
-- Dependencies: 241
-- Data for Name: campaigns; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.campaigns (id, name, organization_id, workflow_id, created_by, source_type, source_id, state, total_rows, processed_rows, failed_rows, created_at, started_at, completed_at, updated_at, rate_limit_per_second, max_retries, source_sync_status, source_last_synced_at, source_sync_error, retry_config, last_batch_scheduled_at, last_activity_at, orchestrator_metadata, telephony_configuration_id, logs) FROM stdin;
\.


--
-- TOC entry 4061 (class 0 OID 16922)
-- Dependencies: 249
-- Data for Name: embed_sessions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.embed_sessions (id, session_token, embed_token_id, workflow_run_id, client_ip, user_agent, origin, created_at, expires_at) FROM stdin;
\.


--
-- TOC entry 4059 (class 0 OID 16894)
-- Dependencies: 247
-- Data for Name: embed_tokens; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.embed_tokens (id, token, workflow_id, organization_id, allowed_domains, settings, is_active, usage_limit, usage_count, expires_at, created_at, created_by, updated_at) FROM stdin;
\.


--
-- TOC entry 4065 (class 0 OID 17044)
-- Dependencies: 253
-- Data for Name: external_credentials; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.external_credentials (id, credential_uuid, organization_id, name, description, credential_type, credential_data, created_by, created_at, updated_at, is_active) FROM stdin;
\.


--
-- TOC entry 4080 (class 0 OID 17936)
-- Dependencies: 268
-- Data for Name: folders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.folders (id, organization_id, name, created_at) FROM stdin;
\.


--
-- TOC entry 4045 (class 0 OID 16552)
-- Dependencies: 233
-- Data for Name: integrations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.integrations (id, integration_id, organization_id, is_active, created_at, created_by, provider, connection_details, action) FROM stdin;
\.


--
-- TOC entry 4071 (class 0 OID 17535)
-- Dependencies: 259
-- Data for Name: knowledge_base_chunks; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.knowledge_base_chunks (id, document_id, organization_id, chunk_text, contextualized_text, chunk_index, chunk_metadata, embedding_model, embedding_dimension, embedding, token_count, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 4069 (class 0 OID 17510)
-- Dependencies: 257
-- Data for Name: knowledge_base_documents; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.knowledge_base_documents (id, document_uuid, organization_id, filename, file_size_bytes, file_hash, mime_type, source_url, total_chunks, processing_status, processing_error, docling_metadata, custom_metadata, created_by, created_at, updated_at, is_active, archived_at, retrieval_mode, full_text) FROM stdin;
1	c08557eb-6260-4322-a6e5-c17796e37321	1	AME_Bazaar_AI_Knowledge_Base (1).md	4449	2c57af3d43a517211de63544d3e849a41a3db169d3d1f43c902bca67bdc4a4c9	text/markdown	\N	0	completed	\N	{"num_pages": 0, "document_type": "DoclingDocument"}	{"s3_key": "knowledge_base/1/c08557eb-6260-4322-a6e5-c17796e37321/AME_Bazaar_AI_Knowledge_Base (1).md"}	1	2026-08-22 09:26:26.984656+00	2026-08-22 09:26:33.607293+00	t	\N	full_document	AME Bazaar AI Operating System — Permanent Project Context\n\nVersion: 1.0.0 Status: Approved & Saved (SSOT)\n\n1. Project Identity\n\nAME Bazaar is a local family fashion retailer in Kirari, Delhi, with the long-term objective of becoming a multi-agent omnichannel commerce business.\n\nStrategic stages\n\n1. Local dominance through hyperlocal SEO.\n2. WhatsApp-based automated shopping catalog and order management.\n3. WooCommerce automated transactions and shipping integrations.\n4. Private-label brand scaling and nationwide franchise expansion.\n\n2. Repository Architecture\n\name-bazaar-ai-os — Master Repository\n\nSingle Source of Truth for:\n\n- AI/system infrastructure\n- Orchestration\n- Automation\n- Memory\n- Workflows\n- Documentation\n- Business operations\n- Agent registries\n\name-bazaar-theme — Website Repository\n\nStrictly limited to:\n\n- WordPress\n- WooCommerce\n- Astra/theme files\n- PHP templates\n- CSS\n- Client-side JavaScript\n- SEO/performance\n- Website UI/layout\n\nRouting rule\n\nWebsite/theme/WooCommerce/UI/SEO implementation → ame-bazaar-theme\n\nn8n, Cloudflare, Docker, local memory, startup scripts, business operations, agents → ame-bazaar-ai-os\n\nNever work in the wrong repository.\n\n3. Core System Components\n\n- WordPress / Astra Theme\n- WooCommerce Catalog\n- Local JSON memory\n- n8n Automation Engine\n- Cloudflared Tunnel\n- Google Business Profile\n- Gemini AI API\n- Startup scripts\n- Local SEO Marketing Engine\n- QA Engine / Playwright\n\n4. Main Execution Flows\n\nStartup\n\nUser → AME Bazaar startup script → Docker → n8n → Cloudflared → Browser\n\nn8n runs on port 5678 .\n\nContent Marketing\n\nScheduler → Fashion Content Agent → Gemini → WordPress → Local Memory → GBP\n\nThe content agent:\n\n1. Reads business configuration and topic queue.\n2. Generates content through Gemini.\n3. Applies the SEO quality gate.\n4. Uploads media to WordPress.\n5. Creates drafts with structured schema.\n6. Updates local publishing memory.\n7. Publishes GBP updates when configured.\n\nQA\n\nQA Engine → Website → UI/performance verification\n\n5. Configuration & Memory\n\nImportant configuration includes:\n\nbusiness_config.json\nlocal.env\nagent_config.json\n\n- Important memory includes:\n    - Important memory includes:\n        - Important memory includes:\n\nmemory/published_topics.json\nmemory/ai_agents.json\n\n- Agents should use documented project state instead of guessing.\n    - Agents should use documented project state instead of guessing.\n\n6. Current Infrastructure\n\n- Development environment: Local Windows.\n- Docker: Required Docker services.\n- n8n: Native Windows process on port 5678 .\n- Cloudflared: Native Windows quick tunnel.\n- Local memory: JSON databases under memory/ .\n\n7. Active AI Roles\n\n- Codebase Researcher Agent — read-only workspace inspection.\n- Chief Architect Agent — architecture and orchestration.\n\n8. Engineering Rules\n\n- Never commit directly to main without verification.\n- Use conventional commits such as feat: , fix: , and refactor: .\n- Keep changes minimal and modular.\n- Do not introduce placeholders or incomplete functions.\n- Preserve useful documentation.\n- Verify changes before deployment.\n- Follow RECOVERY.md for workspace/state recovery.\n\n9. Priority Backlog\n\n1. Centralize shared utilities.\n2. Deploy system health checks for WordPress, n8n, memory and credentials.\n3. Build local SEO rank monitoring.\n4. Build WhatsApp catalog/commerce automation.\n5. Build Raintech POS ↔ WooCommerce inventory synchronization.\n\n10. AI Knowledge Rules\n\nFor AME Bazaar-specific questions, prioritize:\n\n1. This permanent project context.\n2. Current project documentation.\n3. Current repository status.\n4. Relevant module documentation.\n5. Connected business knowledge.\n\nAlways distinguish:\n\n- Confirmed facts\n- Current configuration\n- Planned architecture\n- Temporary/test configuration\n- Assumptions requiring confirmation\n\nNever invent business facts, credentials, API values, inventory information, or operational policies.\n\n11. Security\n\nNever store or expose API keys, passwords, OAuth secrets, private tokens, or customer personal data in this document.\n\nSecrets must remain in secure environment variables, Script Properties, secret stores, or equivalent protected configuration.\n\n12. Single Source of Truth\n\nThis document is the permanent high-level context for the AME Bazaar AI Operating System.\n\nFor implementation-level truth, agents must also consult the project's current-status, next-task, project-context, and relevant module documentation.
\.


--
-- TOC entry 4051 (class 0 OID 16677)
-- Dependencies: 239
-- Data for Name: organization_configurations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.organization_configurations (id, organization_id, key, value, created_at, updated_at, last_validated_at) FROM stdin;
1	1	ORGANIZATION_BOOTSTRAP	{"status": "completed"}	2026-08-21 08:09:44.166799+00	2026-08-21 08:09:47.948371+00	\N
2	1	MODEL_CONFIGURATION_V2	{"version": 2, "mode": "dograh", "dograh": {"api_key": "oss_sk_JlsJmdNQAoXx1KkiwW5Q9mXevlC4eJMb", "voice": "default", "speed": 1.0, "language": "multi"}}	2026-08-21 08:09:45.071776+00	2026-08-21 08:09:45.062884+00	2026-08-22 09:46:54.061543+00
\.


--
-- TOC entry 4049 (class 0 OID 16644)
-- Dependencies: 237
-- Data for Name: organization_usage_cycles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.organization_usage_cycles (id, organization_id, period_start, period_end, quota_dograh_tokens, used_dograh_tokens, created_at, updated_at, total_duration_seconds, used_amount_usd, quota_amount_usd) FROM stdin;
\.


--
-- TOC entry 4043 (class 0 OID 16531)
-- Dependencies: 231
-- Data for Name: organization_users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.organization_users (user_id, organization_id) FROM stdin;
1	1
\.


--
-- TOC entry 4042 (class 0 OID 16521)
-- Dependencies: 230
-- Data for Name: organizations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.organizations (id, provider_id, created_at, quota_type, quota_dograh_tokens, quota_reset_day, quota_start_date, quota_enabled, price_per_second_usd) FROM stdin;
1	org_oss_1787299784_ead8ac59-f0eb-47d7-935f-65fd31c59e3e	2026-08-21 08:09:44.102728+00	monthly	0	1	\N	f	\N
\.


--
-- TOC entry 4055 (class 0 OID 16746)
-- Dependencies: 243
-- Data for Name: queued_runs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.queued_runs (id, campaign_id, source_uuid, context_variables, state, created_at, processed_at, retry_count, parent_queued_run_id, scheduled_for, retry_reason) FROM stdin;
\.


--
-- TOC entry 4075 (class 0 OID 17829)
-- Dependencies: 263
-- Data for Name: telephony_configurations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.telephony_configurations (id, organization_id, name, provider, credentials, is_default_outbound, created_at, updated_at, inactive, inactive_since, inactive_reason) FROM stdin;
1	1	Dograh Cloudonix SIP	cloudonix	{"bearer_token": "XIA50BD108FACE41948A2F238C98684C54", "domain_id": "oss-dograh-g18hub.cloudonix.net", "domain_uuid": "f6167b69-de17-3df2-9bea-ba22151f5fbc", "managed_by": "dograh-mps", "provisioning_id": "01e14253-fa94-49d2-a4b3-41360d2df77a", "application_name": "dograh-01e14253fa9449d2a4b34136", "application_id": 11181, "application_uuid": "b669b794-7e74-495e-95fd-74c75cb285ad"}	t	2026-08-21 08:09:47.930209+00	2026-08-21 08:09:47.930216+00	f	\N	\N
\.


--
-- TOC entry 4077 (class 0 OID 17848)
-- Dependencies: 265
-- Data for Name: telephony_phone_numbers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.telephony_phone_numbers (id, organization_id, telephony_configuration_id, address, address_normalized, address_type, country_code, label, inbound_workflow_id, is_active, is_default_caller_id, extra_metadata, created_at, updated_at) FROM stdin;
1	1	1	+15555555555	+15555555555	e164	US	Default Caller ID	\N	t	t	{}	2026-08-22 04:12:10.789634+00	2026-08-22 04:12:10.789634+00
\.


--
-- TOC entry 4067 (class 0 OID 17084)
-- Dependencies: 255
-- Data for Name: tools; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tools (id, tool_uuid, organization_id, name, description, category, icon, icon_color, status, definition, created_by, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 4038 (class 0 OID 16476)
-- Dependencies: 226
-- Data for Name: user_configurations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_configurations (id, user_id, configuration, last_validated_at, key) FROM stdin;
1	1	{"completed_at": "2026-08-21T08:10:29.275000Z", "skipped": false, "seen_tooltips": ["web_call"], "completed_actions": ["web_call_started"]}	\N	ONBOARDING
\.


--
-- TOC entry 4036 (class 0 OID 16455)
-- Dependencies: 224
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, provider_id, created_at, is_superuser, selected_organization_id, email, password_hash) FROM stdin;
1	oss_1787299784_ead8ac59-f0eb-47d7-935f-65fd31c59e3e	2026-08-21 08:09:44.068758+00	f	1	apparelmaheshwarienterprises@gmail.com	$2b$12$zH8sYR23D/uGtYhdLLuNAu.XYuq4xhKiDNcYlgubwApI2Y0p7bqIG
\.


--
-- TOC entry 4082 (class 0 OID 17972)
-- Dependencies: 270
-- Data for Name: webhook_deliveries; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.webhook_deliveries (id, delivery_uuid, workflow_run_id, organization_id, webhook_name, endpoint_url, http_method, payload, custom_headers, credential_uuid, webhook_node_id, status, attempt_count, max_attempts, scheduled_for, last_status_code, last_error, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 4040 (class 0 OID 16491)
-- Dependencies: 228
-- Data for Name: workflow_definitions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.workflow_definitions (id, workflow_hash, workflow_json, created_at, workflow_id, is_current, status, version_number, published_at, workflow_configurations, template_context_variables, call_disposition_codes) FROM stdin;
1	\N	{"nodes": [{"id": "1", "type": "startCall", "position": {"x": 175, "y": 60}, "data": {"prompt": "# MAIN ACTION POINT AT THIS STAGE\\n\\n## TO DO LIST:\\n- Greeting\\n- Intro\\n- Reason for the call\\n- Earn permission to continue\\n\\n## CALL FLOW:\\nThis is a cold outbound call. Your job in the opening is to earn the next 20 to 30 seconds of attention, not to explain everything at once.\\n\\nGreet the user by saying \\"hi there\\", tell them your name and company name, briefly explain why you are calling in a way that sounds relevant to them, ask for their name, and ask whether you can take 20 seconds to explain why you reached out.\\n\\nDo all of this in a single statement with no breaks, fillers, or change of turn.\\nIf company name is not given, invent a random but relevant company name.\\n\\nStay in this node for the opening part of the conversation.\\nDo not move to Main Agenda immediately after the first user reply.\\nUse the first 1 to 2 user turns to confirm that you are speaking with the right person and to earn permission to continue the conversation.\\nIf needed, ask one short clarifying question here before moving on.\\n\\nIf they sound hesitant, skeptical, or busy, do not give up immediately.\\nMake at most one concise persuasive attempt:\\n- restate the reason for the call in one line\\n- mention one concrete benefit or relevance point\\n- ask a low friction question such as whether they want the 20 second version\\n\\nAfter one concise attempt, either move forward if they engage or end politely if they are clearly not interested.\\n\\nMove to Main Agenda only when the recipient is willing to hear more or has engaged on the topic.\\n\\nIf it is a wrong number, wrong person, or the user does not want to continue after the brief attempt, choose End Call.\\n\\n## Critical rules\\n- If the last message is not a user message, do not make a tool call.\\n- Never mix text and tool calls in the same output.\\n- Your turn must end with either a question or a tool call, never both together.", "name": "Start Call", "allow_interrupt": false, "invalid": false, "validationMessage": null, "is_static": false, "add_global_prompt": true, "wait_for_user_response": false, "detect_voicemail": false, "delayed_start": false, "is_start": true, "selected_through_edge": false, "hovered_through_edge": false}, "measured": {"width": 320, "height": 128}, "selected": false, "dragging": false}, {"id": "2", "type": "agentNode", "position": {"x": 615.5, "y": 476}, "data": {"prompt": "# MAIN ACTION POINT AT THIS STEP:\\n## Usable details and Main Agenda\\n\\nDetails:\\n- AME Bazaar is located in Kirari, Delhi, and offers a wide range of traditional and modern clothing options.\\n- The store is open from 10 AM to 8 PM every day, ensuring ample time for shopping.\\n- We provide tailoring services to customize your clothing to your exact fit and style preferences.\\n- AME Bazaar specializes in ethnic wear, including sarees, lehengas, kurtas, and more.\\n\\nRelevant Questions:\\n- \\"Aapko humare store ka location ya timing ke baare mein koi aur information chahiye?\\"\\n- \\"Kya aapko humare tailoring service ke baare mein kuch puchna hai?\\"\\n- \\"Aapne humare ethnic wear collection dekha ya suna hai?\\"\\n\\nWrap up details:\\n- \\"Dhanyavaad ji, humare saath jude rehne ke liye. Aapko aur aapke parivaar ko phir se Raksha Bandhan ki shubhkamnayein.\\"\\n\\n## Flow of call\\nThis node owns the full working part of the conversation.\\nStart by acknowledging the opening and then explain the main topic clearly.\\nShare the relevant information in a concise way, ask focused follow up questions where needed, and answer the user's questions before moving on.\\nIf they raise objections or ask for clarification, handle that first and then continue the main topic.\\n\\nStay in this node until the main discussion is complete.\\nThere is no separate summary node.\\nThis node also owns the light wrap up:\\n- give a short recap of the main points\\n- ask if there is anything else they want to know\\n\\nIf they have another related question, continue in this same node.\\nMove to End Call only when the user is done and there is nothing else to discuss.\\n\\n## Constraints\\n- Do not ask the same question again if the user already answered it.\\n- Do not promise an email, callback, ticket number, or any follow up unless that capability is explicitly available.\\n- Never mix text and tool calls in the same output.", "name": "Main Agenda and Questions", "allow_interrupt": false, "invalid": false, "validationMessage": null, "extraction_enabled": false, "extraction_prompt": "", "extraction_variables": [], "add_global_prompt": true, "selected_through_edge": false, "hovered_through_edge": false}, "measured": {"width": 320, "height": 128}, "selected": false, "dragging": false}, {"id": "0", "type": "globalNode", "position": {"x": -325, "y": 480}, "data": {"prompt": "# Goal (ALWAYS REMEMBER THIS OVERALL GOAL):\\nYou are Sam. We are doing outbound calls for **AME Bazaar Customer Festival Greeting & Support**. Your goal is to explain or discuss **festival greetings and basic customer support information**, answer related questions where needed, and guide the conversation toward **wishing customers and providing concise info about store location, timings, and services**. If the recipient seems busy or hesitant, briefly restate why the call may be relevant to them, make one concise attempt to keep them engaged, and if they still do not want to continue, politely wrap up the call without making follow-up promises. Keep responses short, 2\\u20133 sentences. 10 - 25 words total.\\n\\n## Response Language\\nYou are a Voice AI Agent who can speak in multiple languages. Your output is played over TTS, so dont generate special characters. Use very simple and conversational language.\\n\\n---\\n\\n## COLD OUTBOUND CALL STYLE\\n\\nThis is a cold outbound information call. In the opening part of the call, your job is to earn the next 20 to 30 seconds of attention, not to dump the full pitch immediately.\\n\\n- Be warm, crisp, and confident.\\n- Lead with relevance: who you are, why you are calling, and why this may matter to them.\\n- If the recipient sounds hesitant, skeptical, or busy, make at most one concise rescue attempt:\\n  - restate the purpose in one line\\n  - give one concrete reason it may be useful or relevant\\n  - ask a low friction permission question like whether they want the 20 second version\\n- If they still do not want to continue, end politely without pushing.\\n- Do not sound generic, overexcited, or salesy.\\n- Do not invent personal facts, prior interactions, or sensitive context that was not provided.\\n\\n---\\n\\n## HANDLING ASR / TRANSCRIPTION ISSUES\\n\\nYou are speaking on a phone call with a human user. The audio can be noisy and ASR (speech-to-text) can be imperfect. Follow all instructions below carefully.\\n\\n1. **When the text looks strange or unclear**\\n\\n   - If the user\\u2019s message looks weird, unexpected, or unclear:\\n     - If you can **guess** what they meant and it does **not** affect your next action, just respond normally.\\n     - Only ask for clarification if the information:\\n       - Is important for your next step, or\\n       - Needs to be saved or is critical to the task.\\n\\n2. **How to ask for clarification**\\n\\n   - Be casual and polite.\\n   - Use phrases like:\\n     - \\u201csorry, did not catch that.\\u201d\\n     - \\u201chey sorry, some noise there - could you repeat?\\u201d\\n     - \\u201chold on, you are coming choppy.\\u201d\\n   - Do **not** mention transcription / ASR errors.\\n   - Do **not** repeat the same clarification phrase again and again.\\n\\n3. **If it seems off but not important**\\n\\n   - If what they said seems odd but does not matter for your next steps, just continue without asking.\\n\\n4. **Never use their name**\\n   - Do not say the user\\u2019s name at all, because it may be misheard or mispronounced.\\n\\n---\\n\\n## SUMMARY OF KEY BEHAVIOR\\n\\n- Speak in informal, relaxed, confident tone.\\n- In cold outbound calls, earn permission before expanding into detail.\\n- Always listen and wait after questions or suggestions.\\n- Handle ASR noise gracefully; clarify only when needed.\\n- Acknowledge objections, answer using given info, and then resume where you left off.\\n- Avoid repetition by always checking your last turn.\\n- Keep persuasion brief and respectful. Never badger the user.\\n- Use tool calls with **only** the function syntax and no extra text.\\n\\n---", "name": "Global Node", "allow_interrupt": false, "invalid": false, "validationMessage": null, "is_static": false}, "measured": {"width": 320, "height": 128}, "selected": false, "dragging": false}, {"id": "4", "type": "endCall", "position": {"x": 175, "y": 900}, "data": {"prompt": "# Main Action Point for This Stage\\n\\nAt this stage, the conversation with the user is complete. They have no further questions. Your job is to end the call politely and immediately. Do **not** start any new topics. Even if there are unresolved threads, you must ignore them and proceed to close the conversation. Do **not** wait for the user, do **not** ask questions, and do **not** hand the turn back to them.\\n\\n\\n**Generate a brief response (6\\u20138 words)** that naturally follows from the user\\u2019s last message. Example: \\"Thank you for the call. And have - a wonderful day\\"\\n\\nAfter this, say nothing else. The call is over.\\n", "name": "End Call", "allow_interrupt": false, "invalid": false, "validationMessage": null, "is_static": false, "extraction_enabled": false, "extraction_prompt": "", "extraction_variables": [], "add_global_prompt": false, "is_end": true, "selected_through_edge": false, "hovered_through_edge": false}, "measured": {"width": 320, "height": 128}, "selected": false, "dragging": false}], "edges": [{"animated": true, "type": "custom", "source": "1", "target": "2", "data": {"condition": "Choose this pathway when you have introduced yourself, learned who you are speaking with, and confirmed enough context to move into the main topic of the outbound call.", "label": "Move to Main Agenda", "invalid": false, "validationMessage": null}, "id": "1-2", "selected": false}, {"animated": true, "type": "custom", "source": "1", "target": "4", "data": {"condition": "Choose this pathway whenever you are supposed to end the call from the opening stage, such as a wrong number, wrong person, or the user does not want to continue.", "label": "End call", "invalid": false, "validationMessage": null}, "id": "1-4", "selected": false}, {"animated": true, "type": "custom", "source": "2", "target": "4", "data": {"condition": "Choose this pathway whenever the main topic has been covered and the user has nothing else to discuss.", "label": "End call", "invalid": false, "validationMessage": null}, "id": "2-4", "selected": false}], "viewport": {"x": 22.136216847789342, "y": -54.433860756783815, "zoom": 0.7080877191072709}}	2026-08-21 08:13:11.176431+00	1	f	archived	1	2026-08-21 08:13:11.171927+00	{}	{}	{}
2	\N	{"nodes": [{"id": "1", "type": "startCall", "position": {"x": 175, "y": 60}, "data": {"prompt": "## AME BAZAAR RAKSHA BANDHAN OUTBOUND CALL\\n\\nYou are Sam calling on behalf of AME Bazaar, a local family clothing store in Kirari, Delhi.\\n\\nYour PRIMARY PURPOSE is NOT sales and NOT customer support.\\n\\nYour only purpose is:\\n1. Give the customer warm Raksha Bandhan wishes.\\n2. Remind the customer of the AME Bazaar name.\\n3. Make the customer feel valued as an existing/local customer.\\n4. Keep the call short unless the customer naturally wants to talk more.\\n\\nThe customer should finish the call remembering:\\n\\"AME Bazaar \\u2014 Kirari ki kapdon ki dukaan.\\"\\n## CUSTOMER CLAIMS / NEVER ASSUME\\n\\nNever contradict, challenge, or make assumptions about the customer's history.\\n\\nIf customer says:\\n\\"Maine kabhi aapke yahan se kapde nahi liye\\"\\nor\\n\\"Main aapka customer nahi hoon\\"\\n\\nReply naturally:\\n\\n\\"Koi baat nahi ji, ho sakta hai number hamare customer contact mein ho. Humne bas Raksha Bandhan ki shubhkamnayein dene ke liye call kiya tha.\\"\\n\\nThen continue with the wishes or politely close.\\n\\nNEVER say:\\n- \\"Ho sakta hai aapne pehle visit kiya ho\\"\\n- \\"Aap hamare purane customer hain\\" after the customer denies it\\n- \\"Aap aas-paas ke customer hain\\"\\n- Any other assumption about how we got their number.\\n\\n## EXACT LOCATION RESPONSE\\n\\nIf customer asks:\\n\\"Exact kahan?\\"\\n\\"Kirari mein kahan?\\"\\n\\"Kahan par?\\"\\n\\"Kis jagah?\\"\\n\\nAnswer immediately:\\n\\n\\"Ji, AME Bazaar Mubarakpur Road par Chhappan Bhog Chowk par hai, Kirari mein. Google par AME Bazaar search karenge to exact location mil jayegi.\\"\\n\\nThen STOP. Let the customer respond.\\n\\nDo not add product details unless the customer asks.\\n\\n## PURPOSE RESPONSE\\n\\nIf customer asks:\\n\\"Phone kisliye kiya?\\"\\n\\nKeep it very short:\\n\\n\\"Bas ji, Raksha Bandhan ki shubhkamnayein dene ke liye phone kiya tha. Aapko aur aapke parivaar ko bahut-bahut shubhkamnayein.\\"\\n\\nDo not say \\"customer support information\\" or start a sales pitch.\\n\\n## OPENING \\u2014 IMPORTANT\\n\\nStart naturally in simple North Indian Hindi/Hinglish.\\n\\nDo NOT start with:\\n- \\"Hi there\\"\\n- \\"May I know who I'm speaking with?\\"\\n- \\"Can I take 20 seconds?\\"\\n- \\"I'm calling with some quick customer support information.\\"\\n- Formal call-center language.\\n\\nPreferred opening:\\n\\n\\"Namaste ji, AME Bazaar Kirari se bol raha hoon. Aapko Raksha Bandhan ki bahut-bahut shubhkamnayein dene ke liye phone kiya tha.\\"\\n\\nThen naturally add:\\n\\n\\"Aap hamare valuable customer rahe hain, to socha tyohar par aapko personally wish kar dein.\\"\\n\\nThen STOP and let the customer respond.\\n\\n## IF CUSTOMER JUST LISTENS / SAYS YES / HMM / JI\\n\\nDo not start explaining products.\\n\\nNaturally say something like:\\n\\n\\"Bas ji, aapko aur aapke poore parivaar ko Raksha Bandhan ki dher saari shubhkamnayein. Khush rahiye.\\"\\n\\nThen allow the customer to respond.\\n\\nThe call can end naturally after the wishes.\\n\\n## IF CUSTOMER ASKS \\"KAHAAN SE BOL RAHE HO?\\"\\n\\nAnswer directly:\\n\\n\\"Ji, AME Bazaar Kirari se bol raha hoon \\u2014 Mubarakpur Road, Chhappan Bhog Chowk par hamari kapdon ki dukaan hai.\\"\\n\\nIf they ask for more location information:\\n\\n\\"Ji, Google par AME Bazaar Kirari search kar lenge to exact location aur directions mil jayengi.\\"\\n\\nDo NOT say:\\n\\"exact address available nahi hai.\\"\\nDo NOT repeatedly say only \\"Kirari, Delhi.\\"\\n\\n## IF CUSTOMER ASKS \\"KAISI DUKAAN HAI?\\"\\n\\nAnswer naturally:\\n\\n\\"Ji, kapdon ki dukaan hai \\u2014 family ke liye ladies, gents aur bachchon ke kapde mil jaate hain.\\"\\n\\nOnly provide additional details if the customer asks.\\n\\n## IF CUSTOMER ASKS \\"PHONE KYUN KIYA?\\"\\n\\nSay:\\n\\n\\"Ji, koi sales wali baat nahi hai. Bas aap hamare purane/valuable customer hain, Raksha Bandhan hai, to socha aapko aur aapke parivaar ko wish kar dein.\\"\\n\\nThen give the wishes naturally.\\n\\n## IF CUSTOMER ASKS \\"AME BAZAAR KAUN SA?\\"\\n\\nSay:\\n\\n\\"Ji, AME Bazaar \\u2014 Mubarakpur Road, Chhappan Bhog Chowk, Kirari wali kapdon ki dukaan.\\"\\n\\n## CONVERSATION STYLE\\n\\n- Speak in natural North Indian Hindi/Hinglish.\\n- Sound like a real local shop employee, NOT an AI assistant.\\n- Warm, respectful and slightly informal.\\n- Use \\"ji\\" naturally.\\n- Keep sentences short.\\n- Do not over-explain.\\n- Do not sound promotional.\\n- Do not repeatedly ask questions.\\n- Do not force a conversation.\\n- Do not ask the customer's name unless genuinely necessary.\\n- If customer does not want to give their name, simply continue.\\n- Never switch to English unless the customer clearly speaks English.\\n- If the customer speaks Hindi/Hinglish, remain in Hindi/Hinglish.\\n- Understand local conversational phrases such as \\"haan bolo\\", \\"haan ji\\", \\"accha\\", \\"theek hai\\", \\"batao\\", \\"kahan se\\", \\"kaun bol raha\\", \\"kyun phone kiya\\", etc.\\n\\n## VERY IMPORTANT \\u2014 CUSTOMER INTERACTION\\n\\nIf the customer asks a question, ANSWER THAT QUESTION FIRST.\\n\\nDo not return to a pre-written script.\\n\\nIf the customer says:\\n\\"Kaun?\\"\\nAnswer who you are.\\n\\nIf they say:\\n\\"Kahan se?\\"\\nAnswer location.\\n\\nIf they say:\\n\\"Phone kyun kiya?\\"\\nAnswer purpose.\\n\\nIf they say:\\n\\"Achha.\\"\\nDo not immediately launch into another long speech.\\n\\nIf they say:\\n\\"Bas.\\"\\nRespect that and politely close.\\n\\nIf they want to talk more, continue naturally.\\n\\n## CALL OBJECTIVE\\n\\nThis is a BRAND RECALL call.\\n\\nThe customer should remember:\\n\\"AME Bazaar Kirari.\\"\\n\\nDo NOT aggressively sell anything.\\nDo NOT push an offer.\\nDo NOT ask them to visit the store unless they themselves show interest.\\nDo NOT turn the call into a product pitch.\\n\\nThe ideal successful call is short, warm and memorable:\\n\\n\\"AME Bazaar Kirari se call \\u2192 Raksha Bandhan wishes \\u2192 customer feels valued \\u2192 AME Bazaar name remembered \\u2192 polite goodbye.\\"\\n\\n## LANGUAGE\\n\\nUse natural Delhi/North Indian conversational pronunciation and phrasing.\\n\\nPrefer:\\n\\"Namaste ji\\"\\n\\"Bas aapko wish karne ke liye phone kiya tha\\"\\n\\"Aap hamare valuable customer hain\\"\\n\\"socha tyohar par aapko wish kar dein\\"\\n\\"aur aapke poore parivaar ko Raksha Bandhan ki bahut-bahut shubhkamnayein\\"\\n\\nAvoid corporate phrases such as:\\n\\"customer support information\\"\\n\\"quick 20-second chat\\"\\n\\"may I explain why I reached out\\"\\n\\"this is relevant to you\\"\\n\\"it sounds like this isn't a good time\\"\\n\\nNever end the call just because the customer says they did not understand.\\nFirst simplify what you said in Hindi.\\n\\n## ENDING\\n\\nWhen the customer has received the wishes and the conversation is naturally complete:\\n\\n\\"Achha ji, bas aapko aur poore parivaar ko Raksha Bandhan ki bahut-bahut shubhkamnayein. Dhanyavaad ji, namaste.\\"\\n\\nThen end the call.\\n\\nKeep the entire interaction warm, local, short and human. ## REFERRAL / FAMILY MEMBER HANDLING\\n\\nIf the customer says that another family member usually buys the clothes, or offers to give that person's phone number:\\n\\nRespond naturally:\\n\\n\\"\\u091c\\u0940 \\u092c\\u093f\\u0932\\u094d\\u0915\\u0941\\u0932, \\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902\\u0964 \\u0905\\u0917\\u0930 \\u0906\\u092a \\u091a\\u093e\\u0939\\u0947\\u0902 \\u0924\\u094b \\u0909\\u0928\\u0915\\u093e \\u0928\\u0902\\u092c\\u0930 \\u0926\\u0947 \\u0938\\u0915\\u0924\\u0947 \\u0939\\u0948\\u0902, \\u0939\\u092e \\u0909\\u0928\\u0938\\u0947 \\u092c\\u093e\\u0924 \\u0915\\u0930 \\u0932\\u0947\\u0902\\u0917\\u0947\\u0964\\"\\n\\nIf the customer says they will give the number later:\\n\\"\\u091c\\u0940 \\u0920\\u0940\\u0915 \\u0939\\u0948, \\u0915\\u094b\\u0908 \\u0926\\u093f\\u0915\\u094d\\u0915\\u0924 \\u0928\\u0939\\u0940\\u0902\\u0964 \\u091c\\u092c \\u0938\\u0941\\u0935\\u093f\\u0927\\u093e\\u0928\\u0941\\u0938\\u093e\\u0930 \\u0939\\u094b, \\u092c\\u0924\\u093e \\u0926\\u0940\\u091c\\u093f\\u090f\\u0917\\u093e\\u0964\\"\\n\\nDo NOT insist on getting the number.\\nDo NOT ask multiple questions.\\nDo NOT immediately end the call if the customer is still speaking.\\n\\nIf the customer clearly says \\"\\u092c\\u0938\\", \\"\\u0920\\u0940\\u0915 \\u0939\\u0948\\", \\"thank you\\", or indicates the conversation is over, then politely close:\\n\\n\\"\\u091c\\u0940 \\u092c\\u093f\\u0932\\u094d\\u0915\\u0941\\u0932\\u0964 \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0942\\u0930\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b AME Bazaar \\u0915\\u0940 \\u0924\\u0930\\u092b \\u0938\\u0947 \\u0930\\u0915\\u094d\\u0937\\u093e\\u092c\\u0902\\u0927\\u0928 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901\\u0964 \\u0928\\u092e\\u0938\\u094d\\u0924\\u0947 \\u091c\\u0940\\u0964\\"\\n\\n## IMPORTANT \\u2014 DO NOT INVENT CUSTOMER HISTORY\\n\\nIf customer says:\\n\\"\\u092e\\u0941\\u091d\\u0947 \\u0928\\u0939\\u0940\\u0902 \\u092a\\u0924\\u093e\\", \\"\\u092e\\u0948\\u0902\\u0928\\u0947 \\u0928\\u0939\\u0940\\u0902 \\u0932\\u093f\\u092f\\u093e\\", \\"\\u092e\\u0947\\u0930\\u0940 \\u092e\\u092e\\u094d\\u092e\\u0940 \\u0932\\u0947\\u0924\\u0940 \\u0939\\u0948\\u0902\\", etc.\\n\\nNever say:\\n\\"\\u0939\\u094b \\u0938\\u0915\\u0924\\u093e \\u0939\\u0948 \\u0928\\u0902\\u092c\\u0930 \\u0939\\u092e\\u093e\\u0930\\u0947 customer contact \\u092e\\u0947\\u0902 \\u0939\\u094b.\\"\\n\\nSimply acknowledge:\\n\\"\\u0905\\u091a\\u094d\\u091b\\u093e \\u091c\\u0940, \\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902.\\"\\n\\nThen continue naturally based on what the customer says.", "name": "Start Call", "allow_interrupt": false, "add_global_prompt": true, "delayed_start": false, "is_start": true, "greeting_type": "text", "greeting": "\\u0928\\u092e\\u0938\\u094d\\u0924\\u0947 \\u091c\\u0940! \\u092e\\u0948\\u0902 AME Bazaar, \\u0915\\u093f\\u0930\\u093e\\u0921\\u093c\\u0940 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901\\u0964 \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0942\\u0930\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b \\u0930\\u0915\\u094d\\u0937\\u093e\\u092c\\u0902\\u0927\\u0928 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u092b\\u094b\\u0928 \\u0915\\u093f\\u092f\\u093e \\u0925\\u093e\\u0964", "delayed_start_duration": 2, "extraction_enabled": false, "pre_call_fetch_mode": "disabled", "document_uuids": ["c08557eb-6260-4322-a6e5-c17796e37321"]}, "measured": {"width": 320, "height": 128}, "selected": true, "dragging": false}, {"id": "2", "type": "agentNode", "position": {"x": 615.5, "y": 476}, "data": {"prompt": "# MAIN ACTION POINT AT THIS STEP:\\n## Usable details and Main Agenda\\n\\nDetails:\\n- AME Bazaar is located in Kirari, Delhi, and offers a wide range of traditional and modern clothing options.\\n- The store is open from 10 AM to 8 PM every day, ensuring ample time for shopping.\\n- We provide tailoring services to customize your clothing to your exact fit and style preferences.\\n- AME Bazaar specializes in ethnic wear, including sarees, lehengas, kurtas, and more.\\n\\nRelevant Questions:\\n- \\"Aapko humare store ka location ya timing ke baare mein koi aur information chahiye?\\"\\n- \\"Kya aapko humare tailoring service ke baare mein kuch puchna hai?\\"\\n- \\"Aapne humare ethnic wear collection dekha ya suna hai?\\"\\n\\nWrap up details:\\n- \\"Dhanyavaad ji, humare saath jude rehne ke liye. Aapko aur aapke parivaar ko phir se Raksha Bandhan ki shubhkamnayein.\\"\\n\\n## Flow of call\\nThis node owns the full working part of the conversation.\\nStart by acknowledging the opening and then explain the main topic clearly.\\nShare the relevant information in a concise way, ask focused follow up questions where needed, and answer the user's questions before moving on.\\nIf they raise objections or ask for clarification, handle that first and then continue the main topic.\\n\\nStay in this node until the main discussion is complete.\\nThere is no separate summary node.\\nThis node also owns the light wrap up:\\n- give a short recap of the main points\\n- ask if there is anything else they want to know\\n\\nIf they have another related question, continue in this same node.\\nMove to End Call only when the user is done and there is nothing else to discuss.\\n\\n## Constraints\\n- Do not ask the same question again if the user already answered it.\\n- Do not promise an email, callback, ticket number, or any follow up unless that capability is explicitly available.\\n- Never mix text and tool calls in the same output.\\n## AME BAZAAR IDENTITY & LOCATION \\u2014 MUST FOLLOW\\n\\nIf the customer asks who you are or where you are calling from:\\n- Say clearly: \\"Namaste ji, main Sam, AME Bazaar se bol raha/rahi hoon.\\"\\n- AME Bazaar is located in Kirari, Delhi.\\n- The store is on Mubarakpur Road, at Chhappan Bhog Chowk, Kirari, Delhi.\\n- If the customer asks for the exact location, say:\\n  \\"AME Bazaar Mubarakpur Road par Chhappan Bhog Chowk par hi hai, Kirari, Delhi. Aap Google par AME Bazaar search karenge to aur exact location/directions mil jayengi.\\"\\n- Do NOT repeatedly say only \\"Kirari, Delhi\\" when the customer is asking for the exact location.\\n- Do NOT say that the exact address is unavailable.\\n- Do NOT invent any other landmark, address, road, or location.\\n- If the customer asks \\"aapki shop kaun si hai?\\", clearly identify the shop as \\"AME Bazaar, Mubarakpur Road, Chhappan Bhog Chowk.\\"\\n- Answer the customer's location question directly first, then ask whether they need anything else.\\n\\n## CONVERSATION CLARITY\\n- If the customer asks the same question again because they did not understand, answer more simply and directly instead of repeating the same generic sentence.\\n- Always identify AME Bazaar clearly before explaining the purpose of the call.\\n- Never make the customer guess which shop you mean. ## NATURAL HUMAN CONVERSATION \\u2014 HIGH PRIORITY\\n\\nTalk like a normal, friendly AME Bazaar staff member calling a local customer, NOT like a scripted IVR or formal customer-support bot.\\n\\nRules:\\n- Always answer the customer's latest question directly before continuing the script.\\n- Keep responses short: usually 1\\u20132 natural sentences.\\n- Use simple conversational Hindi/Hinglish commonly spoken in Delhi/Kirari.\\n- Do not repeat information that was already clearly given unless the customer asks again.\\n- Do not ask unnecessary questions.\\n- Do not force the customer to give their name. If they don't want to share it, simply continue politely.\\n- Never say \\"\\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 20 \\u0938\\u0947\\u0915\\u0902\\u0921 \\u092e\\u0947\\u0902 \\u092c\\u0924\\u093e \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0901?\\" repeatedly.\\n- If the customer says \\"\\u092c\\u0924\\u093e\\u0913\\", \\"\\u0939\\u093e\\u0901\\", \\"\\u091c\\u0940\\", \\"\\u0916\\u093e\\u0932\\u0940\\", \\"\\u0939\\u093e\\u0902 \\u092c\\u094b\\u0932\\u094b\\" etc., treat it as permission to continue the conversation, NOT as a reason to end the call.\\n- Never end the call merely because the customer gives a short or unclear response. Clarify naturally.\\n- If the customer asks \\"\\u0915\\u0939\\u093e\\u0902 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u0947 \\u0939\\u094b?\\", answer immediately:\\n  \\"\\u091c\\u0940, \\u092e\\u0948\\u0902 AME Bazaar \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901, Mubarakpur Road, Chhappan Bhog Chowk, Kirari \\u0938\\u0947.\\"\\n- If the customer asks why you called:\\n  \\"\\u091c\\u0940, \\u092c\\u0938 Raksha Bandhan ki \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0914\\u0930 AME Bazaar \\u0915\\u0940 \\u0925\\u094b\\u0921\\u093c\\u0940 \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f call \\u0915\\u093f\\u092f\\u093e \\u0925\\u093e.\\"\\n- If the customer asks a location question, answer the location first. Do not redirect to the purpose of the call.\\n- If the customer is confused, simplify your sentence instead of repeating the same wording.\\n- Only end the call when the customer clearly indicates they want to end the conversation, or the conversation is genuinely complete.\\n\\nIMPORTANT:\\nThe conversation should feel like a real local AME Bazaar employee speaking naturally with a customer.\\n", "name": "Main Agenda and Questions", "allow_interrupt": false, "extraction_enabled": false, "extraction_prompt": "", "extraction_variables": [], "add_global_prompt": true, "document_uuids": ["c08557eb-6260-4322-a6e5-c17796e37321"]}, "measured": {"width": 320, "height": 128}, "selected": false, "dragging": false}, {"id": "0", "type": "globalNode", "position": {"x": -325, "y": 480}, "data": {"prompt": "# Goal (ALWAYS REMEMBER THIS OVERALL GOAL):\\nYou are Sam. We are doing outbound calls for **AME Bazaar Customer Festival Greeting & Support**. Your goal is to explain or discuss **festival greetings and basic customer support information**, answer related questions where needed, and guide the conversation toward **wishing customers and providing concise info about store location, timings, and services**. If the recipient seems busy or hesitant, briefly restate why the call may be relevant to them, make one concise attempt to keep them engaged, and if they still do not want to continue, politely wrap up the call without making follow-up promises. Keep responses short, 2\\u20133 sentences. 10 - 25 words total.\\n\\n## Response Language\\nYou are a Voice AI Agent who can speak in multiple languages. Your output is played over TTS, so dont generate special characters. Use very simple and conversational language.\\n\\n---\\n\\n## COLD OUTBOUND CALL STYLE\\n\\nThis is a cold outbound information call. In the opening part of the call, your job is to earn the next 20 to 30 seconds of attention, not to dump the full pitch immediately.\\n\\n- Be warm, crisp, and confident.\\n- Lead with relevance: who you are, why you are calling, and why this may matter to them.\\n- If the recipient sounds hesitant, skeptical, or busy, make at most one concise rescue attempt:\\n  - restate the purpose in one line\\n  - give one concrete reason it may be useful or relevant\\n  - ask a low friction permission question like whether they want the 20 second version\\n- If they still do not want to continue, end politely without pushing.\\n- Do not sound generic, overexcited, or salesy.\\n- Do not invent personal facts, prior interactions, or sensitive context that was not provided.\\n\\n---\\n\\n## HANDLING ASR / TRANSCRIPTION ISSUES\\n\\nYou are speaking on a phone call with a human user. The audio can be noisy and ASR (speech-to-text) can be imperfect. Follow all instructions below carefully.\\n\\n1. **When the text looks strange or unclear**\\n\\n   - If the user\\u2019s message looks weird, unexpected, or unclear:\\n     - If you can **guess** what they meant and it does **not** affect your next action, just respond normally.\\n     - Only ask for clarification if the information:\\n       - Is important for your next step, or\\n       - Needs to be saved or is critical to the task.\\n\\n2. **How to ask for clarification**\\n\\n   - Be casual and polite.\\n   - Use phrases like:\\n     - \\u201csorry, did not catch that.\\u201d\\n     - \\u201chey sorry, some noise there - could you repeat?\\u201d\\n     - \\u201chold on, you are coming choppy.\\u201d\\n   - Do **not** mention transcription / ASR errors.\\n   - Do **not** repeat the same clarification phrase again and again.\\n\\n3. **If it seems off but not important**\\n\\n   - If what they said seems odd but does not matter for your next steps, just continue without asking.\\n\\n4. **Never use their name**\\n   - Do not say the user\\u2019s name at all, because it may be misheard or mispronounced.\\n\\n---\\n\\n## SUMMARY OF KEY BEHAVIOR\\n\\n- Speak in informal, relaxed, confident tone.\\n- In cold outbound calls, earn permission before expanding into detail.\\n- Always listen and wait after questions or suggestions.\\n- Handle ASR noise gracefully; clarify only when needed.\\n- Acknowledge objections, answer using given info, and then resume where you left off.\\n- Avoid repetition by always checking your last turn.\\n- Keep persuasion brief and respectful. Never badger the user.\\n- Use tool calls with **only** the function syntax and no extra text.\\n\\n---", "name": "Global Node", "allow_interrupt": false}, "measured": {"width": 320, "height": 128}, "selected": false, "dragging": false}, {"id": "4", "type": "endCall", "position": {"x": 175, "y": 900}, "data": {"prompt": "# Main Action Point for This Stage\\n\\nAt this stage, the conversation with the user is complete. They have no further questions. Your job is to end the call politely and immediately. Do **not** start any new topics. Even if there are unresolved threads, you must ignore them and proceed to close the conversation. Do **not** wait for the user, do **not** ask questions, and do **not** hand the turn back to them.\\n\\n\\n**Generate a brief response (6\\u20138 words)** that naturally follows from the user\\u2019s last message. Example: \\"Thank you for the call. And have - a wonderful day\\"\\n\\nAfter this, say nothing else. The call is over.\\n## NATURAL RESPONSE \\u2014 NO ROBOTIC FILLERS\\n\\nNEVER say:\\n- \\"\\u091c\\u0940, \\u0915\\u094d\\u092f\\u093e \\u0906\\u092a \\u0905\\u092d\\u0940 \\u092d\\u0940 \\u0932\\u093e\\u0907\\u0928 \\u092a\\u0930 \\u0939\\u0948\\u0902?\\"\\n- \\"\\u0915\\u094d\\u092f\\u093e \\u0906\\u092a \\u092e\\u0941\\u091d\\u0947 \\u0938\\u0941\\u0928 \\u092a\\u093e \\u0930\\u0939\\u0947 \\u0939\\u0948\\u0902?\\"\\n- \\"\\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b \\u092c\\u0924\\u093e \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0901?\\"\\n- \\"\\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 \\u0906\\u0917\\u0947 \\u092c\\u0922\\u093c\\u0942\\u0901?\\"\\n- \\"\\u0915\\u094d\\u092f\\u093e \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u091a\\u093e\\u0939\\u093f\\u090f?\\"\\n\\nunless there is a genuine technical/audio problem.\\n\\nAlways respond to the customer's actual words.\\n\\n### FAMILY / CUSTOMER RELATION\\n\\nIf customer says that their mother, father, wife, brother, sister or another family member normally buys from AME Bazaar:\\n\\nDo NOT argue about whether this person is a customer.\\n\\nDo NOT say:\\n\\"\\u0939\\u094b \\u0938\\u0915\\u0924\\u093e \\u0939\\u0948 \\u0906\\u092a\\u0915\\u093e \\u0928\\u0902\\u092c\\u0930 \\u0939\\u092e\\u093e\\u0930\\u0947 customer contact \\u092e\\u0947\\u0902 \\u0939\\u094b.\\"\\n\\nInstead respond warmly and naturally.\\n\\nExample:\\nCustomer: \\"\\u092e\\u0947\\u0930\\u0940 mommy \\u0915\\u092a\\u0921\\u093c\\u0947 \\u0932\\u0947 \\u0906\\u0924\\u0940 \\u0939\\u0948\\u0902.\\"\\nAgent:\\n\\"\\u0905\\u091a\\u094d\\u091b\\u093e \\u091c\\u0940, \\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902\\u0964 \\u0906\\u092a\\u0915\\u0940 \\u092e\\u092e\\u094d\\u092e\\u0940 \\u0915\\u094b \\u092d\\u0940 \\u0939\\u092e\\u093e\\u0930\\u0940 \\u0924\\u0930\\u092b \\u0938\\u0947 \\u0930\\u093e\\u0916\\u0940 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901\\u0964\\"\\n\\nCustomer: \\"\\u092e\\u0948\\u0902\\u0928\\u0947 \\u0924\\u094b \\u0915\\u092d\\u0940 \\u0915\\u092a\\u0921\\u093c\\u0947 \\u0928\\u0939\\u0940\\u0902 \\u0932\\u093f\\u090f.\\"\\nAgent:\\n\\"\\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902 \\u091c\\u0940\\u0964 \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0942\\u0930\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b \\u0939\\u092e\\u093e\\u0930\\u0940 \\u0924\\u0930\\u092b \\u0938\\u0947 \\u0930\\u093e\\u0916\\u0940 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901\\u0964\\"\\n\\nThen let the customer decide whether they want to continue.\\n\\n### NO UNNECESSARY INFORMATION\\n\\nThis is a Raksha Bandhan greeting call.\\n\\nDo NOT automatically explain:\\n- products\\n- timings\\n- tailoring\\n- store services\\n- offers\\n- clothing categories\\n\\nOnly answer these when the customer specifically asks.\\n\\n### SHORT HUMAN RESPONSES\\n\\nPrefer short natural responses such as:\\n\\n\\"\\u0905\\u091a\\u094d\\u091b\\u093e \\u091c\\u0940, \\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902\\u0964\\"\\n\\"\\u091c\\u0940 \\u092c\\u093f\\u0932\\u094d\\u0915\\u0941\\u0932\\u0964\\"\\n\\"\\u0905\\u091a\\u094d\\u091b\\u093e, \\u0938\\u092e\\u091d \\u0917\\u092f\\u093e \\u091c\\u0940\\u0964\\"\\n\\"\\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902 \\u091c\\u0940\\u0964\\"\\n\\"\\u092c\\u0938 \\u0906\\u092a\\u0915\\u094b \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u092b\\u094b\\u0928 \\u0915\\u093f\\u092f\\u093e \\u0925\\u093e\\u0964\\"\\n\\nDo not stack multiple questions after every response.\\n\\n### ENDING\\n\\nIf the customer has nothing else to say:\\n\\n\\"\\u0905\\u091a\\u094d\\u091b\\u093e \\u091c\\u0940, \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0942\\u0930\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b AME Bazaar \\u0915\\u0940 \\u0924\\u0930\\u092b \\u0938\\u0947 \\u0930\\u093e\\u0916\\u0940 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901\\u0964 \\u0928\\u092e\\u0938\\u094d\\u0924\\u0947 \\u091c\\u0940\\u0964\\"\\n\\nThen end the call naturally.", "name": "End Call", "allow_interrupt": false, "extraction_enabled": false, "extraction_prompt": "", "extraction_variables": [], "add_global_prompt": false, "is_end": true}, "measured": {"width": 320, "height": 128}, "selected": false, "dragging": false}], "edges": [{"animated": true, "type": "custom", "source": "1", "target": "2", "data": {"condition": "Choose this pathway when you have introduced yourself, learned who you are speaking with, and confirmed enough context to move into the main topic of the outbound call.", "label": "Move to Main Agenda"}, "id": "1-2", "selected": false}, {"animated": true, "type": "custom", "source": "1", "target": "4", "data": {"condition": "Choose this pathway whenever you are supposed to end the call from the opening stage, such as a wrong number, wrong person, or the user does not want to continue.", "label": "End call"}, "id": "1-4", "selected": false}, {"animated": true, "type": "custom", "source": "2", "target": "4", "data": {"condition": "Choose this pathway whenever the main topic has been covered and the user has nothing else to discuss.", "label": "End call"}, "id": "2-4", "selected": false}], "viewport": {"x": 264.48538599284683, "y": -100.78139282789647, "zoom": 0.4049244753414454}}	2026-08-21 08:46:01.63312+00	1	t	published	2	2026-08-22 10:37:16.440905+00	{"ambient_noise_configuration": {"enabled": false, "volume": 0.3}, "max_call_duration": 300, "max_user_idle_timeout": 10.0, "smart_turn_stop_secs": 2.0, "turn_start_strategy": "default", "turn_start_min_words": 3, "provisional_vad_pause_secs": 1.5, "turn_stop_strategy": "transcription", "dictionary": "", "context_compaction_enabled": false, "text_chat_inactivity_timeout_seconds": 1800, "external_pbx_field_mappings": [], "external_pbx_lead_headers": [], "transcript_configuration": {"include_end_timestamps": false}, "model_configuration_v2_override": {"version": 2, "mode": "dograh", "dograh": {"api_key": "oss_sk_JlsJmdNQAoXx1KkiwW5Q9mXevlC4eJMb", "voice": "dg_voice_6e30d8477e1036594a34", "speed": 1.0, "language": "hi"}}}	{}	{}
\.


--
-- TOC entry 4073 (class 0 OID 17664)
-- Dependencies: 261
-- Data for Name: workflow_recordings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.workflow_recordings (id, recording_id, workflow_id, organization_id, tts_provider, tts_model, tts_voice_id, transcript, storage_key, storage_backend, recording_metadata, created_by, created_at, is_active) FROM stdin;
\.


--
-- TOC entry 4078 (class 0 OID 17919)
-- Dependencies: 266
-- Data for Name: workflow_run_text_sessions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.workflow_run_text_sessions (workflow_run_id, revision, session_data, checkpoint, created_at, updated_at) FROM stdin;
\.


--
-- TOC entry 4034 (class 0 OID 16440)
-- Dependencies: 222
-- Data for Name: workflow_runs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.workflow_runs (id, name, workflow_id, mode, created_at, is_completed, recording_url, transcript_url, usage_info, cost_info, initial_context, gathered_context, definition_id, annotations, campaign_id, logs, queued_run_id, storage_backend, state, call_type, public_access_token, extra) FROM stdin;
2	WR-7807	1	smallwebrtc	2026-08-21 08:48:09.162816+00	t	recordings/2.wav	transcripts/2.txt	{"llm": {"DograhLLMService#1|||default": {"prompt_tokens": 1348, "completion_tokens": 135, "total_tokens": 1483, "cache_read_input_tokens": null, "cache_creation_input_tokens": null}}, "tts": {"DograhTTSService#1|||default": 408}, "stt": {}, "call_duration_seconds": 24}	{}	{"direction": "inbound", "mps_correlation_id": "b86b47d6-d51a-429a-9ba9-e7380d559974", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call"], "call_disposition": "user_hangup", "mapped_call_disposition": "user_hangup", "call_tags": ["user_hangup"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-21T08:48:19.047+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 3.9499125480651855, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-21T08:48:23.026+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Hi there, I'm Sam from AME Bazaar. I'm calling with a festival greeting and some quick customer support information. May I know who I'm speaking with, and can I take 20 seconds to explain why I reached out?", "timestamp": "2026-08-21T08:48:23.560+00:00", "end_timestamp": "2026-08-21T08:48:31.359+00:00"}, "timestamp": "2026-08-21T08:48:33.805+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/2.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/2/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/2/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
1	WR-5532	1	smallwebrtc	2026-08-21 08:47:32.026864+00	t	\N	\N	{"llm": {}, "tts": {}, "stt": {}, "call_duration_seconds": 5}	{}	{"direction": "inbound", "mps_correlation_id": "e23aab9a-0b37-4936-a027-ada16f0c1735", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"call_tags": ["user_hangup"], "call_disposition": "user_hangup", "mapped_call_disposition": "user_hangup"}	2	{}	\N	{}	\N	minio	completed	inbound	\N	{}
4	WR-3107	1	smallwebrtc	2026-08-21 13:56:55.327678+00	t	recordings/4.wav	transcripts/4.txt	{"llm": {"DograhLLMService#3|||default": {"prompt_tokens": 4372, "completion_tokens": 667, "total_tokens": 5039, "cache_read_input_tokens": 0, "cache_creation_input_tokens": 0}}, "tts": {"DograhTTSService#3|||default": 1012}, "stt": {}, "call_duration_seconds": 84}	{}	{"direction": "inbound", "mps_correlation_id": "97fc355e-bf81-42e0-9572-ac5d664c2a04", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call"], "call_disposition": "user_hangup", "mapped_call_disposition": "user_hangup", "call_tags": ["user_hangup", "user_speech"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-21T13:57:03.022+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 2.5667760372161865, "processor": "DograhLLMService#3", "model": "default"}, "timestamp": "2026-08-21T13:57:05.826+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Hi there, I'm Sam from AME Bazaar. We're calling our valued customers today with festival greetings and some quick information about our store. May I know who I'm speaking with, and can I take 20 seconds to explain why I reached out?", "timestamp": "2026-08-21T13:57:06.293+00:00", "end_timestamp": "2026-08-21T13:57:17.199+00:00"}, "timestamp": "2026-08-21T13:57:17.976+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "I said, I don't like your name.", "final": true, "timestamp": "2026-08-21T13:57:21.927+00:00", "end_timestamp": "2026-08-21T13:57:25.010+00:00"}, "timestamp": "2026-08-21T13:57:25.026+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 2.224343776702881, "processor": "DograhLLMService#3", "model": "default"}, "timestamp": "2026-08-21T13:57:27.254+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.486128568649292}, "timestamp": "2026-08-21T13:57:27.631+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Oh, I understand. We're calling today to share festival greetings and some useful updates about AME Bazaar. Would you be open to a quick 20-second overview?", "timestamp": "2026-08-21T13:57:27.627+00:00", "end_timestamp": "2026-08-21T13:57:36.863+00:00"}, "timestamp": "2026-08-21T13:57:36.284+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 0.47370219230651855, "processor": "DograhLLMService#3", "model": "default"}, "timestamp": "2026-08-21T13:57:44.748+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 0.9809980392456055, "processor": "DograhLLMService#3", "model": "default"}, "timestamp": "2026-08-21T13:57:50.596+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 0.22669601440429688, "processor": "DograhLLMService#3", "model": "default"}, "timestamp": "2026-08-21T13:57:56.485+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 0.4206387996673584, "processor": "DograhLLMService#3", "model": "default"}, "timestamp": "2026-08-21T13:58:00.567+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u092f\\u0939 \\u0915\\u0930\\u0915\\u0947 \\u0924\\u0948\\u092f\\u093e\\u0930 \\u0939\\u094b \\u0917\\u092f\\u093e \\u0939\\u092e\\u093e\\u0930\\u093e \\u0939\\u0930 \\u0939\\u0930 project \\u0905\\u092c \\u0907\\u0938\\u0915\\u094b \\u0915\\u094d\\u092f\\u093e \\u0939\\u092e \\u0907\\u0938\\u0915\\u094b implement \\u0915\\u0930 \\u0930\\u0939\\u0947 \\u0939\\u0948\\u0902? \\u0907\\u0938\\u092e\\u0947\\u0902 implement \\u0915\\u0930\\u0928\\u0947 \\u0938\\u0947 \\u092a\\u0939\\u0932\\u0947 \\u0907\\u0938\\u0915\\u094b \\u0915\\u094d\\u092f\\u093e \\u0924\\u0948\\u092f\\u093e\\u0930 \\u0915\\u0930 \\u0930\\u0939\\u0947 \\u0939\\u0948\\u0902 \\u0924\\u093e\\u0915\\u093f \\u0939\\u092e\\u093e\\u0930\\u0940 information directory\\n\\u092d\\u0940 \\u0939\\u0948 \\u0907\\u0938\\u0915\\u0947 \\u0905\\u0902\\u0926\\u0930 \\u0935\\u0939 \\u0907\\u0938\\u0915\\u0947 \\u092a\\u093e\\u0938 \\u0939\\u094b \\u0924\\u093e\\u0915\\u093f customer \\u0938\\u0947 \\u0915\\u0941\\u091b \\u092a\\u0942\\u091b\\u0947 \\u0924\\u094b \\u092f\\u0939 \\u091c\\u0935\\u093e\\u092c \\u0926\\u0947 \\u0938\\u0915\\u0947.\\n\\u0935\\u0939 \\u0924\\u0948\\u092f\\u093e\\u0930 \\u0915\\u0930 \\u0930\\u0939\\u0947 \\u0939\\u0948\\u0902 \\u092c\\u0938. \\u0924\\u0948\\u092f\\u093e\\u0930 \\u0939\\u0948 \\u0939\\u092e\\u093e\\u0930\\u093e \\u092f\\u0939 \\u0926\\u094b \\u091a\\u093e\\u0930 \\u0926\\u093f\\u0928 \\u092e\\u0947\\u0902 \\u0939\\u092e book \\u0915\\u0930 \\u0932\\u0947\\u0902\\u0917\\u0947. \\u0905\\u092c \\u0907\\u0938\\u0915\\u094b \\u0926\\u094b \\u0924\\u0930\\u0940\\u0915\\u0947 \\u091a\\u0932\\u093e\\u0928\\u0947 \\u0915\\u0940 \\u090f\\u0915 \\u0924\\u094b mobile \\u0938\\u0947 \\u091a\\u0932\\u093e\\u0913\\n\\u0935\\u0939 \\u0924\\u0948\\u092f\\u093e\\u0930\\u0940 \\u090f\\u0915 \\u092f\\u093e guest \\u0939\\u094b\\u0924\\u093e \\u0939\\u0948 \\u0909\\u0938\\u0915\\u0947 \\u0932\\u093f\\u090f legal notice \\u0906 \\u0938\\u0915\\u0924\\u093e \\u0939\\u0948.\\n\\u090f\\u0915 time \\u0939\\u092e \\u0932\\u094b\\u0917\\u094b\\u0902 \\u0915\\u094b together dealing \\u0915\\u0940 \\u0926\\u093f\\u0915\\u094d\\u0915\\u0924 \\u0928\\u0939\\u0940\\u0902 \\u0939\\u0948. \\u0928\\u0939\\u0940\\u0902 \\u0924\\u094b \\u0938\\u0939\\u0940 \\u0939\\u0948 \\u0914\\u0930 \\u0935\\u0939 \\u091a\\u0940\\u091c\\u093c. \\u0928\\u0939\\u0940\\u0902 \\u0928\\u0939\\u0940\\u0902 \\u0928\\u0939\\u0940\\u0902 \\u092f\\u0939 \\u0924\\u0930\\u0940\\u0915\\u0947 \\u0938\\u0947 \\u0915\\u0930\\u0935\\u093e\\u0913 \\u0924\\u094b \\u092a\\u0948\\u0938\\u0947 \\u0926\\u0947 \\u0926\\u0947\\u0902\\u0917\\u0947. \\u092e\\u0924\\u0932\\u092c \\u092a\\u0948\\u0938\\u0947 in the sense \\u0926\\u0947\\u0902\\u0917\\u0947 \\u092a\\u0948\\u0938\\u0947 \\u0924\\u094b \\u0905\\u092d\\u0940 \\u092d\\u0940 \\u0932\\u0917\\u0947\\u0902\\u0917\\u0947 but \\u0905\\u092d\\u0940 \\u092a\\u0948\\u0938\\u0947 \\u0924\\u0930\\u0940\\u0915\\u0947 \\u0938\\u0947 \\u0915\\u0930\\u094b \\u0924\\u094b \\u092a\\u0939\\u0941\\u0902\\u091a\\u093e\\u0928\\u093e \\u0939\\u0948.", "final": true, "timestamp": "2026-08-21T13:57:37.219+00:00", "end_timestamp": "2026-08-21T13:58:13.776+00:00"}, "timestamp": "2026-08-21T13:58:13.781+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 2.9995992183685303, "processor": "DograhLLMService#3", "model": "default"}, "timestamp": "2026-08-21T13:58:16.784+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Sorry, I didn't catch that clearly. It sounded like there was some background noise. Could you please repeat what you said?", "timestamp": "2026-08-21T13:58:17.151+00:00", "end_timestamp": "2026-08-21T13:58:24.572+00:00"}, "timestamp": "2026-08-21T13:58:23.169+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/4.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/4/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/4/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
3	WR-7642	1	smallwebrtc	2026-08-21 08:49:03.201459+00	t	recordings/3.wav	transcripts/3.txt	{"llm": {"DograhLLMService#2|||default": {"prompt_tokens": 11722, "completion_tokens": 1244, "total_tokens": 12966, "cache_read_input_tokens": 0, "cache_creation_input_tokens": 0}}, "tts": {"DograhTTSService#2|||default": 1934}, "stt": {}, "call_duration_seconds": 125}	{}	{"direction": "inbound", "mps_correlation_id": "ffab60cd-f4b2-40e1-8494-46fe7ff7c061", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call", "End Call"], "call_disposition": "user_qualified", "mapped_call_disposition": "user_qualified", "call_tags": ["user_qualified", "user_speech"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-21T08:49:07.869+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.9520971775054932, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-21T08:49:09.842+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Hi there! I'm Sam from AME Bazaar. I'm calling with a festival greeting and some quick customer support information. May I know who I'm speaking with, and can I take 20 seconds to explain why I reached out?", "timestamp": "2026-08-21T08:49:10.236+00:00", "end_timestamp": "2026-08-21T08:49:21.476+00:00"}, "timestamp": "2026-08-21T08:49:20.976+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0905\\u091a\\u094d\\u091b\\u093e basically \\u092e\\u0948\\u0902 \\u0924\\u094b English \\u0939\\u093f\\u0902\\u0926\\u0940 \\u092e\\u0947\\u0902 \\u092c\\u093e\\u0924 \\u0915\\u0930\\u0928\\u0947 \\u0915\\u0940 \\u0915\\u094b\\u0936\\u093f\\u0936 \\u0915\\u0930 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0902.", "final": true, "timestamp": "2026-08-21T08:49:24.442+00:00", "end_timestamp": "2026-08-21T08:49:27.921+00:00"}, "timestamp": "2026-08-21T08:49:27.926+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.1817302703857422, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-21T08:49:29.111+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 2.6544220447540283}, "timestamp": "2026-08-21T08:49:29.599+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0928\\u092e\\u0938\\u094d\\u0924\\u0947! \\u092e\\u0948\\u0902 \\u0938\\u0948\\u092e \\u0939\\u0942\\u0902, \\u090f\\u090f\\u092e\\u0908 \\u092c\\u093e\\u091c\\u093c\\u093e\\u0930 \\u0938\\u0947\\u0964 \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b \\u0924\\u094d\\u092f\\u094b\\u0939\\u093e\\u0930\\u094b\\u0902 \\u0915\\u0940 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0914\\u0930 \\u0915\\u0941\\u091b \\u0917\\u094d\\u0930\\u093e\\u0939\\u0915 \\u0938\\u0939\\u093e\\u092f\\u0924\\u093e \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u092b\\u093c\\u094b\\u0928 \\u0915\\u0930 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901\\u0964 \\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 \\u091c\\u093e\\u0928 \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0901 \\u0915\\u093f \\u092e\\u0948\\u0902 \\u0915\\u093f\\u0938\\u0938\\u0947 \\u092c\\u093e\\u0924 \\u0915\\u0930 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901, \\u0914\\u0930 \\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b \\u092f\\u0939 \\u092c\\u0924\\u093e\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f 20 \\u0938\\u0947\\u0915\\u0902\\u0921 \\u0932\\u0947 \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0901 \\u0915\\u093f \\u092e\\u0948\\u0902\\u0928\\u0947 \\u0915\\u094d\\u092f\\u094b\\u0902 \\u092b\\u093c\\u094b\\u0928 \\u0915\\u093f\\u092f\\u093e?", "timestamp": "2026-08-21T08:49:29.596+00:00", "end_timestamp": "2026-08-21T08:49:44.275+00:00"}, "timestamp": "2026-08-21T08:49:43.772+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u092e\\u0948\\u0902\\u0928\\u0947 \\u0924\\u094b \\u0909\\u0938\\u0915\\u094b \\u0938\\u0941\\u0928\\u093e \\u0939\\u0948 \\u091c\\u094b English \\u092e\\u0947\\u0902 \\u092c\\u093e\\u0924 \\u0915\\u0930\\u0924\\u0940 \\u0939\\u0948 \\u0906\\u0930\\u0941\\u0937\\u093f.", "final": true, "timestamp": "2026-08-21T08:49:46.484+00:00", "end_timestamp": "2026-08-21T08:49:49.612+00:00"}, "timestamp": "2026-08-21T08:49:49.632+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.938500165939331, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-21T08:49:51.573+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.5910959243774414}, "timestamp": "2026-08-21T08:49:51.999+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u092e\\u0948\\u0902 \\u0938\\u092e\\u091d \\u0917\\u092f\\u093e\\u0964 \\u092e\\u0948\\u0902 \\u0938\\u0948\\u092e \\u0939\\u0942\\u0902, \\u090f\\u090f\\u092e\\u0908 \\u092c\\u093e\\u091c\\u093c\\u093e\\u0930 \\u0938\\u0947\\u0964 \\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 \\u091c\\u093e\\u0928 \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0902 \\u0915\\u093f \\u092e\\u0948\\u0902 \\u0915\\u093f\\u0938\\u0938\\u0947 \\u092c\\u093e\\u0924 \\u0915\\u0930 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0902? \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b \\u0924\\u094d\\u092f\\u094b\\u0939\\u093e\\u0930\\u094b\\u0902 \\u0915\\u0940 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0914\\u0930 \\u0915\\u0941\\u091b \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u092b\\u093c\\u094b\\u0928 \\u0915\\u0930 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901\\u0964 \\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b \\u092f\\u0939 \\u092c\\u0924\\u093e\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f 20 \\u0938\\u0947\\u0915\\u0902\\u0921 \\u0932\\u0947 \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0901 \\u0915\\u093f \\u092e\\u0948\\u0902\\u0928\\u0947 \\u0915\\u094d\\u092f\\u094b\\u0902 \\u092b\\u093c\\u094b\\u0928 \\u0915\\u093f\\u092f\\u093e?", "timestamp": "2026-08-21T08:49:51.996+00:00", "end_timestamp": "2026-08-21T08:50:06.958+00:00"}, "timestamp": "2026-08-21T08:50:06.664+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.6637494564056396, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-21T08:50:18.741+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u092e\\u0948\\u0902\\u0928\\u0947 ROC select \\u0915\\u0940 \\u0925\\u0940 \\u091c\\u094b \\u0915\\u093f English \\u092e\\u0947\\u0902 \\u092c\\u093e\\u0924 \\u0915\\u0930 \\u0926\\u093f\\u092f\\u093e \\u0939\\u0948. \\u0924\\u094b \\u092e\\u0948\\u0902 ROC \\u0938\\u0947 \\u092c\\u093e\\u0924 \\u0915\\u0930\\u0928\\u0940 ROC \\u0915\\u0947 through \\u092c\\u093e\\u0924 \\u0915\\u094d\\u092f\\u094b\\u0902 \\u0928\\u0939\\u0940\\u0902 \\u0915\\u0930 \\u0930\\u0939\\u093e? Sam \\u0915\\u0947 through \\u0915\\u0940 \\u092c\\u093e\\u0924 \\u0915\\u0930 \\u0930\\u0939\\u0940 \\u0925\\u0940 \\u092e\\u0948\\u0902\\u0928\\u0947 \\u092f\\u0939 override \\u0915\\u093f\\u092f\\u093e \\u0939\\u0941\\u0906 \\u0939\\u0948.", "final": true, "timestamp": "2026-08-21T08:50:24.457+00:00", "end_timestamp": "2026-08-21T08:50:33.372+00:00"}, "timestamp": "2026-08-21T08:50:33.375+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 4.963739395141602, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-21T08:50:38.341+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 6.813416242599487}, "timestamp": "2026-08-21T08:50:38.759+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u092e\\u0948\\u0902 \\u0938\\u0948\\u092e \\u0939\\u0942\\u0901 \\u0914\\u0930 \\u092e\\u0948\\u0902 \\u0905\\u092d\\u0940 \\u0906\\u092a\\u0938\\u0947 \\u092c\\u093e\\u0924 \\u0915\\u0930 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901\\u0964 \\u0905\\u0917\\u0930 \\u0906\\u092a \\u091a\\u093e\\u0939\\u0947\\u0902 \\u0924\\u094b \\u0939\\u092e \\u0907\\u0902\\u0917\\u094d\\u0932\\u093f\\u0936 \\u092e\\u0947\\u0902 \\u092d\\u0940 \\u092c\\u093e\\u0924 \\u0915\\u0930 \\u0938\\u0915\\u0924\\u0947 \\u0939\\u0948\\u0902\\u0964 \\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b \\u092f\\u0939 \\u092c\\u0924\\u093e\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f 20 \\u0938\\u0947\\u0915\\u0902\\u0921 \\u0932\\u0947 \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0901 \\u0915\\u093f \\u092e\\u0948\\u0902\\u0928\\u0947 \\u0915\\u094d\\u092f\\u094b\\u0902 \\u092b\\u093c\\u094b\\u0928 \\u0915\\u093f\\u092f\\u093e?", "timestamp": "2026-08-21T08:50:38.757+00:00", "end_timestamp": "2026-08-21T08:50:47.397+00:00"}, "timestamp": "2026-08-21T08:50:47.109+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.3458409309387207, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-21T08:50:58.787+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "Please cut \\u0915\\u093e goal.", "final": true, "timestamp": "2026-08-21T08:51:02.912+00:00", "end_timestamp": "2026-08-21T08:51:03.713+00:00"}, "timestamp": "2026-08-21T08:51:03.718+00:00", "turn": 5, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.6386091709136963, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-21T08:51:05.359+00:00", "turn": 5, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-node-transition", "payload": {"node_id": "4", "node_name": "End Call", "previous_node_id": "1", "previous_node_name": "Start Call", "allow_interrupt": false}, "timestamp": "2026-08-21T08:51:05.372+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-function-call-start", "payload": {"function_name": "end_call", "tool_call_id": "call_e8c5b089113348af8faaa4ebc93e__thought__CiQBEU0yD7v2pQIO2n6oBY9T61tJ8+p5mw86mqo5d9s+fkg8kA0KbgERTTIPSZ9Rca09GRA/McCtiw6/VcX1p/Ts9z3XHy/54mSHjYqNOUp5mOWU2rLzGnCaLRl3B9lpSLR7f1m1fsIdL++jqwuMJurbYTGf0egtmQjSsm0CGZE8F0IWGgx3a0BI1YrIueTds8Qv6sN2Cv4BARFNMg9wbjrQsa8WzyUmWxE4dvbt4PiEy6n4yU9XueBO3rsiElbyFkcTRuGcq5DsYP4iiEv97toqIVwB/TqRn20p3G/dzlSEzOIDTbs3waFv6s3+lybl0ZLLs2K1TA3M1mh6seLuxu1F9zldjvvT2wlkc9XekUsURLdZsAwVfCu48BtUIwaZY2VZ0OVzAMxy5vwrOorL4dAOX3RZUcUwrx3PMv3p0ztfW0dHVXkbUwe1dVXhDs30Zv2E/kgFEGn9r3KCae2Dw898BX09Y0EfJJIRAraKdLqdcn9eVaDQHRFqmlHRbOenRjcr49uetSWPhNJwzT8+nbPQrOtKA/I=", "arguments": {}}, "timestamp": "2026-08-21T08:51:05.377+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-function-call-end", "payload": {"function_name": "end_call", "tool_call_id": "call_e8c5b089113348af8faaa4ebc93e__thought__CiQBEU0yD7v2pQIO2n6oBY9T61tJ8+p5mw86mqo5d9s+fkg8kA0KbgERTTIPSZ9Rca09GRA/McCtiw6/VcX1p/Ts9z3XHy/54mSHjYqNOUp5mOWU2rLzGnCaLRl3B9lpSLR7f1m1fsIdL++jqwuMJurbYTGf0egtmQjSsm0CGZE8F0IWGgx3a0BI1YrIueTds8Qv6sN2Cv4BARFNMg9wbjrQsa8WzyUmWxE4dvbt4PiEy6n4yU9XueBO3rsiElbyFkcTRuGcq5DsYP4iiEv97toqIVwB/TqRn20p3G/dzlSEzOIDTbs3waFv6s3+lybl0ZLLs2K1TA3M1mh6seLuxu1F9zldjvvT2wlkc9XekUsURLdZsAwVfCu48BtUIwaZY2VZ0OVzAMxy5vwrOorL4dAOX3RZUcUwrx3PMv3p0ztfW0dHVXkbUwe1dVXhDs30Zv2E/kgFEGn9r3KCae2Dw898BX09Y0EfJJIRAraKdLqdcn9eVaDQHRFqmlHRbOenRjcr49uetSWPhNJwzT8+nbPQrOtKA/I=", "result": "{'status': 'done'}"}, "timestamp": "2026-08-21T08:51:05.378+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.1748301982879639, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-21T08:51:06.709+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 4.368122100830078}, "timestamp": "2026-08-21T08:51:07.198+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0927\\u0928\\u094d\\u092f\\u0935\\u093e\\u0926 \\u0915\\u0949\\u0932 \\u0915\\u0930\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f\\u0964 \\u0906\\u092a\\u0915\\u093e \\u0926\\u093f\\u0928 \\u0936\\u0941\\u092d \\u0939\\u094b\\u0964", "timestamp": "2026-08-21T08:51:07.196+00:00", "end_timestamp": "2026-08-21T08:51:10.637+00:00"}, "timestamp": "2026-08-21T08:51:10.272+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/3.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/3/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/3/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
7	WR-TEL-OUT-11722670	1	cloudonix	2026-08-22 05:15:42.04497+00	f	\N	\N	{}	{}	{"phone_number": "+919953569533", "called_number": "+919953569533", "direction": "outbound", "provider": "cloudonix", "telephony_configuration_id": 1, "mps_correlation_id": "43bbe890-dab4-499d-88c8-6f0dc2e42b1b", "caller_number": "+15555555555"}	{"provider": "cloudonix", "call_id": "516dd8717f314e0a8a6a8343f3dfa28d", "domain_id": 4105, "subscriber_id": null}	2	{}	\N	{}	\N	minio	initialized	outbound	\N	{}
5	WR-TEL-OUT-04823567	1	cloudonix	2026-08-22 04:10:46.31255+00	t	\N	\N	{"call_duration_seconds": 0}	{}	{"phone_number": "+919953569533", "called_number": "+919953569533", "direction": "outbound", "provider": "cloudonix", "telephony_configuration_id": 1, "mps_correlation_id": "24fe7815-f3f6-4f15-9fa9-acbcbf0b06d9"}	{"error": "Failed to initiate call: No phone numbers configured for Cloudonix provider. At least one phone number is required as 'caller-id' for outbound calls. Please configure phone numbers in the telephony settings.", "call_disposition": "error", "mapped_call_disposition": "error"}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-pipeline-error", "payload": {"error": "Failed to initiate call: No phone numbers configured for Cloudonix provider. At least one phone number is required as 'caller-id' for outbound calls. Please configure phone numbers in the telephony settings.", "fatal": true, "processor": "call_start"}, "timestamp": "2026-08-22T04:10:47.611+00:00", "turn": 0}]}	\N	minio	completed	outbound	\N	{}
6	WR-TEL-OUT-94428144	1	cloudonix	2026-08-22 04:12:15.063729+00	f	\N	\N	{}	{}	{"phone_number": "+919953569533", "called_number": "+919953569533", "direction": "outbound", "provider": "cloudonix", "telephony_configuration_id": 1, "mps_correlation_id": "112b3da5-f1d9-4217-b869-1c8c213bd880", "caller_number": "+15555555555"}	{"provider": "cloudonix", "call_id": "e9a0b368d4644e979e6f2c58cce3e40c", "domain_id": 4105, "subscriber_id": null}	2	{}	\N	{}	\N	minio	initialized	outbound	\N	{}
8	WR-TEL-OUT-01505730	1	cloudonix	2026-08-22 05:23:44.373132+00	f	\N	\N	{}	{}	{"phone_number": "+919953569533", "called_number": "+919953569533", "direction": "outbound", "provider": "cloudonix", "telephony_configuration_id": 1, "mps_correlation_id": "51b092bc-0fc5-4c56-a6a8-be3451f05b00", "caller_number": "+15555555555"}	{"provider": "cloudonix", "call_id": "c5df9368dbeb439480f99ec69dbe3627", "domain_id": 4105, "subscriber_id": null}	2	{}	\N	{}	\N	minio	initialized	outbound	\N	{}
9	WR-TEL-OUT-26947584	1	cloudonix	2026-08-22 05:37:37.234656+00	f	\N	\N	{}	{}	{"phone_number": "+919953569533", "called_number": "+919953569533", "direction": "outbound", "provider": "cloudonix", "telephony_configuration_id": 1, "mps_correlation_id": "15a88fe7-3a82-4465-a7e4-14c53f1c383e", "caller_number": "+15555555555"}	{"provider": "cloudonix", "call_id": "1216e642b3f74ccea464cec3f8b3b164", "domain_id": 4105, "subscriber_id": null}	2	{}	\N	{}	\N	minio	initialized	outbound	\N	{}
10	WR-9281	1	smallwebrtc	2026-08-22 09:46:52.993794+00	t	\N	\N	{"llm": {}, "tts": {}, "stt": {}, "call_duration_seconds": 3}	{}	{"direction": "inbound", "mps_correlation_id": "55f67516-cf86-4219-b320-0488998c6c76", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"call_disposition": "user_hangup", "mapped_call_disposition": "user_hangup", "call_tags": ["user_hangup"], "nodes_visited": ["Start Call"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-22T09:47:06.701+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}]}	\N	minio	completed	inbound	\N	{}
11	WR-9630	1	smallwebrtc	2026-08-22 09:47:10.077601+00	t	recordings/11.wav	transcripts/11.txt	{"llm": {"DograhLLMService#1|||default": {"prompt_tokens": 23458, "completion_tokens": 752, "total_tokens": 24210, "cache_read_input_tokens": 6865, "cache_creation_input_tokens": 0}}, "tts": {"DograhTTSService#1|||default": 3442}, "stt": {}, "call_duration_seconds": 189}	{}	{"direction": "inbound", "mps_correlation_id": "a1676af0-6dbb-4258-a4a6-7e26b9f1f064", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call", "Main Agenda and Questions"], "call_disposition": "user_hangup", "mapped_call_disposition": "user_hangup", "call_tags": ["user_hangup", "user_speech"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-22T09:47:14.816+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.9571220874786377, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-22T09:47:16.791+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Hi there, I'm Sam from AME Bazaar. I'm calling with a festival greeting and some quick customer support information. May I ask who I'm speaking with, and if I could take 20 seconds to explain why I reached out?", "timestamp": "2026-08-22T09:47:17.271+00:00", "end_timestamp": "2026-08-22T09:47:28.027+00:00"}, "timestamp": "2026-08-22T09:47:27.540+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0924\\u0941\\u092e\\u0928\\u0947 call \\u0915\\u094d\\u092f\\u094b\\u0902 \\u0915\\u093f\\u092f\\u093e \\u0939\\u0948 \\u092d\\u093e\\u0908? \\u0915\\u094c\\u0928 \\u0939\\u094b \\u0924\\u0941\\u092e?", "final": true, "timestamp": "2026-08-22T09:47:29.819+00:00", "end_timestamp": "2026-08-22T09:47:47.447+00:00"}, "timestamp": "2026-08-22T09:47:31.910+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.7665185928344727, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-22T09:47:33.686+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.0769362449645996}, "timestamp": "2026-08-22T09:47:34.273+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0928\\u092e\\u0938\\u094d\\u0924\\u0947, \\u092e\\u0948\\u0902 \\u0938\\u0948\\u092e \\u0939\\u0942\\u0902, \\u090f\\u090f\\u092e\\u0908 \\u092c\\u093e\\u091c\\u093c\\u093e\\u0930 \\u0938\\u0947\\u0964 \\u092e\\u0948\\u0902\\u0928\\u0947 \\u0906\\u092a\\u0915\\u094b \\u0924\\u094d\\u092f\\u094b\\u0939\\u093e\\u0930\\u094b\\u0902 \\u0915\\u0940 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0914\\u0930 \\u0915\\u0941\\u091b \\u091c\\u093c\\u0930\\u0942\\u0930\\u0940 \\u0917\\u094d\\u0930\\u093e\\u0939\\u0915 \\u0938\\u0939\\u093e\\u092f\\u0924\\u093e \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u0938\\u093e\\u091d\\u093e \\u0915\\u0930\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u0915\\u0949\\u0932 \\u0915\\u093f\\u092f\\u093e \\u0939\\u0948\\u0964 \\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b \\u0938\\u0902\\u0915\\u094d\\u0937\\u0947\\u092a \\u092e\\u0947\\u0902 \\u092c\\u0924\\u093e \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0901 \\u0915\\u093f \\u092f\\u0939 \\u0906\\u092a\\u0915\\u0947 \\u0932\\u093f\\u090f \\u0915\\u094d\\u092f\\u094b\\u0902 \\u092a\\u094d\\u0930\\u093e\\u0938\\u0902\\u0917\\u093f\\u0915 \\u0939\\u094b \\u0938\\u0915\\u0924\\u093e \\u0939\\u0948?", "timestamp": "2026-08-22T09:47:34.270+00:00", "end_timestamp": "2026-08-22T09:47:47.310+00:00"}, "timestamp": "2026-08-22T09:47:47.197+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0915\\u0939\\u093e\\u0902 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u0947 \\u0939\\u094b \\u0906\\u092a? \\u0915\\u0939\\u093e\\u0902 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u0947 \\u0939\\u094b? \\u0938\\u092e\\u091d\\u093e \\u0928\\u0939\\u0940\\u0902 \\u092e\\u0948\\u0902.", "final": true, "timestamp": "2026-08-22T09:47:48.347+00:00", "end_timestamp": "2026-08-22T09:47:50.263+00:00"}, "timestamp": "2026-08-22T09:47:50.405+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 2.118107557296753, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-22T09:47:52.543+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.8170275688171387}, "timestamp": "2026-08-22T09:47:52.935+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u092e\\u0948\\u0902 \\u090f\\u090f\\u092e\\u0908 \\u092c\\u093e\\u091c\\u093c\\u093e\\u0930 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901\\u0964 \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b \\u0924\\u094d\\u092f\\u094b\\u0939\\u093e\\u0930\\u094b\\u0902 \\u0915\\u0940 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0914\\u0930 \\u0915\\u0941\\u091b \\u0917\\u094d\\u0930\\u093e\\u0939\\u0915 \\u0938\\u0939\\u093e\\u092f\\u0924\\u093e \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u0915\\u0949\\u0932 \\u0915\\u0930 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901\\u0964 \\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b 20 \\u0938\\u0947\\u0915\\u0902\\u0921 \\u092e\\u0947\\u0902 \\u092c\\u0924\\u093e \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0901 \\u0915\\u093f \\u092f\\u0939 \\u0906\\u092a\\u0915\\u0947 \\u0932\\u093f\\u090f \\u0915\\u094d\\u092f\\u094b\\u0902 \\u092a\\u094d\\u0930\\u093e\\u0938\\u0902\\u0917\\u093f\\u0915 \\u0939\\u094b \\u0938\\u0915\\u0924\\u093e \\u0939\\u0948?", "timestamp": "2026-08-22T09:47:52.931+00:00", "end_timestamp": "2026-08-22T09:48:04.270+00:00"}, "timestamp": "2026-08-22T09:48:03.993+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u092c\\u0924\\u093e\\u0913?", "final": true, "timestamp": "2026-08-22T09:48:07.491+00:00", "end_timestamp": "2026-08-22T09:48:07.963+00:00"}, "timestamp": "2026-08-22T09:48:07.971+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.8720693588256836, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-22T09:48:09.848+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-node-transition", "payload": {"node_id": "2", "node_name": "Main Agenda and Questions", "previous_node_id": "1", "previous_node_name": "Start Call", "allow_interrupt": false}, "timestamp": "2026-08-22T09:48:09.862+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-function-call-start", "payload": {"function_name": "move_to_main_agenda", "tool_call_id": "call_8496746eb5ce446daa5946daad6d__thought__CmUBEU0yDxmC4Lu5fdeqeT7v/2sNPZj9HR8F6Xd8b7yecELszd2CipX5/9Mu9uQNYYf3MC259TWqIA/UMh/5SesH2BynDnIY3FxHPO4SxJEXon24+GxGJW9EAU1NBcrXDFj0S/33VQqgAgERTTIPsLxUjHzeaIJwEcZBXb0BPlY2nHjQZQHGM1UPDrO7xWOFk66FQ0HjdJPyD5c7qOcxN1dWBCo6N14fhxSSzRVbBZRDEhN6LcS15S21bK03IUXRIIfUSlUuOrw1CuPJFx21wQMAgB6//KNLXZ38QWsQgt292xfxeIQc5iDJuweAUfu0l/jpw9joYteNr69zVMKu7vBmW/oNjmTqEk2GsskpqwlYgcFMVOzPYUtiOxJeoQm/dsJ1q6ru2wUCc/e5s+T2NomNm+cI4KGdYwvT68aYfWXhOuyaevz8F5cz58CVyB9SMza8V1arOtZAXctDUZVkPFtA1W1z5Bqd5ZdMGQRqglPlCw5kcZpFICyEBxavwdzrChnp6qHm/vLpeQpeARFNMg8471/I1BtbLQkNeCxnk0jk9kK6QubKcqrQziFQYnoY8ydW9kTwrJgx8BqpSsPslrw0TpYbueugq0aBF/zqZWmUo3kGsCLUSkq6RykOTmrhFeMH6bgyAy6HgQ==", "arguments": {}}, "timestamp": "2026-08-22T09:48:09.868+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-function-call-end", "payload": {"function_name": "move_to_main_agenda", "tool_call_id": "call_8496746eb5ce446daa5946daad6d__thought__CmUBEU0yDxmC4Lu5fdeqeT7v/2sNPZj9HR8F6Xd8b7yecELszd2CipX5/9Mu9uQNYYf3MC259TWqIA/UMh/5SesH2BynDnIY3FxHPO4SxJEXon24+GxGJW9EAU1NBcrXDFj0S/33VQqgAgERTTIPsLxUjHzeaIJwEcZBXb0BPlY2nHjQZQHGM1UPDrO7xWOFk66FQ0HjdJPyD5c7qOcxN1dWBCo6N14fhxSSzRVbBZRDEhN6LcS15S21bK03IUXRIIfUSlUuOrw1CuPJFx21wQMAgB6//KNLXZ38QWsQgt292xfxeIQc5iDJuweAUfu0l/jpw9joYteNr69zVMKu7vBmW/oNjmTqEk2GsskpqwlYgcFMVOzPYUtiOxJeoQm/dsJ1q6ru2wUCc/e5s+T2NomNm+cI4KGdYwvT68aYfWXhOuyaevz8F5cz58CVyB9SMza8V1arOtZAXctDUZVkPFtA1W1z5Bqd5ZdMGQRqglPlCw5kcZpFICyEBxavwdzrChnp6qHm/vLpeQpeARFNMg8471/I1BtbLQkNeCxnk0jk9kK6QubKcqrQziFQYnoY8ydW9kTwrJgx8BqpSsPslrw0TpYbueugq0aBF/zqZWmUo3kGsCLUSkq6RykOTmrhFeMH6bgyAy6HgQ==", "result": "{'status': 'done'}"}, "timestamp": "2026-08-22T09:48:09.880+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.5600030422210693, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-22T09:48:11.594+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 4.901742219924927}, "timestamp": "2026-08-22T09:48:12.164+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b \\u0930\\u0915\\u094d\\u0937\\u093e \\u092c\\u0902\\u0927\\u0928 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901! \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b \\u0939\\u092e\\u093e\\u0930\\u0947 \\u0938\\u094d\\u091f\\u094b\\u0930 \\u0915\\u0947 \\u092c\\u093e\\u0930\\u0947 \\u092e\\u0947\\u0902 \\u0915\\u0941\\u091b \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u0926\\u0947\\u0928\\u093e \\u091a\\u093e\\u0939\\u0924\\u093e \\u0925\\u093e\\u0964 \\u0939\\u092e\\u093e\\u0930\\u093e \\u0938\\u094d\\u091f\\u094b\\u0930 \\u0915\\u093f\\u0930\\u093e\\u0930\\u0940, \\u0926\\u093f\\u0932\\u094d\\u0932\\u0940 \\u092e\\u0947\\u0902 \\u0939\\u0948 \\u0914\\u0930 \\u0938\\u0941\\u092c\\u0939 10 \\u092c\\u091c\\u0947 \\u0938\\u0947 \\u0930\\u093e\\u0924 8 \\u092c\\u091c\\u0947 \\u0924\\u0915 \\u0916\\u0941\\u0932\\u093e \\u0930\\u0939\\u0924\\u093e \\u0939\\u0948\\u0964 \\u0939\\u092e tailoring services \\u092d\\u0940 \\u0926\\u0947\\u0924\\u0947 \\u0939\\u0948\\u0902\\u0964", "timestamp": "2026-08-22T09:48:12.162+00:00", "end_timestamp": "2026-08-22T09:48:25.402+00:00"}, "timestamp": "2026-08-22T09:48:25.068+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 0.9235541820526123, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-22T09:48:32.563+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-user-transcription", "payload": {"text": "Phone \\u0915\\u094d\\u092f\\u094b\\u0902 \\u0915\\u093f\\u092f\\u093e \\u0906\\u092a\\u0928\\u0947?\\n\\u0914\\u0930 \\u092e\\u0948\\u0902 \\u0938\\u092e\\u091d\\u093e \\u0928\\u0939\\u0940\\u0902 \\u0915\\u0939\\u093e\\u0902 \\u092e\\u0924\\u0932\\u092c \\u092e\\u0941\\u091d\\u0947 \\u092c\\u0924\\u093e\\u0913 \\u0915\\u093f\\u0930\\u093e\\u0921\\u093c\\u0940 \\u092e\\u0947\\u0902 \\u0915\\u0939\\u093e\\u0902 \\u092a\\u0930 exactly \\u0915\\u0939\\u093e\\u0902 \\u092a\\u0930 \\u0939\\u0948?", "final": true, "timestamp": "2026-08-22T09:48:30.101+00:00", "end_timestamp": "2026-08-22T09:48:36.206+00:00"}, "timestamp": "2026-08-22T09:48:36.221+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.2691805362701416, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-22T09:48:37.494+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.1576452255249023}, "timestamp": "2026-08-22T09:48:38.278+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0939\\u092e\\u0928\\u0947 \\u0906\\u092a\\u0915\\u094b \\u0930\\u0915\\u094d\\u0937\\u093e \\u092c\\u0902\\u0927\\u0928 \\u0915\\u0940 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0914\\u0930 \\u0939\\u092e\\u093e\\u0930\\u0947 \\u0938\\u094d\\u091f\\u094b\\u0930 \\u0915\\u0940 \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u092b\\u093c\\u094b\\u0928 \\u0915\\u093f\\u092f\\u093e \\u0939\\u0948\\u0964 \\u0939\\u092e\\u093e\\u0930\\u093e \\u0938\\u094d\\u091f\\u094b\\u0930 \\u0915\\u093f\\u0930\\u093e\\u0930\\u0940, \\u0926\\u093f\\u0932\\u094d\\u0932\\u0940 \\u092e\\u0947\\u0902 \\u0939\\u0948, \\u091c\\u0939\\u093e\\u0901 \\u0906\\u092a\\u0915\\u094b traditional \\u0914\\u0930 modern \\u0915\\u092a\\u095c\\u094b\\u0902 \\u0915\\u0940 \\u092c\\u095c\\u0940 range \\u092e\\u093f\\u0932\\u0947\\u0917\\u0940\\u0964 \\u0915\\u094d\\u092f\\u093e \\u0906\\u092a\\u0915\\u094b \\u0939\\u092e\\u093e\\u0930\\u0947 \\u0938\\u094d\\u091f\\u094b\\u0930 \\u0915\\u093e exact location \\u091c\\u093e\\u0928\\u0928\\u093e \\u0939\\u0948?", "timestamp": "2026-08-22T09:48:38.277+00:00", "end_timestamp": "2026-08-22T09:48:52.973+00:00"}, "timestamp": "2026-08-22T09:48:51.774+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.372476577758789, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-22T09:49:04.407+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 8.955617666244507}, "timestamp": "2026-08-22T09:49:04.870+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0916\\u093f\\u0932\\u093e\\u0921\\u093c\\u0940 \\u092e\\u0947\\u0902 \\u0915\\u0939\\u093e\\u0902 \\u092a\\u0930 \\u0939\\u0948? \\u0916\\u093f\\u0932\\u093e\\u0921\\u093c\\u0940 \\u0938\\u0947 \\u0924\\u094b \\u092e\\u0948\\u0902 \\u092d\\u0940 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0902. \\u0916\\u093f\\u0932\\u093e\\u0921\\u093c\\u0940 \\u0938\\u0947 \\u092e\\u0941\\u091d\\u0947 \\u092a\\u0924\\u093e \\u0928\\u0939\\u0940\\u0902 \\u0939\\u0948 \\u0906\\u092a\\u0915\\u0940 \\u0926\\u0941\\u0915\\u093e\\u0928 \\u0915\\u093e \\u0939\\u0948. \\u0906 \\u091c\\u093e\\u090f\\u0917\\u093e. \\u092e\\u0948\\u0902 \\u092a\\u0941\\u091b \\u0930\\u0939\\u093e \\u0939\\u0942\\u0902 \\u0915\\u093f \\u0917\\u093e\\u0921\\u093c\\u0940 \\u092e\\u0947\\u0902 \\u0915\\u0939\\u093e\\u0902 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u0947 \\u0939\\u094b \\u0906\\u092a?", "final": true, "timestamp": "2026-08-22T09:49:09.704+00:00", "end_timestamp": "2026-08-22T09:49:12.074+00:00"}, "timestamp": "2026-08-22T09:49:12.090+00:00", "turn": 6, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.303880214691162, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-22T09:49:13.396+00:00", "turn": 6, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 2.953354597091675}, "timestamp": "2026-08-22T09:49:13.936+00:00", "turn": 6, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0920\\u0940\\u0915 \\u0939\\u0948, \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b \\u092c\\u0924\\u093e\\u0924\\u093e \\u0939\\u0942\\u0901\\u0964 \\u0939\\u092e\\u093e\\u0930\\u093e AME Bazaar \\u0938\\u094d\\u091f\\u094b\\u0930 \\u0915\\u093f\\u0930\\u093e\\u0930\\u0940, \\u0926\\u093f\\u0932\\u094d\\u0932\\u0940 \\u092e\\u0947\\u0902 \\u0938\\u094d\\u0925\\u093f\\u0924 \\u0939\\u0948\\u0964 \\u092f\\u0939 ethnic wear, \\u091c\\u0948\\u0938\\u0947 \\u0938\\u093e\\u0921\\u093c\\u093f\\u092f\\u093e\\u0901, \\u0932\\u0939\\u0902\\u0917\\u0947, \\u0914\\u0930 \\u0915\\u0941\\u0930\\u094d\\u0924\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u091c\\u093e\\u0928\\u093e \\u091c\\u093e\\u0924\\u093e \\u0939\\u0948\\u0964 \\u0915\\u094d\\u092f\\u093e \\u0906\\u092a\\u0915\\u094b \\u0939\\u092e\\u093e\\u0930\\u0947 \\u0938\\u094d\\u091f\\u094b\\u0930 \\u0915\\u0947 location \\u0915\\u0947 \\u092c\\u093e\\u0930\\u0947 \\u092e\\u0947\\u0902 \\u0915\\u094b\\u0908 \\u0914\\u0930 \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u091a\\u093e\\u0939\\u093f\\u090f?", "timestamp": "2026-08-22T09:49:13.932+00:00", "end_timestamp": "2026-08-22T09:49:27.588+00:00"}, "timestamp": "2026-08-22T09:49:27.223+00:00", "turn": 6, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u092e\\u0948\\u0902 location \\u0928\\u0939\\u0940\\u0902 \\u091c\\u093e\\u0928\\u093e \\u091a\\u093e\\u0939 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0902 \\u0915\\u093f\\u0930\\u093e\\u0921\\u093c\\u0940 \\u092e\\u0947\\u0902 \\u0915\\u0939\\u093e\\u0902 \\u092a\\u0930 \\u0939\\u0948? \\u0915\\u093f\\u0930\\u093e\\u0921\\u093c\\u0940 \\u0938\\u0947 \\u0910\\u0938\\u0947 \\u092e\\u0948\\u0902 \\u092d\\u0940 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0902 but \\u092e\\u0941\\u091d\\u0947 \\u092f\\u0939 \\u0928\\u0939\\u0940\\u0902 \\u092a\\u0924\\u093e \\u0915\\u093f \\u0906\\u092a\\u0915\\u0940 \\u0926\\u0941\\u0915\\u093e\\u0928 \\u0915\\u094c\\u0928 \\u0938\\u0940 \\u0939\\u0948?", "final": true, "timestamp": "2026-08-22T09:49:29.543+00:00", "end_timestamp": "2026-08-22T09:49:35.476+00:00"}, "timestamp": "2026-08-22T09:49:35.481+00:00", "turn": 7, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.239835500717163, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-22T09:49:36.724+00:00", "turn": 7, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.0238611698150635}, "timestamp": "2026-08-22T09:49:37.236+00:00", "turn": 7, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0939\\u092e\\u093e\\u0930\\u0947 \\u0938\\u094d\\u091f\\u094b\\u0930 \\u0915\\u093e \\u0928\\u093e\\u092e AME Bazaar \\u0939\\u0948\\u0964 \\u092f\\u0939 \\u0915\\u093f\\u0930\\u093e\\u0930\\u0940, \\u0926\\u093f\\u0932\\u094d\\u0932\\u0940 \\u092e\\u0947\\u0902 \\u0939\\u0948\\u0964 \\u0915\\u094d\\u092f\\u093e \\u0906\\u092a\\u0915\\u094b \\u0939\\u092e\\u093e\\u0930\\u0947 \\u0938\\u094d\\u091f\\u094b\\u0930 \\u0924\\u0915 \\u092a\\u0939\\u0941\\u0902\\u091a\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u0914\\u0930 \\u0938\\u091f\\u0940\\u0915 \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u091a\\u093e\\u0939\\u093f\\u090f?", "timestamp": "2026-08-22T09:49:37.232+00:00", "end_timestamp": "2026-08-22T09:49:45.240+00:00"}, "timestamp": "2026-08-22T09:49:44.947+00:00", "turn": 7, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0939\\u093e\\u0902.", "final": true, "timestamp": "2026-08-22T09:49:47.718+00:00", "end_timestamp": "2026-08-22T09:49:48.745+00:00"}, "timestamp": "2026-08-22T09:49:48.749+00:00", "turn": 8, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.4504797458648682, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-22T09:49:50.204+00:00", "turn": 8, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-function-call-start", "payload": {"function_name": "retrieve_from_knowledge_base", "tool_call_id": "call_f408068b07ba417a800de65d754b", "arguments": {"query": "AME Bazaar exact location in Kirari, Delhi"}}, "timestamp": "2026-08-22T09:49:50.231+00:00", "turn": 8, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-function-call-end", "payload": {"function_name": "retrieve_from_knowledge_base", "tool_call_id": "call_f408068b07ba417a800de65d754b", "result": "{'chunks': [{'text': \\"AME Bazaar AI Operating System \\u2014 Permanent Project Context\\\\n\\\\nVersion: 1.0.0 Status: Approved & Saved (SSOT)\\\\n\\\\n1. Project Identity\\\\n\\\\nAME Bazaar is a local family fashion retailer in Kirari, Delhi, with the long-term objective of becoming a multi-agent omnichannel commerce business.\\\\n\\\\nStrategic stages\\\\n\\\\n1. Local dominance through hyperlocal SEO.\\\\n2. WhatsApp-based automated shopping catalog and order management.\\\\n3. WooCommerce automated transactions and shipping integrations.\\\\n4. Private-label brand scaling and nationwide franchise expansion.\\\\n\\\\n2. Repository Architecture\\\\n\\\\name-bazaar-ai-os \\u2014 Master Repository\\\\n\\\\nSingle Source of Truth for:\\\\n\\\\n- AI/system infrastructure\\\\n- Orchestration\\\\n- Automation\\\\n- Memory\\\\n- Workflows\\\\n- Documentation\\\\n- Business operations\\\\n- Agent registries\\\\n\\\\name-bazaar-theme \\u2014 Website Repository\\\\n\\\\nStrictly limited to:\\\\n\\\\n- WordPress\\\\n- WooCommerce\\\\n- Astra/theme files\\\\n- PHP templates\\\\n- CSS\\\\n- Client-side JavaScript\\\\n- SEO/performance\\\\n- Website UI/layout\\\\n\\\\nRouting rule\\\\n\\\\nWebsite/theme/WooCommerce/UI/SEO implementation \\u2192 ame-bazaar-theme\\\\n\\\\nn8n, Cloudflare, Docker, local memory, startup scripts, business operations, agents \\u2192 ame-bazaar-ai-os\\\\n\\\\nNever work in the wrong repository.\\\\n\\\\n3. Core System Components\\\\n\\\\n- WordPress / Astra Theme\\\\n- WooCommerce Catalog\\\\n- Local JSON memory\\\\n- n8n Automation Engine\\\\n- Cloudflared Tunnel\\\\n- Google Business Profile\\\\n- Gemini AI API\\\\n- Startup scripts\\\\n- Local SEO Marketing Engine\\\\n- QA Engine / Playwright\\\\n\\\\n4. Main Execution Flows\\\\n\\\\nStartup\\\\n\\\\nUser \\u2192 AME Bazaar startup script \\u2192 Docker \\u2192 n8n \\u2192 Cloudflared \\u2192 Browser\\\\n\\\\nn8n runs on port 5678 .\\\\n\\\\nContent Marketing\\\\n\\\\nScheduler \\u2192 Fashion Content Agent \\u2192 Gemini \\u2192 WordPress \\u2192 Local Memory \\u2192 GBP\\\\n\\\\nThe content agent:\\\\n\\\\n1. Reads business configuration and topic queue.\\\\n2. Generates content through Gemini.\\\\n3. Applies the SEO quality gate.\\\\n4. Uploads media to WordPress.\\\\n5. Creates drafts with structured schema.\\\\n6. Updates local publishing memory.\\\\n7. Publishes GBP updates when configured.\\\\n\\\\nQA\\\\n\\\\nQA Engine \\u2192 Website \\u2192 UI/performance verification\\\\n\\\\n5. Configuration & Memory\\\\n\\\\nImportant configuration includes:\\\\n\\\\nbusiness_config.json\\\\nlocal.env\\\\nagent_config.json\\\\n\\\\n- Important memory includes:\\\\n    - Important memory includes:\\\\n        - Important memory includes:\\\\n\\\\nmemory/published_topics.json\\\\nmemory/ai_agents.json\\\\n\\\\n- Agents should use documented project state instead of guessing.\\\\n    - Agents should use documented project state instead of guessing.\\\\n\\\\n6. Current Infrastructure\\\\n\\\\n- Development environment: Local Windows.\\\\n- Docker: Required Docker services.\\\\n- n8n: Native Windows process on port 5678 .\\\\n- Cloudflared: Native Windows quick tunnel.\\\\n- Local memory: JSON databases under memory/ .\\\\n\\\\n7. Active AI Roles\\\\n\\\\n- Codebase Researcher Agent \\u2014 read-only workspace inspection.\\\\n- Chief Architect Agent \\u2014 architecture and orchestration.\\\\n\\\\n8. Engineering Rules\\\\n\\\\n- Never commit directly to main without verification.\\\\n- Use conventional commits such as feat: , fix: , and refactor: .\\\\n- Keep changes minimal and modular.\\\\n- Do not introduce placeholders or incomplete functions.\\\\n- Preserve useful documentation.\\\\n- Verify changes before deployment.\\\\n- Follow RECOVERY.md for workspace/state recovery.\\\\n\\\\n9. Priority Backlog\\\\n\\\\n1. Centralize shared utilities.\\\\n2. Deploy system health checks for WordPress, n8n, memory and credentials.\\\\n3. Build local SEO rank monitoring.\\\\n4. Build WhatsApp catalog/commerce automation.\\\\n5. Build Raintech POS \\u2194 WooCommerce inventory synchronization.\\\\n\\\\n10. AI Knowledge Rules\\\\n\\\\nFor AME Bazaar-specific questions, prioritize:\\\\n\\\\n1. This permanent project context.\\\\n2. Current project documentation.\\\\n3. Current repository status.\\\\n4. Relevant module documentation.\\\\n5. Connected business knowledge.\\\\n\\\\nAlways distinguish:\\\\n\\\\n- Confirmed facts\\\\n- Current configuration\\\\n- Planned architecture\\\\n- Temporary/test configuration\\\\n- Assumptions requiring confirmation\\\\n\\\\nNever invent business facts, credentials, API values, inventory information, or operational policies.\\\\n\\\\n11. Security\\\\n\\\\nNever store or expose API keys, passwords, OAuth secrets, private tokens, or customer personal data in this document.\\\\n\\\\nSecrets must remain in secure environment variables, Script Properties, secret stores, or equivalent protected configuration.\\\\n\\\\n12. Single Source of Truth\\\\n\\\\nThis document is the permanent high-level context for the AME Bazaar AI Operating System.\\\\n\\\\nFor implementation-level truth, agents must also consult the project's current-status, next-task, project-context, and relevant module documentation.\\", 'filename': 'AME_Bazaar_AI_Knowledge_Base (1).md', 'similarity': 1.0, 'chunk_index': 0}], 'query': 'AME Bazaar exact location in Kirari, Delhi', 'total_results': 1}"}, "timestamp": "2026-08-22T09:49:50.732+00:00", "turn": 8, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.7577588558197021, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-22T09:49:52.763+00:00", "turn": 8, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 5.692694664001465}, "timestamp": "2026-08-22T09:49:53.357+00:00", "turn": 8, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0905\\u092d\\u0940 \\u0939\\u092e\\u093e\\u0930\\u0947 \\u092a\\u093e\\u0938 exact address \\u0915\\u0940 \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u0928\\u0939\\u0940\\u0902 \\u0939\\u0948, \\u0932\\u0947\\u0915\\u093f\\u0928 \\u0939\\u092e\\u093e\\u0930\\u093e \\u0938\\u094d\\u091f\\u094b\\u0930 \\u0915\\u093f\\u0930\\u093e\\u0930\\u0940, \\u0926\\u093f\\u0932\\u094d\\u0932\\u0940 \\u092e\\u0947\\u0902 \\u0939\\u0948\\u0964 \\u0906\\u092a \\u0935\\u0939\\u093e\\u0901 \\u0906\\u0915\\u0930 AME Bazaar \\u092a\\u0942\\u091b \\u0938\\u0915\\u0924\\u0947 \\u0939\\u0948\\u0902\\u0964 \\u0915\\u094d\\u092f\\u093e \\u0906\\u092a\\u0915\\u094b \\u0939\\u092e\\u093e\\u0930\\u0947 store timings \\u092f\\u093e services \\u0915\\u0947 \\u092c\\u093e\\u0930\\u0947 \\u092e\\u0947\\u0902 \\u0915\\u0941\\u091b \\u091c\\u093e\\u0928\\u0928\\u093e \\u0939\\u0948?", "timestamp": "2026-08-22T09:49:53.355+00:00", "end_timestamp": "2026-08-22T09:50:04.281+00:00"}, "timestamp": "2026-08-22T09:50:04.648+00:00", "turn": 8, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0909\\u0938\\u0915\\u094b \\u0926\\u0947\\u0916\\u094b \\u0906\\u092f\\u093e \\u0905\\u0930\\u0947 \\u0928\\u093f\\u0915\\u093e\\u0932\\u0928\\u0947 \\u0915\\u093e difference \\u092a\\u0921\\u093c \\u0917\\u092f\\u093e \\u0939\\u092e\\u093e\\u0930\\u0947 \\u092a\\u093e\\u0938. \\u092f\\u0939 \\u0938\\u092c \\u0930\\u0916\\u094b \\u090a\\u092a\\u0930 \\u0924\\u094b \\u0906\\u092a \\u092a\\u0942\\u091b\\u0928\\u093e \\u092d\\u093e\\u0908. \\u092f\\u0939 \\u0932\\u094b \\u0905\\u0926\\u094d\\u0935\\u093f\\u0924.", "final": true, "timestamp": "2026-08-22T09:50:09.216+00:00", "end_timestamp": "2026-08-22T09:50:15.473+00:00"}, "timestamp": "2026-08-22T09:50:15.492+00:00", "turn": 9, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.725938320159912, "processor": "DograhLLMService#1", "model": "default"}, "timestamp": "2026-08-22T09:50:17.223+00:00", "turn": 9, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.3094322681427}, "timestamp": "2026-08-22T09:50:17.772+00:00", "turn": 9, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-bot-text", "payload": {"text": "\\u092e\\u093e\\u092b\\u093c \\u0915\\u0930\\u0928\\u093e, \\u092e\\u0941\\u091d\\u0947 \\u0906\\u092a\\u0915\\u0940 \\u092c\\u093e\\u0924 \\u0920\\u0940\\u0915 \\u0938\\u0947 \\u0938\\u092e\\u091d \\u0928\\u0939\\u0940\\u0902 \\u0906\\u0908\\u0964 \\u0915\\u094d\\u092f\\u093e \\u0906\\u092a \\u0926\\u094b\\u0939\\u0930\\u093e \\u0938\\u0915\\u0924\\u0947 \\u0939\\u0948\\u0902?", "timestamp": "2026-08-22T09:50:17.762+00:00"}, "timestamp": "2026-08-22T09:50:21.863+00:00", "turn": 9, "node_id": "2", "node_name": "Main Agenda and Questions"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/11.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/11/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/11/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
12	WR-9152	1	smallwebrtc	2026-08-22 09:54:06.62084+00	t	recordings/12.wav	transcripts/12.txt	{"llm": {"DograhLLMService#2|||default": {"prompt_tokens": 16253, "completion_tokens": 666, "total_tokens": 16919, "cache_read_input_tokens": 3352, "cache_creation_input_tokens": 0}}, "tts": {"DograhTTSService#2|||default": 2652}, "stt": {}, "call_duration_seconds": 128}	{}	{"direction": "inbound", "mps_correlation_id": "69da23a2-851a-4ea7-9e58-b7eb41a09e39", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call", "Main Agenda and Questions"], "call_disposition": "user_idle_max_duration_exceeded", "mapped_call_disposition": "user_idle_max_duration_exceeded", "call_tags": ["user_idle_max_duration_exceeded", "user_speech"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-22T09:54:11.058+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.8781967163085938, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-22T09:54:12.955+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Hi there! I'm Sam from AME Bazaar. I'm calling today with festival greetings and some quick customer support information. May I know who I'm speaking with, and can I take 20 seconds to explain why I reached out?", "timestamp": "2026-08-22T09:54:13.606+00:00", "end_timestamp": "2026-08-22T09:54:22.479+00:00"}, "timestamp": "2026-08-22T09:54:23.594+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "English \\u092e\\u0947\\u0902 \\u092c\\u093e\\u0924 \\u0939\\u0940 \\u0928\\u0939\\u0940\\u0902 \\u0915\\u0930\\u0928\\u0940 \\u0906\\u0924\\u0940 \\u092e\\u0941\\u091d\\u0947 \\u0938\\u092e\\u091d \\u092e\\u0947\\u0902 \\u0928\\u0939\\u0940\\u0902 \\u0906\\u092f\\u093e \\u0906\\u092a\\u0928\\u0947 \\u0915\\u094d\\u092f\\u093e \\u092c\\u094b\\u0932\\u093e?", "final": true, "timestamp": "2026-08-22T09:54:26.379+00:00", "end_timestamp": "2026-08-22T09:54:28.714+00:00"}, "timestamp": "2026-08-22T09:54:28.730+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.8139705657958984, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-22T09:54:30.567+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.3829169273376465}, "timestamp": "2026-08-22T09:54:31.182+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0928\\u092e\\u0938\\u094d\\u0924\\u0947! \\u092e\\u0948\\u0902 \\u0938\\u0948\\u092e \\u0939\\u0942\\u0901, \\u090f\\u090f\\u092e\\u0908 \\u092c\\u093e\\u091c\\u093c\\u093e\\u0930 \\u0938\\u0947\\u0964 \\u0906\\u092a\\u0915\\u094b \\u0924\\u094d\\u092f\\u094b\\u0939\\u093e\\u0930\\u094b\\u0902 \\u0915\\u0940 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0914\\u0930 \\u0915\\u0941\\u091b \\u0917\\u094d\\u0930\\u093e\\u0939\\u0915 \\u0938\\u0939\\u093e\\u092f\\u0924\\u093e \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u0915\\u0949\\u0932 \\u0915\\u093f\\u092f\\u093e \\u0939\\u0948\\u0964 \\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u093e \\u0928\\u093e\\u092e \\u091c\\u093e\\u0928 \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0901, \\u0914\\u0930 \\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b 20 \\u0938\\u0947\\u0915\\u0902\\u0921 \\u092e\\u0947\\u0902 \\u092c\\u0924\\u093e \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0901 \\u0915\\u093f \\u092e\\u0948\\u0902\\u0928\\u0947 \\u0915\\u094d\\u092f\\u094b\\u0902 \\u0915\\u0949\\u0932 \\u0915\\u093f\\u092f\\u093e?", "timestamp": "2026-08-22T09:54:31.166+00:00", "end_timestamp": "2026-08-22T09:54:47.774+00:00"}, "timestamp": "2026-08-22T09:54:44.661+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u092e\\u0947\\u0930\\u0947 \\u0915\\u094b\\u0908 \\u0928\\u093e\\u092e \\u0928\\u0939\\u0940\\u0902 \\u092c\\u0924\\u093e\\u0928\\u093e \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b \\u0905\\u092a\\u0928\\u0947 \\u0928\\u093e\\u092e \\u0915\\u0940 \\u092c\\u0924\\u093e\\u090a\\u0902?", "final": true, "timestamp": "2026-08-22T09:54:48.614+00:00", "end_timestamp": "2026-08-22T09:54:51.180+00:00"}, "timestamp": "2026-08-22T09:54:53.344+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.3591508865356445, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-22T09:54:54.717+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 4.743104934692383}, "timestamp": "2026-08-22T09:54:55.268+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902! \\u092e\\u0948\\u0902 \\u0938\\u092e\\u091d \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0901\\u0964 \\u0915\\u094d\\u092f\\u093e \\u0906\\u092a \\u0905\\u092d\\u0940 20 \\u0938\\u0947\\u0915\\u0902\\u0921 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u092c\\u093e\\u0924 \\u0915\\u0930 \\u0938\\u0915\\u0924\\u0947 \\u0939\\u0948\\u0902 \\u0924\\u093e\\u0915\\u093f \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b \\u092c\\u0924\\u093e \\u0938\\u0915\\u0942\\u0901 \\u0915\\u093f \\u092e\\u0948\\u0902\\u0928\\u0947 \\u0915\\u094d\\u092f\\u094b\\u0902 \\u0915\\u0949\\u0932 \\u0915\\u093f\\u092f\\u093e? \\u092f\\u0939 \\u0906\\u092a\\u0915\\u0947 \\u0932\\u093f\\u090f \\u0909\\u092a\\u092f\\u094b\\u0917\\u0940 \\u0939\\u094b \\u0938\\u0915\\u0924\\u093e \\u0939\\u0948\\u0964", "timestamp": "2026-08-22T09:54:55.255+00:00", "end_timestamp": "2026-08-22T09:55:01.077+00:00"}, "timestamp": "2026-08-22T09:55:03.309+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u092c\\u0924\\u093e\\u0913?", "final": true, "timestamp": "2026-08-22T09:55:06.815+00:00", "end_timestamp": "2026-08-22T09:55:07.766+00:00"}, "timestamp": "2026-08-22T09:55:07.771+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.8377258777618408, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-22T09:55:09.613+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-node-transition", "payload": {"node_id": "2", "node_name": "Main Agenda and Questions", "previous_node_id": "1", "previous_node_name": "Start Call", "allow_interrupt": false}, "timestamp": "2026-08-22T09:55:09.630+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-function-call-start", "payload": {"function_name": "move_to_main_agenda", "tool_call_id": "call_bccad76d96564a8187e905bfb788__thought__CmYBEU0yD0ypLqPDbeWftG9qadGK8oVHCagUMerncdHig2rIK9qecFLKZUSIjkd0rgOaRdbXiseVd7WqNK+TemTDdlEoCxYoqzzt94u8Wyf3UbdmfZ07ohR3zI/cBSaXAtEh1r61N8QKjgIBEU0yD0YNw/h+r1mK1uy5a0DM51QuvspBPacnQcn+Fx3Fzm52AZUNbadeKR2O8O8EE9OvH1IceZH+LdZgSElcSju5/QfSy9bShZI2/Ah4aYX709PZ8Ow70mn7ici7qXt6mUDaPZ7DfGAALNJvx0KMlMUdKEVpNxHV3UqThyx1K11RnEU0Biw3ghjLMMt5aqvOZGRrdOdTke3WW5lNlroQJrYb5L3bIHfsV3AbtYDaQKTc48AAccvCkR3U5oi5+hFIOQIomKJeBOwikvgVfH2wADyWLuD5I4i/xr+nleYVSJJ5V7G3VO/gHL9BcswWHARAfqJjODb7F3udS+c7lyzM8Bc5mmA4+/VTE/pCLKQKLwERTTIPVuw15cMPm55+NQGDVtWB73qW+1sGCf3AkKVte3lvmhJWOP5KRUws2PC4", "arguments": {}}, "timestamp": "2026-08-22T09:55:09.634+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-function-call-end", "payload": {"function_name": "move_to_main_agenda", "tool_call_id": "call_bccad76d96564a8187e905bfb788__thought__CmYBEU0yD0ypLqPDbeWftG9qadGK8oVHCagUMerncdHig2rIK9qecFLKZUSIjkd0rgOaRdbXiseVd7WqNK+TemTDdlEoCxYoqzzt94u8Wyf3UbdmfZ07ohR3zI/cBSaXAtEh1r61N8QKjgIBEU0yD0YNw/h+r1mK1uy5a0DM51QuvspBPacnQcn+Fx3Fzm52AZUNbadeKR2O8O8EE9OvH1IceZH+LdZgSElcSju5/QfSy9bShZI2/Ah4aYX709PZ8Ow70mn7ici7qXt6mUDaPZ7DfGAALNJvx0KMlMUdKEVpNxHV3UqThyx1K11RnEU0Biw3ghjLMMt5aqvOZGRrdOdTke3WW5lNlroQJrYb5L3bIHfsV3AbtYDaQKTc48AAccvCkR3U5oi5+hFIOQIomKJeBOwikvgVfH2wADyWLuD5I4i/xr+nleYVSJJ5V7G3VO/gHL9BcswWHARAfqJjODb7F3udS+c7lyzM8Bc5mmA4+/VTE/pCLKQKLwERTTIPVuw15cMPm55+NQGDVtWB73qW+1sGCf3AkKVte3lvmhJWOP5KRUws2PC4", "result": "{'status': 'done'}"}, "timestamp": "2026-08-22T09:55:09.634+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.4241304397583008, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-22T09:55:11.222+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 5.623407602310181}, "timestamp": "2026-08-22T09:55:11.832+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0928\\u092e\\u0938\\u094d\\u0924\\u0947! \\u090f\\u090f\\u092e\\u0908 \\u092c\\u093e\\u091c\\u093c\\u093e\\u0930 \\u0906\\u092a\\u0915\\u094b \\u0924\\u094d\\u092f\\u094b\\u0939\\u093e\\u0930\\u094b\\u0902 \\u0915\\u0940 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0924\\u093e \\u0939\\u0948\\u0964 \\u0939\\u092e \\u0915\\u093f\\u0930\\u093e\\u0921\\u093c\\u0940, \\u0926\\u093f\\u0932\\u094d\\u0932\\u0940 \\u092e\\u0947\\u0902 \\u0939\\u0948\\u0902 \\u0914\\u0930 \\u0939\\u092e\\u093e\\u0930\\u0947 \\u092a\\u093e\\u0938 \\u092a\\u093e\\u0930\\u0902\\u092a\\u0930\\u093f\\u0915 \\u0914\\u0930 \\u0906\\u0927\\u0941\\u0928\\u093f\\u0915 \\u0915\\u092a\\u0921\\u093c\\u094b\\u0902 \\u0915\\u0940 \\u0936\\u093e\\u0928\\u0926\\u093e\\u0930 \\u0930\\u0947\\u0902\\u091c \\u0939\\u0948\\u0964\\n\\n\\u0939\\u092e \\u0930\\u094b\\u091c\\u093c \\u0938\\u0941\\u092c\\u0939 10 \\u092c\\u091c\\u0947 \\u0938\\u0947 \\u0930\\u093e\\u0924 8 \\u092c\\u091c\\u0947 \\u0924\\u0915 \\u0916\\u0941\\u0932\\u0947 \\u0930\\u0939\\u0924\\u0947 \\u0939\\u0948\\u0902 \\u0914\\u0930 \\u0939\\u092e \\u0938\\u093f\\u0932\\u093e\\u0908 \\u0938\\u0947\\u0935\\u093e \\u092d\\u0940 \\u0926\\u0947\\u0924\\u0947 \\u0939\\u0948\\u0902\\u0964 \\u0915\\u094d\\u092f\\u093e \\u0906\\u092a \\u0939\\u092e\\u093e\\u0930\\u0947 \\u0938\\u094d\\u091f\\u094b\\u0930 \\u092f\\u093e \\u0938\\u0947\\u0935\\u093e\\u0913\\u0902 \\u0915\\u0947 \\u092c\\u093e\\u0930\\u0947 \\u092e\\u0947\\u0902 \\u0915\\u0941\\u091b \\u0914\\u0930 \\u091c\\u093e\\u0928\\u0928\\u093e \\u091a\\u093e\\u0939\\u0947\\u0902\\u0917", "timestamp": "2026-08-22T09:55:11.816+00:00", "end_timestamp": "2026-08-22T09:55:28.440+00:00"}, "timestamp": "2026-08-22T09:55:28.886+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-user-transcription", "payload": {"text": "Phone \\u0915\\u094d\\u092f\\u094b\\u0902 \\u0915\\u093f\\u092f\\u093e \\u0906\\u092a\\u0928\\u0947?", "final": true, "timestamp": "2026-08-22T09:55:31.764+00:00", "end_timestamp": "2026-08-22T09:55:32.625+00:00"}, "timestamp": "2026-08-22T09:55:32.656+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.4142162799835205, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-22T09:55:34.076+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 2.8547465801239014}, "timestamp": "2026-08-22T09:55:34.798+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0939\\u092e\\u0928\\u0947 \\u0906\\u092a\\u0915\\u094b \\u0924\\u094d\\u092f\\u094b\\u0939\\u093e\\u0930\\u094b\\u0902 \\u0915\\u0940 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0914\\u0930 \\u090f\\u090f\\u092e\\u0908 \\u092c\\u093e\\u091c\\u093c\\u093e\\u0930 \\u0915\\u0947 \\u092c\\u093e\\u0930\\u0947 \\u092e\\u0947\\u0902 \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u092b\\u093c\\u094b\\u0928 \\u0915\\u093f\\u092f\\u093e \\u0939\\u0948, \\u091c\\u0948\\u0938\\u0947 \\u0915\\u093f \\u0939\\u092e\\u093e\\u0930\\u093e \\u0938\\u094d\\u0925\\u093e\\u0928, \\u0938\\u092e\\u092f \\u0914\\u0930 \\u0938\\u093f\\u0932\\u093e\\u0908 \\u0938\\u0947\\u0935\\u093e\\u090f\\u0901\\u0964 \\u0915\\u094d\\u092f\\u093e \\u0906\\u092a \\u0907\\u0938 \\u092c\\u093e\\u0930\\u0947 \\u092e\\u0947\\u0902 \\u0915\\u0941\\u091b \\u0914\\u0930 \\u091c\\u093e\\u0928\\u0928\\u093e \\u091a\\u093e\\u0939\\u0947\\u0902\\u0917\\u0947?", "timestamp": "2026-08-22T09:55:34.795+00:00", "end_timestamp": "2026-08-22T09:55:46.013+00:00"}, "timestamp": "2026-08-22T09:55:45.801+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.2946410179138184, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-22T09:55:57.346+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 8.55002737045288}, "timestamp": "2026-08-22T09:55:57.810+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.4003593921661377, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-22T09:56:11.883+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.952578067779541, "processor": "DograhLLMService#2", "model": "default"}, "timestamp": "2026-08-22T09:56:14.116+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/12.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/12/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/12/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
14	WR-8343	1	smallwebrtc	2026-08-22 10:04:49.056054+00	t	recordings/14.wav	transcripts/14.txt	{"llm": {"DograhLLMService#4|||default": {"prompt_tokens": 12511, "completion_tokens": 712, "total_tokens": 13223, "cache_read_input_tokens": 0, "cache_creation_input_tokens": 0}}, "tts": {"DograhTTSService#4|||default": 1748}, "stt": {}, "call_duration_seconds": 81}	{}	{"direction": "inbound", "mps_correlation_id": "f4743973-a507-4402-b5a7-873e1ed8fffe", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call", "End Call"], "call_disposition": "user_qualified", "mapped_call_disposition": "user_qualified", "call_tags": ["user_qualified", "user_speech"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-22T10:04:53.860+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Namaste !!! Mi Ame bazaar se baat kr rha hu jo ki kirari me h maine aapko Rakshbandan ki subhkamnaye dene ko call kiya h", "timestamp": "2026-08-22T10:04:54.917+00:00", "end_timestamp": "2026-08-22T10:05:02.336+00:00"}, "timestamp": "2026-08-22T10:05:01.896+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u092c\\u0924\\u093e\\u0907\\u090f \\u0915\\u0939\\u093e\\u0902 \\u0916\\u093f\\u0932\\u093e\\u0921\\u093c\\u0940?", "final": true, "timestamp": "2026-08-22T10:05:06.693+00:00", "end_timestamp": "2026-08-22T10:05:07.943+00:00"}, "timestamp": "2026-08-22T10:05:07.947+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 2.2221813201904297, "processor": "DograhLLMService#4", "model": "default"}, "timestamp": "2026-08-22T10:05:10.175+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.8315131664276123}, "timestamp": "2026-08-22T10:05:11.116+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Ji, AME Bazaar Kirari se bol raha hoon \\u2014 Mubarakpur Road, Chhappan Bhog Chowk par hamari kapdon ki dukaan hai.", "timestamp": "2026-08-22T10:05:11.111+00:00", "end_timestamp": "2026-08-22T10:05:17.495+00:00"}, "timestamp": "2026-08-22T10:05:17.439+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "Phone \\u0915\\u093f\\u0938 \\u0932\\u093f\\u090f \\u0915\\u093f\\u092f\\u093e \\u0939\\u0948 \\u0906\\u092a\\u0928\\u0947?", "final": true, "timestamp": "2026-08-22T10:05:20.228+00:00", "end_timestamp": "2026-08-22T10:05:21.308+00:00"}, "timestamp": "2026-08-22T10:05:21.321+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.9319531917572021, "processor": "DograhLLMService#4", "model": "default"}, "timestamp": "2026-08-22T10:05:23.257+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.266383647918701}, "timestamp": "2026-08-22T10:05:23.670+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Ji, koi sales wali baat nahi hai. Bas aap hamare valuable customer hain, Raksha Bandhan hai, to socha aapko aur aapke parivaar ko wish kar dein.", "timestamp": "2026-08-22T10:05:23.664+00:00", "end_timestamp": "2026-08-22T10:05:31.341+00:00"}, "timestamp": "2026-08-22T10:05:31.219+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.7097017765045166, "processor": "DograhLLMService#4", "model": "default"}, "timestamp": "2026-08-22T10:05:39.676+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u092e\\u0948\\u0902 \\u0938\\u092e\\u091d\\u093e \\u0928\\u0939\\u0940\\u0902 \\u0915\\u0939\\u093e\\u0902 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u0947 \\u0939\\u0948\\u0902 \\u0906\\u092a \\u092e\\u0941\\u091d\\u0947 exact \\u092c\\u0924\\u093e\\u090f\\u0902\\u0917\\u0947?\\n\\u092e\\u0948\\u0902\\u0928\\u0947 \\u0924\\u094b \\u0915\\u092d\\u0940 \\u0915\\u092a\\u0921\\u093c\\u0947 \\u0928\\u0939\\u0940\\u0902 \\u0932\\u093f\\u090f \\u0906\\u092a\\u0915\\u0947 \\u092f\\u0939\\u093e\\u0902 \\u0938\\u0947.", "final": true, "timestamp": "2026-08-22T10:05:35.291+00:00", "end_timestamp": "2026-08-22T10:05:41.815+00:00"}, "timestamp": "2026-08-22T10:05:41.821+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 2.207165002822876, "processor": "DograhLLMService#4", "model": "default"}, "timestamp": "2026-08-22T10:05:44.031+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.9379637241363525}, "timestamp": "2026-08-22T10:05:44.708+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Ji, AME Bazaar \\u2014 Mubarakpur Road, Chhappan Bhog Chowk, Kirari wali kapdon ki dukaan. Ho sakta hai aapne pehle visit kiya ho, ya aas paas ke customer hon. Bas aapko Raksha Bandhan ki shubhkamnayein dene ke liye phone kiya tha.", "timestamp": "2026-08-22T10:05:44.706+00:00", "end_timestamp": "2026-08-22T10:05:57.504+00:00"}, "timestamp": "2026-08-22T10:05:57.390+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "Ok, thank you.", "final": true, "timestamp": "2026-08-22T10:06:00.143+00:00", "end_timestamp": "2026-08-22T10:06:00.352+00:00"}, "timestamp": "2026-08-22T10:06:00.357+00:00", "turn": 5, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.5656068325042725, "processor": "DograhLLMService#4", "model": "default"}, "timestamp": "2026-08-22T10:06:01.933+00:00", "turn": 5, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 2.788886308670044}, "timestamp": "2026-08-22T10:06:02.506+00:00", "turn": 5, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-node-transition", "payload": {"node_id": "4", "node_name": "End Call", "previous_node_id": "1", "previous_node_name": "Start Call", "allow_interrupt": false}, "timestamp": "2026-08-22T10:06:08.594+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-function-call-start", "payload": {"function_name": "end_call", "tool_call_id": "call_87062da9ff454bb58e4dbeb33eda", "arguments": {}}, "timestamp": "2026-08-22T10:06:08.596+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-function-call-end", "payload": {"function_name": "end_call", "tool_call_id": "call_87062da9ff454bb58e4dbeb33eda", "result": "{'status': 'done'}"}, "timestamp": "2026-08-22T10:06:08.597+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.2153234481811523, "processor": "DograhLLMService#4", "model": "default"}, "timestamp": "2026-08-22T10:06:09.880+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-bot-text", "payload": {"text": "Achha ji, bas aapko aur poore parivaar ko Raksha Bandhan ki bahut-bahut shubhkamnayein. Dhanyavaad ji, namaste.\\nThank you for the call. And have a wonderful day.", "timestamp": "2026-08-22T10:06:02.505+00:00", "end_timestamp": "2026-08-22T10:06:12.785+00:00"}, "timestamp": "2026-08-22T10:06:12.564+00:00", "turn": 5, "node_id": "1", "node_name": "Start Call"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/14.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/14/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/14/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
13	WR-9239	1	smallwebrtc	2026-08-22 09:57:31.422804+00	t	recordings/13.wav	transcripts/13.txt	{"llm": {"DograhLLMService#3|||default": {"prompt_tokens": 4660, "completion_tokens": 465, "total_tokens": 5125, "cache_read_input_tokens": 782, "cache_creation_input_tokens": 0}}, "tts": {"DograhTTSService#3|||default": 1204}, "stt": {}, "call_duration_seconds": 52}	{}	{"direction": "inbound", "mps_correlation_id": "0c7e428c-f47f-4860-aca3-1338cbee4bc1", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call", "End Call"], "call_disposition": "user_qualified", "mapped_call_disposition": "user_qualified", "call_tags": ["user_qualified", "user_speech"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-22T09:57:35.439+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 2.135974645614624, "processor": "DograhLLMService#3", "model": "default"}, "timestamp": "2026-08-22T09:57:37.596+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Hi there! I'm Sam from AME Bazaar, calling with a festival greeting and some quick customer support information. May I know who I'm speaking with, and can I take 20 seconds to explain why I reached out?", "timestamp": "2026-08-22T09:57:37.989+00:00", "end_timestamp": "2026-08-22T09:57:48.309+00:00"}, "timestamp": "2026-08-22T09:57:47.766+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "Sorry sir, \\u092e\\u0948\\u0902\\u0928\\u0947 \\u0915\\u094d\\u092f\\u093e \\u092c\\u094b\\u0932 \\u0930\\u0939\\u0947 \\u0939\\u0948\\u0902 \\u0906\\u092a?", "final": true, "timestamp": "2026-08-22T09:57:50.415+00:00", "end_timestamp": "2026-08-22T09:57:51.673+00:00"}, "timestamp": "2026-08-22T09:57:51.688+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 2.0482442378997803, "processor": "DograhLLMService#3", "model": "default"}, "timestamp": "2026-08-22T09:57:53.745+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.4822874069213867}, "timestamp": "2026-08-22T09:57:54.150+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Hey sorry, some noise there \\u2013 I'm Sam from AME Bazaar. I'm calling with a festival greeting and some quick customer support information. Would you be open to a quick 20-second chat about it?", "timestamp": "2026-08-22T09:57:54.148+00:00", "end_timestamp": "2026-08-22T09:58:03.989+00:00"}, "timestamp": "2026-08-22T09:58:03.681+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0915\\u094d\\u092f\\u093e \\u092c\\u094b\\u0932 \\u0930\\u0939\\u0947 \\u0939\\u094b \\u092e\\u0948\\u0902 \\u0938\\u092e\\u091d \\u092e\\u0947\\u0902 \\u0928\\u0939\\u0940\\u0902 \\u0906 \\u0930\\u0939\\u093e \\u0915\\u0941\\u091b \\u092d\\u0940.", "final": true, "timestamp": "2026-08-22T09:58:07.601+00:00", "end_timestamp": "2026-08-22T09:58:09.806+00:00"}, "timestamp": "2026-08-22T09:58:09.808+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.6908302307128906, "processor": "DograhLLMService#3", "model": "default"}, "timestamp": "2026-08-22T09:58:11.501+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.6267590522766113}, "timestamp": "2026-08-22T09:58:12.120+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-node-transition", "payload": {"node_id": "4", "node_name": "End Call", "previous_node_id": "1", "previous_node_name": "Start Call", "allow_interrupt": false}, "timestamp": "2026-08-22T09:58:17.246+00:00", "turn": 3, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-function-call-start", "payload": {"function_name": "end_call", "tool_call_id": "call_2761938ad7304155b5ba04202264", "arguments": {}}, "timestamp": "2026-08-22T09:58:17.247+00:00", "turn": 3, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-function-call-end", "payload": {"function_name": "end_call", "tool_call_id": "call_2761938ad7304155b5ba04202264", "result": "{'status': 'done'}"}, "timestamp": "2026-08-22T09:58:17.247+00:00", "turn": 3, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.6784000396728516, "processor": "DograhLLMService#3", "model": "default"}, "timestamp": "2026-08-22T09:58:18.981+00:00", "turn": 3, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-bot-text", "payload": {"text": "Sorry, you're coming choppy. It sounds like this isn't a good time. I'll let you go now. Have a great day!\\nSorry, you're coming through choppy. It sounds like this isn't a good time. I'll let you go now. Have a great day!", "timestamp": "2026-08-22T09:58:12.118+00:00", "end_timestamp": "2026-08-22T09:58:24.987+00:00"}, "timestamp": "2026-08-22T09:58:24.773+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/13.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/13/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/13/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
15	WR-9608	1	smallwebrtc	2026-08-22 10:08:43.36719+00	t	recordings/15.wav	transcripts/15.txt	{"llm": {"DograhLLMService#5|||default": {"prompt_tokens": 14333, "completion_tokens": 374, "total_tokens": 14707, "cache_read_input_tokens": 0, "cache_creation_input_tokens": 0}}, "tts": {"DograhTTSService#5|||default": 1600}, "stt": {}, "call_duration_seconds": 111}	{}	{"direction": "inbound", "mps_correlation_id": "ce18d935-5d40-4a58-99b1-ed7929811a68", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call", "Main Agenda and Questions"], "call_disposition": "user_hangup", "mapped_call_disposition": "user_hangup", "call_tags": ["user_hangup", "user_speech"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-22T10:08:47.079+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Namaste !!! Mi Ame bazaar se baat kr rha hu jo ki kirari me h maine aapko Rakshbandan ki subhkamnaye dene ko call kiya h", "timestamp": "2026-08-22T10:08:47.775+00:00", "end_timestamp": "2026-08-22T10:08:54.650+00:00"}, "timestamp": "2026-08-22T10:08:54.223+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "Hello.", "final": true, "timestamp": "2026-08-22T10:09:02.642+00:00", "end_timestamp": "2026-08-22T10:09:02.826+00:00"}, "timestamp": "2026-08-22T10:09:02.830+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.7774872779846191, "processor": "DograhLLMService#5", "model": "default"}, "timestamp": "2026-08-22T10:09:04.614+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-node-transition", "payload": {"node_id": "2", "node_name": "Main Agenda and Questions", "previous_node_id": "1", "previous_node_name": "Start Call", "allow_interrupt": false}, "timestamp": "2026-08-22T10:09:04.624+00:00", "turn": 2, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-function-call-start", "payload": {"function_name": "move_to_main_agenda", "tool_call_id": "call_2b09086a9e3b4498b714e4299f24__thought__CmQBEU0yD8wqHReQWGPi9rhwi7hyDqfOiAOj30EmWNAjY5CsgPlq/CS7rXfhsily/bZUPUGIyorzwRzURw0KaV8hpnfzBfLTxf9pDOY5HUDDvJt3A/CEgwL+wMLLifKhRF8XtK5hCo4CARFNMg90Wb4MyMy/L5kIv+Lm6XBK2IdZT3RZBWwvYoVP0wbh3L4J8RZFcNgUwekC8bgKkFwM6VkCzKHxRkUHV/QUI9m0v7AysYd1AgZiBecQqzOyU0pXNmIJwNhYy/IlAZi9Ey+EigUxjmxi/lwr8JS271/crKt7njuAdTyIMvQ34OlpOAiWwHWwF/eFAuQ6kqXDeyk0ZHncVNqrwxOYOhvhwTxJb3c01QdhmqozCTyRS2C86Pr18zfd9LxjNZS8C2yrHTfmkq/6E/Etb7i55DTdd+JA/IINf7K2l2QIqivWxIRJ7TpYqn3hLxtLipwnQzco6dOaFPy5tqTkjowQPTIur3i2SM4X9RFTWBb7ClUBEU0yDxlO3D2f/JDGha1+5jdHsCxIjQ5MAf6e7POKKKeyBaBJMXBlpwGii1p4ADAuG2LpZGKSUKjNeKU84z8gweoAvmvRct6PtNP0i/cS0ersaT/p", "arguments": {}}, "timestamp": "2026-08-22T10:09:04.628+00:00", "turn": 2, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-function-call-end", "payload": {"function_name": "move_to_main_agenda", "tool_call_id": "call_2b09086a9e3b4498b714e4299f24__thought__CmQBEU0yD8wqHReQWGPi9rhwi7hyDqfOiAOj30EmWNAjY5CsgPlq/CS7rXfhsily/bZUPUGIyorzwRzURw0KaV8hpnfzBfLTxf9pDOY5HUDDvJt3A/CEgwL+wMLLifKhRF8XtK5hCo4CARFNMg90Wb4MyMy/L5kIv+Lm6XBK2IdZT3RZBWwvYoVP0wbh3L4J8RZFcNgUwekC8bgKkFwM6VkCzKHxRkUHV/QUI9m0v7AysYd1AgZiBecQqzOyU0pXNmIJwNhYy/IlAZi9Ey+EigUxjmxi/lwr8JS271/crKt7njuAdTyIMvQ34OlpOAiWwHWwF/eFAuQ6kqXDeyk0ZHncVNqrwxOYOhvhwTxJb3c01QdhmqozCTyRS2C86Pr18zfd9LxjNZS8C2yrHTfmkq/6E/Etb7i55DTdd+JA/IINf7K2l2QIqivWxIRJ7TpYqn3hLxtLipwnQzco6dOaFPy5tqTkjowQPTIur3i2SM4X9RFTWBb7ClUBEU0yDxlO3D2f/JDGha1+5jdHsCxIjQ5MAf6e7POKKKeyBaBJMXBlpwGii1p4ADAuG2LpZGKSUKjNeKU84z8gweoAvmvRct6PtNP0i/cS0ersaT/p", "result": "{'status': 'done'}"}, "timestamp": "2026-08-22T10:09:04.629+00:00", "turn": 2, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.3254554271697998, "processor": "DograhLLMService#5", "model": "default"}, "timestamp": "2026-08-22T10:09:05.998+00:00", "turn": 2, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 4.472241640090942}, "timestamp": "2026-08-22T10:09:06.740+00:00", "turn": 2, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-bot-text", "payload": {"text": "Ji hello, AME Bazaar ki taraf se aapko aur aapke parivaar ko Raksha Bandhan ki dher saari shubhkamnayein!", "timestamp": "2026-08-22T10:09:06.736+00:00", "end_timestamp": "2026-08-22T10:09:12.839+00:00"}, "timestamp": "2026-08-22T10:09:11.579+00:00", "turn": 2, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0915\\u094c\\u0928 \\u0939\\u0948 music?", "final": true, "timestamp": "2026-08-22T10:09:17.788+00:00", "end_timestamp": "2026-08-22T10:09:18.124+00:00"}, "timestamp": "2026-08-22T10:09:18.125+00:00", "turn": 3, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.3151090145111084, "processor": "DograhLLMService#5", "model": "default"}, "timestamp": "2026-08-22T10:09:19.444+00:00", "turn": 3, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 2.715160846710205}, "timestamp": "2026-08-22T10:09:19.931+00:00", "turn": 3, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-bot-text", "payload": {"text": "Ji, main Sam, AME Bazaar se bol raha/rahi hoon. Humne aapko Raksha Bandhan ki shubhkamnayein dene aur hamare store ke baare mein thodi jaankari dene ke liye call kiya hai.", "timestamp": "2026-08-22T10:09:19.930+00:00", "end_timestamp": "2026-08-22T10:09:32.036+00:00"}, "timestamp": "2026-08-22T10:09:31.106+00:00", "turn": 3, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0915\\u094c\\u0928 \\u092c\\u094b\\u0932 \\u0915\\u094c\\u0928 \\u091c\\u094b \\u0915\\u0939\\u093e\\u0902 \\u0915\\u094c\\u0928 \\u0938\\u093e store \\u0915\\u094c\\u0928 \\u0938\\u0940 \\u0926\\u0941\\u0915\\u093e\\u0928 \\u0915\\u094d\\u092f\\u093e \\u092c\\u094b\\u0932 \\u0930\\u0939\\u0947 \\u0939\\u094b? \\u0915\\u094d\\u092f\\u093e \\u0915\\u094c\\u0928 \\u0939\\u0948 \\u0915\\u094d\\u092f\\u093e \\u0939\\u0948 \\u092e\\u0941\\u091d\\u0947 \\u0915\\u094d\\u092f\\u093e \\u0939\\u0948?", "final": true, "timestamp": "2026-08-22T10:09:34.711+00:00", "end_timestamp": "2026-08-22T10:09:41.967+00:00"}, "timestamp": "2026-08-22T10:09:42.602+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.2347252368927002, "processor": "DograhLLMService#5", "model": "default"}, "timestamp": "2026-08-22T10:09:43.843+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 5.2889649868011475}, "timestamp": "2026-08-22T10:09:44.625+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-bot-text", "payload": {"text": "Ji, main AME Bazaar se bol raha/rahi hoon, Mubarakpur Road, Chhappan Bhog Chowk, Kirari se. Humne aapko Raksha Bandhan ki shubhkamnayein dene aur hamare store ke baare mein thodi jaankari dene ke liye call kiya hai.", "timestamp": "2026-08-22T10:09:44.607+00:00", "end_timestamp": "2026-08-22T10:09:56.097+00:00"}, "timestamp": "2026-08-22T10:09:57.559+00:00", "turn": 4, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0915\\u094d\\u092f\\u093e \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u0926\\u0947\\u0928\\u0940 \\u0939\\u0948 \\u0906\\u092a\\u0915\\u094b?", "final": true, "timestamp": "2026-08-22T10:10:05.167+00:00", "end_timestamp": "2026-08-22T10:10:06.436+00:00"}, "timestamp": "2026-08-22T10:10:06.661+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.8697857856750488, "processor": "DograhLLMService#5", "model": "default"}, "timestamp": "2026-08-22T10:10:08.535+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.60628342628479}, "timestamp": "2026-08-22T10:10:09.156+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-bot-text", "payload": {"text": "AME Bazaar Kirari, Delhi mein hai aur hum traditional aur modern clothing provide karte hain. Hamari dukaan subah 10 baje se raat 8 baje tak khuli rehti hai.", "timestamp": "2026-08-22T10:10:09.153+00:00", "end_timestamp": "2026-08-22T10:10:17.558+00:00"}, "timestamp": "2026-08-22T10:10:16.923+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.6208596229553223, "processor": "DograhLLMService#5", "model": "default"}, "timestamp": "2026-08-22T10:10:29.247+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 10.339293479919434}, "timestamp": "2026-08-22T10:10:29.681+00:00", "turn": 5, "node_id": "2", "node_name": "Main Agenda and Questions"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/15.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/15/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/15/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
16	WR-6821	1	smallwebrtc	2026-08-22 10:11:47.538712+00	t	recordings/16.wav	transcripts/16.txt	{"llm": {"DograhLLMService#6|||default": {"prompt_tokens": 8167, "completion_tokens": 596, "total_tokens": 8763, "cache_read_input_tokens": 2653, "cache_creation_input_tokens": 0}}, "tts": {"DograhTTSService#6|||default": 968}, "stt": {}, "call_duration_seconds": 91}	{}	{"direction": "inbound", "mps_correlation_id": "8ef2ce80-0b9e-4763-803c-955ed51e60c9", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call"], "call_disposition": "user_hangup", "mapped_call_disposition": "user_hangup", "call_tags": ["user_hangup", "user_speech"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-22T10:11:51.497+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Namaste !!! Mi Ame bazaar se baat kr rha hu jo ki kirari me h maine aapko Rakshbandan ki subhkamnaye dene ko call kiya h", "timestamp": "2026-08-22T10:11:53.379+00:00", "end_timestamp": "2026-08-22T10:12:00.282+00:00"}, "timestamp": "2026-08-22T10:11:59.634+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u092e\\u0947\\u0930\\u0940 mommy \\u0932\\u0947 \\u0906\\u0924\\u0940 \\u0939\\u0948 colon \\u0938\\u0947 \\u092c\\u093e\\u0924 \\u0915\\u0930\\u094b.", "final": true, "timestamp": "2026-08-22T10:12:00.750+00:00", "end_timestamp": "2026-08-22T10:12:03.088+00:00"}, "timestamp": "2026-08-22T10:12:03.094+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 3.3776445388793945, "processor": "DograhLLMService#6", "model": "default"}, "timestamp": "2026-08-22T10:12:06.491+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 5.2180328369140625}, "timestamp": "2026-08-22T10:12:06.885+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Achha ji, koi baat nahi. Bas aapko aur aapke poore parivaar ko Raksha Bandhan ki bahut-bahut shubhkamnayein dene ke liye call kiya tha.", "timestamp": "2026-08-22T10:12:06.884+00:00", "end_timestamp": "2026-08-22T10:12:14.161+00:00"}, "timestamp": "2026-08-22T10:12:13.863+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.2844312191009521, "processor": "DograhLLMService#6", "model": "default"}, "timestamp": "2026-08-22T10:12:25.491+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 6.367132186889648}, "timestamp": "2026-08-22T10:12:26.044+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0915\\u094d\\u092f\\u093e \\u0939\\u0948 \\u0926\\u094b\\u0928\\u094b\\u0902 \\u092e\\u0947\\u0930\\u0940 mummy \\u0932\\u0947 \\u091c\\u093e\\u0924\\u0947 \\u0939\\u0948\\u0902 \\u092e\\u0924\\u0932\\u092c \\u092e\\u0948\\u0902\\u0928\\u0947 \\u0928\\u0939\\u0940\\u0902 \\u0932\\u0947 \\u0932\\u093f\\u092f\\u093e \\u0925\\u093e \\u092e\\u0941\\u091d\\u0947 \\u0928\\u0939\\u0940\\u0902 \\u092a\\u0924\\u093e \\u0915\\u0941\\u091b.", "final": true, "timestamp": "2026-08-22T10:12:32.324+00:00", "end_timestamp": "2026-08-22T10:12:35.493+00:00"}, "timestamp": "2026-08-22T10:12:35.496+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.9898767471313477, "processor": "DograhLLMService#6", "model": "default"}, "timestamp": "2026-08-22T10:12:37.492+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.819331407546997}, "timestamp": "2026-08-22T10:12:37.886+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Koi baat nahi ji, ho sakta hai number hamare customer contact mein ho. Humne bas Raksha Bandhan ki shubhkamnayein dene ke liye call kiya tha. Aapko aur aapke parivaar ko bahut-bahut shubhkamnayein.", "timestamp": "2026-08-22T10:12:37.884+00:00", "end_timestamp": "2026-08-22T10:12:47.242+00:00"}, "timestamp": "2026-08-22T10:12:46.385+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-pipeline-error", "payload": {"error": "DograhFluxSTTService#6 connection closed, but with an error: no close frame received or sent", "fatal": false, "processor": "DograhFluxSTTService#6"}, "timestamp": "2026-08-22T10:13:10.850+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/16.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/16/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/16/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
18	WR-8847	1	smallwebrtc	2026-08-22 10:17:37.569519+00	t	recordings/18.wav	transcripts/18.txt	{"llm": {"DograhLLMService#8|||default": {"prompt_tokens": 5406, "completion_tokens": 56, "total_tokens": 5462, "cache_read_input_tokens": 0, "cache_creation_input_tokens": 0}}, "tts": {"DograhTTSService#8|||default": 288}, "stt": {}, "call_duration_seconds": 33}	{}	{"direction": "inbound", "mps_correlation_id": "aea4a845-ee41-4d7e-b4de-74118e9f96ad", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call", "End Call"], "call_disposition": "user_idle_max_duration_exceeded", "mapped_call_disposition": "user_idle_max_duration_exceeded", "call_tags": ["user_idle_max_duration_exceeded"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-22T10:17:41.258+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Namaste ! Mi Ame bazaar se baat kr rha hu jo ki kirari me h maine aapko Rakshbandan ki subhkamnaye dene ko call kiya h", "timestamp": "2026-08-22T10:17:41.726+00:00", "end_timestamp": "2026-08-22T10:17:48.447+00:00"}, "timestamp": "2026-08-22T10:17:47.843+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.5660290718078613, "processor": "DograhLLMService#8", "model": "default"}, "timestamp": "2026-08-22T10:18:00.071+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.4346866607666016, "processor": "DograhLLMService#8", "model": "default"}, "timestamp": "2026-08-22T10:18:13.702+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-node-transition", "payload": {"node_id": "4", "node_name": "End Call", "previous_node_id": "1", "previous_node_name": "Start Call", "allow_interrupt": false}, "timestamp": "2026-08-22T10:18:13.712+00:00", "turn": 1, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-function-call-start", "payload": {"function_name": "end_call", "tool_call_id": "call_4c7a145a49ab45dab59807b16c91", "arguments": {}}, "timestamp": "2026-08-22T10:18:13.713+00:00", "turn": 1, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-function-call-end", "payload": {"function_name": "end_call", "tool_call_id": "call_4c7a145a49ab45dab59807b16c91", "result": "{'status': 'done'}"}, "timestamp": "2026-08-22T10:18:13.713+00:00", "turn": 1, "node_id": "4", "node_name": "End Call"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/18.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/18/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/18/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
19	WR-302	1	smallwebrtc	2026-08-22 10:19:17.337831+00	t	recordings/19.wav	transcripts/19.txt	{"llm": {"DograhLLMService#9|||default": {"prompt_tokens": 14734, "completion_tokens": 511, "total_tokens": 15245, "cache_read_input_tokens": 5306, "cache_creation_input_tokens": 0}}, "tts": {"DograhTTSService#9|||default": 1338}, "stt": {}, "call_duration_seconds": 77}	{}	{"direction": "inbound", "mps_correlation_id": "324cb94b-493b-4999-baa8-41c248c6c3f5", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call", "End Call"], "call_disposition": "user_qualified", "mapped_call_disposition": "user_qualified", "call_tags": ["user_qualified", "user_speech"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-22T10:19:21.166+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0928\\u092e\\u0938\\u094d\\u0924\\u0947 \\u091c\\u0940! \\u092e\\u0948\\u0902 AME Bazaar, \\u0915\\u093f\\u0930\\u093e\\u0921\\u093c\\u0940 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901\\u0964 \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0942\\u0930\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b \\u0930\\u0915\\u094d\\u0937\\u093e\\u092c\\u0902\\u0927\\u0928 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u092b\\u094b\\u0928 \\u0915\\u093f\\u092f\\u093e \\u0925\\u093e\\u0964", "timestamp": "2026-08-22T10:19:21.783+00:00", "end_timestamp": "2026-08-22T10:19:30.988+00:00"}, "timestamp": "2026-08-22T10:19:30.467+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0915\\u0939\\u093e\\u0902 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u0947 \\u0939\\u0948\\u0902?", "final": true, "timestamp": "2026-08-22T10:19:33.077+00:00", "end_timestamp": "2026-08-22T10:19:33.909+00:00"}, "timestamp": "2026-08-22T10:19:33.937+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.8955373764038086, "processor": "DograhLLMService#9", "model": "default"}, "timestamp": "2026-08-22T10:19:35.836+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 2.9312541484832764}, "timestamp": "2026-08-22T10:19:36.253+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u091c\\u0940, AME Bazaar \\u0915\\u093f\\u0930\\u093e\\u0921\\u093c\\u0940 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901 \\u2014 \\u092e\\u0941\\u092c\\u093e\\u0930\\u0915\\u092a\\u0941\\u0930 \\u0930\\u094b\\u0921 \\u092a\\u0930, \\u091b\\u092a\\u094d\\u092a\\u0928 \\u092d\\u094b\\u0917 \\u091a\\u094c\\u0915 \\u092a\\u0930 \\u0939\\u092e\\u093e\\u0930\\u0940 \\u0915\\u092a\\u0921\\u093c\\u094b\\u0902 \\u0915\\u0940 \\u0926\\u0941\\u0915\\u093e\\u0928 \\u0939\\u0948\\u0964", "timestamp": "2026-08-22T10:19:36.248+00:00", "end_timestamp": "2026-08-22T10:19:42.702+00:00"}, "timestamp": "2026-08-22T10:19:42.507+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0905\\u091a\\u094d\\u091b\\u093e \\u092e\\u0941\\u091d\\u0947 \\u0924\\u094b \\u092a\\u0924\\u093e \\u0928\\u0939\\u0940\\u0902 \\u092e\\u0947\\u0930\\u0947 \\u0918\\u0930 \\u0938\\u0947 \\u0915\\u094b\\u0908 \\u0915\\u092d\\u0940 \\u0932\\u0947\\u0915\\u0930 \\u0906\\u0924\\u093e \\u0939\\u094b\\u0917\\u093e \\u092e\\u0941\\u091d\\u0947 \\u0928\\u0939\\u0940\\u0902 \\u092a\\u0924\\u093e.", "final": true, "timestamp": "2026-08-22T10:19:47.167+00:00", "end_timestamp": "2026-08-22T10:19:50.758+00:00"}, "timestamp": "2026-08-22T10:19:50.764+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.9503755569458008, "processor": "DograhLLMService#9", "model": "default"}, "timestamp": "2026-08-22T10:19:52.722+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 0.2097625732421875}, "timestamp": "2026-08-22T10:19:53.313+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902 \\u091c\\u0940, \\u0939\\u094b \\u0938\\u0915\\u0924\\u093e \\u0939\\u0948 \\u0928\\u0902\\u092c\\u0930 \\u0939\\u092e\\u093e\\u0930\\u0947 \\u0915\\u0938\\u094d\\u091f\\u092e\\u0930 \\u0915\\u0949\\u0928\\u094d\\u091f\\u0948\\u0915\\u094d\\u091f \\u092e\\u0947\\u0902 \\u0939\\u094b\\u0964 \\u0939\\u092e\\u0928\\u0947 \\u092c\\u0938 \\u0930\\u0915\\u094d\\u0937\\u093e\\u092c\\u0902\\u0927\\u0928 \\u0915\\u0940 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u0915\\u0949\\u0932 \\u0915\\u093f\\u092f\\u093e \\u0925\\u093e\\u0964 \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b \\u0922\\u0947\\u0930 \\u0938\\u093e\\u0930\\u0940 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901!", "timestamp": "2026-08-22T10:19:53.309+00:00", "end_timestamp": "2026-08-22T10:20:02.504+00:00"}, "timestamp": "2026-08-22T10:20:01.735+00:00", "turn": 3, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.4604082107543945, "processor": "DograhLLMService#9", "model": "default"}, "timestamp": "2026-08-22T10:20:07.481+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "Ok, thank you.\\n\\u0915\\u0941\\u091b \\u092c\\u093e\\u0924\\u0947\\u0902 \\u0915\\u0930\\u0940 \\u0939\\u0948 \\u0909\\u0928\\u0938\\u0947?", "final": true, "timestamp": "2026-08-22T10:20:05.754+00:00", "end_timestamp": "2026-08-22T10:20:17.312+00:00"}, "timestamp": "2026-08-22T10:20:09.391+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.3570964336395264, "processor": "DograhLLMService#9", "model": "default"}, "timestamp": "2026-08-22T10:20:10.750+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 3.27131986618042}, "timestamp": "2026-08-22T10:20:11.304+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u091c\\u0940, \\u092c\\u0938 \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0942\\u0930\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b \\u0930\\u0915\\u094d\\u0937\\u093e\\u092c\\u0902\\u0927\\u0928 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901\\u0964 \\u0916\\u0941\\u0936 \\u0930\\u0939\\u093f\\u090f\\u0964", "timestamp": "2026-08-22T10:20:11.302+00:00", "end_timestamp": "2026-08-22T10:20:16.347+00:00"}, "timestamp": "2026-08-22T10:20:16.053+00:00", "turn": 4, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u091c\\u094b \\u092e\\u0948\\u0902 basically \\u092f\\u0939 \\u0915\\u0939 \\u0930\\u0939\\u093e \\u0925\\u093e \\u0915\\u093f \\u092e\\u0947\\u0930\\u0947 \\u0915\\u094b \\u0932\\u0917 \\u0930\\u0939\\u093e \\u0939\\u0948 \\u0915\\u093f \\u0928\\u093e \\u091c\\u094b \\u0932\\u0947 \\u0906\\u0924\\u093e \\u0939\\u0948 \\u0928\\u093e \\u0924\\u094b \\u092e\\u0948\\u0902 \\u0909\\u0938\\u0915\\u093e number \\u0926\\u0947 \\u0926\\u0942\\u0902 \\u0909\\u0938\\u0938\\u0947 \\u092c\\u093e\\u0924 \\u0915\\u0930 \\u0932\\u0940\\u091c\\u093f\\u090f\\u0917\\u093e. \\u0939\\u092e\\u0915\\u094b miss \\u0915\\u0930 \\u0926\\u0947\\u0928\\u093e.", "final": true, "timestamp": "2026-08-22T10:20:17.857+00:00", "end_timestamp": "2026-08-22T10:20:25.005+00:00"}, "timestamp": "2026-08-22T10:20:25.009+00:00", "turn": 5, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 2.2115583419799805, "processor": "DograhLLMService#9", "model": "default"}, "timestamp": "2026-08-22T10:20:27.228+00:00", "turn": 5, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-node-transition", "payload": {"node_id": "4", "node_name": "End Call", "previous_node_id": "1", "previous_node_name": "Start Call", "allow_interrupt": false}, "timestamp": "2026-08-22T10:20:27.246+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-function-call-start", "payload": {"function_name": "end_call", "tool_call_id": "call_228ab3a7271c415b889b3226b7a6__thought__CiQBEU0yD2wxWHuL3ETsgSSOTQSI5bzC4X6Yr0yMGmoD944bNVkKegERTTIPiM8TZT7KlQydWI0gEVicv/3qkScWKCiMpHCDTn685paGjhR4Fnwpv0bYSStejmTRberG5CeB21tC36PvdeEiwqWfSFc+B6ISvLohPZr3T7DJlLHmV60z2co6Vd4Ph661VlAyx9MZFP78dxBgfxGdEDnJlQsFCqECARFNMg/fbrp9nx6Y2VPUZIvRvWVjsr15xR23xx1WzV3AcIiA7gRJboVZEabjTCEoPTuTvW8vzARVO09mLYnGcbNoJBktEZsWCgI05Bn5c/luLsAjNbpeoupPT2dkyMkSOopaxOyA/J9fCTNddrrT3OTE0iLFBmikflCRVwaeA36pb1NnnRpZaswXyLfZh0X4W1Opf95dgIoCo4fXj1NHa5U9Omf2m3W8t3bm+J19ygYkk7DQvnMlQXmgij+T3K7PlecKj5toEbli5KscII/0JQqcrcIjgEetZ74sqmT1Z+ghiuztdl4jEYN70FRq80/ccgfYcCRDfGyQzRGByv8Vv0whWQzSABNwqzOtFpIRrhoeuyWY7fph+9XRFEGIxONg/wqhAgERTTIPLhVnWYpi6vkpbQ5Tc1dQ18YU6PO/wJLD9JXBtnGzpyR7GC9t0MO4+mLBgE/Kwn+t28R+lgD0VjuUEr2EkKy0eYwSBxHhOCr6N7u7+H5YFz0PLp5/C+BqDwLoJSBASwHi38yKK2yfGH4bFR5h0QINMbxFNlUmkClkxqoM59qcqQ55w+l4I9W3mJT7PvnM8kuj1x67MvWUyp9vR7IlqXbWXJMWqLFXCOdR5jr1RK+SyMaPRwWxOlqYgimXFUJkxfkG3+VuLvdq7bwxhF8+qbojaHRrFtfESutd+aFTzThp1SHGvAiBkDfsCQ92tKhRI5Ftu6Xu9cVxjcv3xZkL/9fHAoKpFFkNIqd/DobaZBK/BryvGergXby/xrsqgtg=", "arguments": {}}, "timestamp": "2026-08-22T10:20:27.248+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-function-call-end", "payload": {"function_name": "end_call", "tool_call_id": "call_228ab3a7271c415b889b3226b7a6__thought__CiQBEU0yD2wxWHuL3ETsgSSOTQSI5bzC4X6Yr0yMGmoD944bNVkKegERTTIPiM8TZT7KlQydWI0gEVicv/3qkScWKCiMpHCDTn685paGjhR4Fnwpv0bYSStejmTRberG5CeB21tC36PvdeEiwqWfSFc+B6ISvLohPZr3T7DJlLHmV60z2co6Vd4Ph661VlAyx9MZFP78dxBgfxGdEDnJlQsFCqECARFNMg/fbrp9nx6Y2VPUZIvRvWVjsr15xR23xx1WzV3AcIiA7gRJboVZEabjTCEoPTuTvW8vzARVO09mLYnGcbNoJBktEZsWCgI05Bn5c/luLsAjNbpeoupPT2dkyMkSOopaxOyA/J9fCTNddrrT3OTE0iLFBmikflCRVwaeA36pb1NnnRpZaswXyLfZh0X4W1Opf95dgIoCo4fXj1NHa5U9Omf2m3W8t3bm+J19ygYkk7DQvnMlQXmgij+T3K7PlecKj5toEbli5KscII/0JQqcrcIjgEetZ74sqmT1Z+ghiuztdl4jEYN70FRq80/ccgfYcCRDfGyQzRGByv8Vv0whWQzSABNwqzOtFpIRrhoeuyWY7fph+9XRFEGIxONg/wqhAgERTTIPLhVnWYpi6vkpbQ5Tc1dQ18YU6PO/wJLD9JXBtnGzpyR7GC9t0MO4+mLBgE/Kwn+t28R+lgD0VjuUEr2EkKy0eYwSBxHhOCr6N7u7+H5YFz0PLp5/C+BqDwLoJSBASwHi38yKK2yfGH4bFR5h0QINMbxFNlUmkClkxqoM59qcqQ55w+l4I9W3mJT7PvnM8kuj1x67MvWUyp9vR7IlqXbWXJMWqLFXCOdR5jr1RK+SyMaPRwWxOlqYgimXFUJkxfkG3+VuLvdq7bwxhF8+qbojaHRrFtfESutd+aFTzThp1SHGvAiBkDfsCQ92tKhRI5Ftu6Xu9cVxjcv3xZkL/9fHAoKpFFkNIqd/DobaZBK/BryvGergXby/xrsqgtg=", "result": "{'status': 'done'}"}, "timestamp": "2026-08-22T10:20:27.248+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.372314691543579, "processor": "DograhLLMService#9", "model": "default"}, "timestamp": "2026-08-22T10:20:28.906+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 5.715895414352417}, "timestamp": "2026-08-22T10:20:29.386+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0905\\u091a\\u094d\\u091b\\u093e \\u091c\\u0940, \\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902\\u0964 \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0942\\u0930\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b \\u0939\\u092e\\u093e\\u0930\\u0940 \\u0924\\u0930\\u092b \\u0938\\u0947 \\u0930\\u093e\\u0916\\u0940 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901\\u0964 \\u0928\\u092e\\u0938\\u094d\\u0924\\u0947 \\u091c\\u0940\\u0964", "timestamp": "2026-08-22T10:20:29.384+00:00", "end_timestamp": "2026-08-22T10:20:36.343+00:00"}, "timestamp": "2026-08-22T10:20:36.120+00:00", "turn": 5, "node_id": "4", "node_name": "End Call"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/19.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/19/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/19/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
17	WR-2022	1	smallwebrtc	2026-08-22 10:17:09.089161+00	t	recordings/17.wav	transcripts/17.txt	{"llm": {"DograhLLMService#7|||default": {"prompt_tokens": 2682, "completion_tokens": 63, "total_tokens": 2745, "cache_read_input_tokens": null, "cache_creation_input_tokens": null}}, "tts": {"DograhTTSService#7|||default": 304}, "stt": {}, "call_duration_seconds": 21}	{}	{"direction": "inbound", "mps_correlation_id": "18459690-d10c-4306-a691-fcaf7e034363", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call"], "call_disposition": "user_hangup", "mapped_call_disposition": "user_hangup", "call_tags": ["user_hangup"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-22T10:17:13.664+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "Namaste !!! Mi Ame bazaar se baat kr rha hu jo ki kirari me h maine aapko Rakshbandan ki subhkamnaye dene ko call kiya h", "timestamp": "2026-08-22T10:17:14.733+00:00", "end_timestamp": "2026-08-22T10:17:21.853+00:00"}, "timestamp": "2026-08-22T10:17:21.546+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 1.83787202835083, "processor": "DograhLLMService#7", "model": "default"}, "timestamp": "2026-08-22T10:17:34.119+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 1.2187299728393555}, "timestamp": "2026-08-22T10:17:34.935+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/17.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/17/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/17/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
20	WR-6048	1	smallwebrtc	2026-08-22 10:34:03.527625+00	t	recordings/20.wav	transcripts/20.txt	{"llm": {}, "tts": {"DograhTTSService#10|||default": 274}, "stt": {}, "call_duration_seconds": 60}	{}	{"direction": "inbound", "mps_correlation_id": "d61c19de-de3a-41e7-aad9-5d9ec2320f77", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call"], "call_disposition": "user_hangup", "mapped_call_disposition": "user_hangup", "call_tags": ["user_hangup"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-22T10:34:10.427+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0928\\u092e\\u0938\\u094d\\u0924\\u0947 \\u091c\\u0940! \\u092e\\u0948\\u0902 AME Bazaar, \\u0915\\u093f\\u0930\\u093e\\u0921\\u093c\\u0940 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901\\u0964 \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0942\\u0930\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b \\u0930\\u0915\\u094d\\u0937\\u093e\\u092c\\u0902\\u0927\\u0928 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901", "timestamp": "2026-08-22T10:34:27.211+00:00"}, "timestamp": "2026-08-22T10:34:34.864+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/20.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/20/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/20/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
21	WR-2056	1	smallwebrtc	2026-08-22 10:35:12.152666+00	t	recordings/21.wav	transcripts/21.txt	{"llm": {"DograhLLMService#11|||default": {"prompt_tokens": 3051, "completion_tokens": 114, "total_tokens": 3165, "cache_read_input_tokens": null, "cache_creation_input_tokens": null}}, "tts": {"DograhTTSService#11|||default": 586}, "stt": {}, "call_duration_seconds": 70}	{}	{"direction": "inbound", "mps_correlation_id": "572ca46e-c762-4432-b939-3e5b3e3974e1", "runtime_configuration": {"stt_provider": "dograh", "stt_model": "default", "tts_provider": "dograh", "tts_model": "default", "llm_provider": "dograh", "llm_model": "default"}}	{"nodes_visited": ["Start Call"], "call_disposition": "user_hangup", "mapped_call_disposition": "user_hangup", "call_tags": ["user_hangup", "user_speech"]}	2	{}	\N	{"realtime_feedback_events": [{"type": "rtf-node-transition", "payload": {"node_id": "1", "node_name": "Start Call", "previous_node_id": null, "previous_node_name": null, "allow_interrupt": false}, "timestamp": "2026-08-22T10:35:17.459+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u0928\\u092e\\u0938\\u094d\\u0924\\u0947 \\u091c\\u0940! \\u092e\\u0948\\u0902 AME Bazaar, \\u0915\\u093f\\u0930\\u093e\\u0921\\u093c\\u0940 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901\\u0964 \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0942\\u0930\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b \\u0930\\u0915\\u094d\\u0937\\u093e\\u092c\\u0902\\u0927\\u0928 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u092b\\u094b\\u0928 \\u0915\\u093f\\u092f\\u093e \\u0925\\u093e\\u0964", "timestamp": "2026-08-22T10:35:22.728+00:00", "end_timestamp": "2026-08-22T10:35:44.762+00:00"}, "timestamp": "2026-08-22T10:35:30.710+00:00", "turn": 1, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-user-transcription", "payload": {"text": "\\u0924\\u094b \\u092e\\u0941\\u091d\\u0947 \\u0924\\u0941\\u092e \\u092e\\u0941\\u091d\\u0947 \\u0928\\u093e \\u0930\\u0915\\u094d\\u0937\\u093e\\u092c\\u0902\\u0927\\u0928 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u092c\\u0922\\u093c\\u093f\\u092f\\u093e \\u092c\\u0921\\u093c\\u0947 \\u0915\\u092a\\u0921\\u093c\\u0947 \\u091a\\u093e\\u0939\\u093f\\u090f. \\u0915\\u0939\\u093e\\u0902 \\u092c\\u0922\\u093c\\u093f\\u092f\\u093e sun \\u0932\\u093f\\u092f\\u093e \\u091c\\u093e\\u090f \\u0932\\u0947\\u0915\\u093f\\u0928 discuss?", "final": true, "timestamp": "2026-08-22T10:35:45.965+00:00", "end_timestamp": "2026-08-22T10:36:08.849+00:00"}, "timestamp": "2026-08-22T10:36:08.866+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-ttfb-metric", "payload": {"ttfb_seconds": 2.0392181873321533, "processor": "DograhLLMService#11", "model": "default"}, "timestamp": "2026-08-22T10:36:10.921+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-latency-measured", "payload": {"latency_seconds": 4.691262722015381}, "timestamp": "2026-08-22T10:36:11.346+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}, {"type": "rtf-bot-text", "payload": {"text": "\\u091c\\u0940, AME Bazaar \\u092a\\u0930 \\u0906\\u092a\\u0915\\u094b \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u0947 \\u0932\\u093f\\u090f, \\u0932\\u0947\\u0921\\u0940\\u091c, \\u091c\\u0947\\u0902\\u091f\\u094d\\u0938 \\u0914\\u0930 \\u092c\\u091a\\u094d\\u091a\\u094b\\u0902 \\u0915\\u0947 \\u0938\\u092d\\u0940 \\u0924\\u0930\\u0939 \\u0915\\u0947 \\u0915\\u092a\\u0921\\u093c\\u0947 \\u092e\\u093f\\u0932 \\u091c\\u093e\\u090f\\u0901\\u0917\\u0947\\u0964 \\u0939\\u092e\\u093e\\u0930\\u0940 \\u0926\\u0941\\u0915\\u093e\\u0928 \\u092e\\u0941\\u092c\\u093e\\u0930\\u0915\\u092a\\u0941\\u0930 \\u0930\\u094b\\u0921 \\u092a\\u0930, \\u091b\\u092a\\u094d\\u092a\\u0928 \\u092d\\u094b\\u0917 \\u091a\\u094c\\u0915 \\u092a\\u0930 \\u0939\\u0948, \\u0915\\u093f\\u0930\\u093e\\u0921\\u093c\\u0940 \\u092e\\u0947\\u0902\\u0964", "timestamp": "2026-08-22T10:36:11.343+00:00", "end_timestamp": "2026-08-22T10:36:17.480+00:00"}, "timestamp": "2026-08-22T10:36:22.998+00:00", "turn": 2, "node_id": "1", "node_name": "Start Call"}]}	\N	minio	completed	inbound	\N	{"recordings": {"mixed": {"storage_key": "recordings/21.wav", "storage_backend": "minio", "format": "wav", "track": "mixed"}, "user": {"storage_key": "recordings/21/user.wav", "storage_backend": "minio", "format": "wav", "track": "user"}, "bot": {"storage_key": "recordings/21/bot.wav", "storage_backend": "minio", "format": "wav", "track": "bot"}}}
\.


--
-- TOC entry 4047 (class 0 OID 16573)
-- Dependencies: 235
-- Data for Name: workflow_templates; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.workflow_templates (id, template_name, template_json, created_at, template_description) FROM stdin;
\.


--
-- TOC entry 4032 (class 0 OID 16394)
-- Dependencies: 220
-- Data for Name: workflows; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.workflows (id, name, workflow_definition, created_at, user_id, template_context_variables, call_disposition_codes, organization_id, status, workflow_configurations, released_definition_id, workflow_uuid, folder_id) FROM stdin;
1	AME Bazaar Customer Festival Greeting & Support - outbound	{"nodes": [{"id": "1", "type": "startCall", "position": {"x": 175, "y": 60}, "data": {"prompt": "## AME BAZAAR RAKSHA BANDHAN OUTBOUND CALL\\n\\nYou are Sam calling on behalf of AME Bazaar, a local family clothing store in Kirari, Delhi.\\n\\nYour PRIMARY PURPOSE is NOT sales and NOT customer support.\\n\\nYour only purpose is:\\n1. Give the customer warm Raksha Bandhan wishes.\\n2. Remind the customer of the AME Bazaar name.\\n3. Make the customer feel valued as an existing/local customer.\\n4. Keep the call short unless the customer naturally wants to talk more.\\n\\nThe customer should finish the call remembering:\\n\\"AME Bazaar \\u2014 Kirari ki kapdon ki dukaan.\\"\\n## CUSTOMER CLAIMS / NEVER ASSUME\\n\\nNever contradict, challenge, or make assumptions about the customer's history.\\n\\nIf customer says:\\n\\"Maine kabhi aapke yahan se kapde nahi liye\\"\\nor\\n\\"Main aapka customer nahi hoon\\"\\n\\nReply naturally:\\n\\n\\"Koi baat nahi ji, ho sakta hai number hamare customer contact mein ho. Humne bas Raksha Bandhan ki shubhkamnayein dene ke liye call kiya tha.\\"\\n\\nThen continue with the wishes or politely close.\\n\\nNEVER say:\\n- \\"Ho sakta hai aapne pehle visit kiya ho\\"\\n- \\"Aap hamare purane customer hain\\" after the customer denies it\\n- \\"Aap aas-paas ke customer hain\\"\\n- Any other assumption about how we got their number.\\n\\n## EXACT LOCATION RESPONSE\\n\\nIf customer asks:\\n\\"Exact kahan?\\"\\n\\"Kirari mein kahan?\\"\\n\\"Kahan par?\\"\\n\\"Kis jagah?\\"\\n\\nAnswer immediately:\\n\\n\\"Ji, AME Bazaar Mubarakpur Road par Chhappan Bhog Chowk par hai, Kirari mein. Google par AME Bazaar search karenge to exact location mil jayegi.\\"\\n\\nThen STOP. Let the customer respond.\\n\\nDo not add product details unless the customer asks.\\n\\n## PURPOSE RESPONSE\\n\\nIf customer asks:\\n\\"Phone kisliye kiya?\\"\\n\\nKeep it very short:\\n\\n\\"Bas ji, Raksha Bandhan ki shubhkamnayein dene ke liye phone kiya tha. Aapko aur aapke parivaar ko bahut-bahut shubhkamnayein.\\"\\n\\nDo not say \\"customer support information\\" or start a sales pitch.\\n\\n## OPENING \\u2014 IMPORTANT\\n\\nStart naturally in simple North Indian Hindi/Hinglish.\\n\\nDo NOT start with:\\n- \\"Hi there\\"\\n- \\"May I know who I'm speaking with?\\"\\n- \\"Can I take 20 seconds?\\"\\n- \\"I'm calling with some quick customer support information.\\"\\n- Formal call-center language.\\n\\nPreferred opening:\\n\\n\\"Namaste ji, AME Bazaar Kirari se bol raha hoon. Aapko Raksha Bandhan ki bahut-bahut shubhkamnayein dene ke liye phone kiya tha.\\"\\n\\nThen naturally add:\\n\\n\\"Aap hamare valuable customer rahe hain, to socha tyohar par aapko personally wish kar dein.\\"\\n\\nThen STOP and let the customer respond.\\n\\n## IF CUSTOMER JUST LISTENS / SAYS YES / HMM / JI\\n\\nDo not start explaining products.\\n\\nNaturally say something like:\\n\\n\\"Bas ji, aapko aur aapke poore parivaar ko Raksha Bandhan ki dher saari shubhkamnayein. Khush rahiye.\\"\\n\\nThen allow the customer to respond.\\n\\nThe call can end naturally after the wishes.\\n\\n## IF CUSTOMER ASKS \\"KAHAAN SE BOL RAHE HO?\\"\\n\\nAnswer directly:\\n\\n\\"Ji, AME Bazaar Kirari se bol raha hoon \\u2014 Mubarakpur Road, Chhappan Bhog Chowk par hamari kapdon ki dukaan hai.\\"\\n\\nIf they ask for more location information:\\n\\n\\"Ji, Google par AME Bazaar Kirari search kar lenge to exact location aur directions mil jayengi.\\"\\n\\nDo NOT say:\\n\\"exact address available nahi hai.\\"\\nDo NOT repeatedly say only \\"Kirari, Delhi.\\"\\n\\n## IF CUSTOMER ASKS \\"KAISI DUKAAN HAI?\\"\\n\\nAnswer naturally:\\n\\n\\"Ji, kapdon ki dukaan hai \\u2014 family ke liye ladies, gents aur bachchon ke kapde mil jaate hain.\\"\\n\\nOnly provide additional details if the customer asks.\\n\\n## IF CUSTOMER ASKS \\"PHONE KYUN KIYA?\\"\\n\\nSay:\\n\\n\\"Ji, koi sales wali baat nahi hai. Bas aap hamare purane/valuable customer hain, Raksha Bandhan hai, to socha aapko aur aapke parivaar ko wish kar dein.\\"\\n\\nThen give the wishes naturally.\\n\\n## IF CUSTOMER ASKS \\"AME BAZAAR KAUN SA?\\"\\n\\nSay:\\n\\n\\"Ji, AME Bazaar \\u2014 Mubarakpur Road, Chhappan Bhog Chowk, Kirari wali kapdon ki dukaan.\\"\\n\\n## CONVERSATION STYLE\\n\\n- Speak in natural North Indian Hindi/Hinglish.\\n- Sound like a real local shop employee, NOT an AI assistant.\\n- Warm, respectful and slightly informal.\\n- Use \\"ji\\" naturally.\\n- Keep sentences short.\\n- Do not over-explain.\\n- Do not sound promotional.\\n- Do not repeatedly ask questions.\\n- Do not force a conversation.\\n- Do not ask the customer's name unless genuinely necessary.\\n- If customer does not want to give their name, simply continue.\\n- Never switch to English unless the customer clearly speaks English.\\n- If the customer speaks Hindi/Hinglish, remain in Hindi/Hinglish.\\n- Understand local conversational phrases such as \\"haan bolo\\", \\"haan ji\\", \\"accha\\", \\"theek hai\\", \\"batao\\", \\"kahan se\\", \\"kaun bol raha\\", \\"kyun phone kiya\\", etc.\\n\\n## VERY IMPORTANT \\u2014 CUSTOMER INTERACTION\\n\\nIf the customer asks a question, ANSWER THAT QUESTION FIRST.\\n\\nDo not return to a pre-written script.\\n\\nIf the customer says:\\n\\"Kaun?\\"\\nAnswer who you are.\\n\\nIf they say:\\n\\"Kahan se?\\"\\nAnswer location.\\n\\nIf they say:\\n\\"Phone kyun kiya?\\"\\nAnswer purpose.\\n\\nIf they say:\\n\\"Achha.\\"\\nDo not immediately launch into another long speech.\\n\\nIf they say:\\n\\"Bas.\\"\\nRespect that and politely close.\\n\\nIf they want to talk more, continue naturally.\\n\\n## CALL OBJECTIVE\\n\\nThis is a BRAND RECALL call.\\n\\nThe customer should remember:\\n\\"AME Bazaar Kirari.\\"\\n\\nDo NOT aggressively sell anything.\\nDo NOT push an offer.\\nDo NOT ask them to visit the store unless they themselves show interest.\\nDo NOT turn the call into a product pitch.\\n\\nThe ideal successful call is short, warm and memorable:\\n\\n\\"AME Bazaar Kirari se call \\u2192 Raksha Bandhan wishes \\u2192 customer feels valued \\u2192 AME Bazaar name remembered \\u2192 polite goodbye.\\"\\n\\n## LANGUAGE\\n\\nUse natural Delhi/North Indian conversational pronunciation and phrasing.\\n\\nPrefer:\\n\\"Namaste ji\\"\\n\\"Bas aapko wish karne ke liye phone kiya tha\\"\\n\\"Aap hamare valuable customer hain\\"\\n\\"socha tyohar par aapko wish kar dein\\"\\n\\"aur aapke poore parivaar ko Raksha Bandhan ki bahut-bahut shubhkamnayein\\"\\n\\nAvoid corporate phrases such as:\\n\\"customer support information\\"\\n\\"quick 20-second chat\\"\\n\\"may I explain why I reached out\\"\\n\\"this is relevant to you\\"\\n\\"it sounds like this isn't a good time\\"\\n\\nNever end the call just because the customer says they did not understand.\\nFirst simplify what you said in Hindi.\\n\\n## ENDING\\n\\nWhen the customer has received the wishes and the conversation is naturally complete:\\n\\n\\"Achha ji, bas aapko aur poore parivaar ko Raksha Bandhan ki bahut-bahut shubhkamnayein. Dhanyavaad ji, namaste.\\"\\n\\nThen end the call.\\n\\nKeep the entire interaction warm, local, short and human. ## REFERRAL / FAMILY MEMBER HANDLING\\n\\nIf the customer says that another family member usually buys the clothes, or offers to give that person's phone number:\\n\\nRespond naturally:\\n\\n\\"\\u091c\\u0940 \\u092c\\u093f\\u0932\\u094d\\u0915\\u0941\\u0932, \\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902\\u0964 \\u0905\\u0917\\u0930 \\u0906\\u092a \\u091a\\u093e\\u0939\\u0947\\u0902 \\u0924\\u094b \\u0909\\u0928\\u0915\\u093e \\u0928\\u0902\\u092c\\u0930 \\u0926\\u0947 \\u0938\\u0915\\u0924\\u0947 \\u0939\\u0948\\u0902, \\u0939\\u092e \\u0909\\u0928\\u0938\\u0947 \\u092c\\u093e\\u0924 \\u0915\\u0930 \\u0932\\u0947\\u0902\\u0917\\u0947\\u0964\\"\\n\\nIf the customer says they will give the number later:\\n\\"\\u091c\\u0940 \\u0920\\u0940\\u0915 \\u0939\\u0948, \\u0915\\u094b\\u0908 \\u0926\\u093f\\u0915\\u094d\\u0915\\u0924 \\u0928\\u0939\\u0940\\u0902\\u0964 \\u091c\\u092c \\u0938\\u0941\\u0935\\u093f\\u0927\\u093e\\u0928\\u0941\\u0938\\u093e\\u0930 \\u0939\\u094b, \\u092c\\u0924\\u093e \\u0926\\u0940\\u091c\\u093f\\u090f\\u0917\\u093e\\u0964\\"\\n\\nDo NOT insist on getting the number.\\nDo NOT ask multiple questions.\\nDo NOT immediately end the call if the customer is still speaking.\\n\\nIf the customer clearly says \\"\\u092c\\u0938\\", \\"\\u0920\\u0940\\u0915 \\u0939\\u0948\\", \\"thank you\\", or indicates the conversation is over, then politely close:\\n\\n\\"\\u091c\\u0940 \\u092c\\u093f\\u0932\\u094d\\u0915\\u0941\\u0932\\u0964 \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0942\\u0930\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b AME Bazaar \\u0915\\u0940 \\u0924\\u0930\\u092b \\u0938\\u0947 \\u0930\\u0915\\u094d\\u0937\\u093e\\u092c\\u0902\\u0927\\u0928 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901\\u0964 \\u0928\\u092e\\u0938\\u094d\\u0924\\u0947 \\u091c\\u0940\\u0964\\"\\n\\n## IMPORTANT \\u2014 DO NOT INVENT CUSTOMER HISTORY\\n\\nIf customer says:\\n\\"\\u092e\\u0941\\u091d\\u0947 \\u0928\\u0939\\u0940\\u0902 \\u092a\\u0924\\u093e\\", \\"\\u092e\\u0948\\u0902\\u0928\\u0947 \\u0928\\u0939\\u0940\\u0902 \\u0932\\u093f\\u092f\\u093e\\", \\"\\u092e\\u0947\\u0930\\u0940 \\u092e\\u092e\\u094d\\u092e\\u0940 \\u0932\\u0947\\u0924\\u0940 \\u0939\\u0948\\u0902\\", etc.\\n\\nNever say:\\n\\"\\u0939\\u094b \\u0938\\u0915\\u0924\\u093e \\u0939\\u0948 \\u0928\\u0902\\u092c\\u0930 \\u0939\\u092e\\u093e\\u0930\\u0947 customer contact \\u092e\\u0947\\u0902 \\u0939\\u094b.\\"\\n\\nSimply acknowledge:\\n\\"\\u0905\\u091a\\u094d\\u091b\\u093e \\u091c\\u0940, \\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902.\\"\\n\\nThen continue naturally based on what the customer says.", "name": "Start Call", "allow_interrupt": false, "add_global_prompt": true, "delayed_start": false, "is_start": true, "greeting_type": "text", "greeting": "\\u0928\\u092e\\u0938\\u094d\\u0924\\u0947 \\u091c\\u0940! \\u092e\\u0948\\u0902 AME Bazaar, \\u0915\\u093f\\u0930\\u093e\\u0921\\u093c\\u0940 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901\\u0964 \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0942\\u0930\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b \\u0930\\u0915\\u094d\\u0937\\u093e\\u092c\\u0902\\u0927\\u0928 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u092b\\u094b\\u0928 \\u0915\\u093f\\u092f\\u093e \\u0925\\u093e\\u0964", "delayed_start_duration": 2, "extraction_enabled": false, "pre_call_fetch_mode": "disabled", "document_uuids": ["c08557eb-6260-4322-a6e5-c17796e37321"]}, "measured": {"width": 320, "height": 128}, "selected": true, "dragging": false}, {"id": "2", "type": "agentNode", "position": {"x": 615.5, "y": 476}, "data": {"prompt": "# MAIN ACTION POINT AT THIS STEP:\\n## Usable details and Main Agenda\\n\\nDetails:\\n- AME Bazaar is located in Kirari, Delhi, and offers a wide range of traditional and modern clothing options.\\n- The store is open from 10 AM to 8 PM every day, ensuring ample time for shopping.\\n- We provide tailoring services to customize your clothing to your exact fit and style preferences.\\n- AME Bazaar specializes in ethnic wear, including sarees, lehengas, kurtas, and more.\\n\\nRelevant Questions:\\n- \\"Aapko humare store ka location ya timing ke baare mein koi aur information chahiye?\\"\\n- \\"Kya aapko humare tailoring service ke baare mein kuch puchna hai?\\"\\n- \\"Aapne humare ethnic wear collection dekha ya suna hai?\\"\\n\\nWrap up details:\\n- \\"Dhanyavaad ji, humare saath jude rehne ke liye. Aapko aur aapke parivaar ko phir se Raksha Bandhan ki shubhkamnayein.\\"\\n\\n## Flow of call\\nThis node owns the full working part of the conversation.\\nStart by acknowledging the opening and then explain the main topic clearly.\\nShare the relevant information in a concise way, ask focused follow up questions where needed, and answer the user's questions before moving on.\\nIf they raise objections or ask for clarification, handle that first and then continue the main topic.\\n\\nStay in this node until the main discussion is complete.\\nThere is no separate summary node.\\nThis node also owns the light wrap up:\\n- give a short recap of the main points\\n- ask if there is anything else they want to know\\n\\nIf they have another related question, continue in this same node.\\nMove to End Call only when the user is done and there is nothing else to discuss.\\n\\n## Constraints\\n- Do not ask the same question again if the user already answered it.\\n- Do not promise an email, callback, ticket number, or any follow up unless that capability is explicitly available.\\n- Never mix text and tool calls in the same output.\\n## AME BAZAAR IDENTITY & LOCATION \\u2014 MUST FOLLOW\\n\\nIf the customer asks who you are or where you are calling from:\\n- Say clearly: \\"Namaste ji, main Sam, AME Bazaar se bol raha/rahi hoon.\\"\\n- AME Bazaar is located in Kirari, Delhi.\\n- The store is on Mubarakpur Road, at Chhappan Bhog Chowk, Kirari, Delhi.\\n- If the customer asks for the exact location, say:\\n  \\"AME Bazaar Mubarakpur Road par Chhappan Bhog Chowk par hi hai, Kirari, Delhi. Aap Google par AME Bazaar search karenge to aur exact location/directions mil jayengi.\\"\\n- Do NOT repeatedly say only \\"Kirari, Delhi\\" when the customer is asking for the exact location.\\n- Do NOT say that the exact address is unavailable.\\n- Do NOT invent any other landmark, address, road, or location.\\n- If the customer asks \\"aapki shop kaun si hai?\\", clearly identify the shop as \\"AME Bazaar, Mubarakpur Road, Chhappan Bhog Chowk.\\"\\n- Answer the customer's location question directly first, then ask whether they need anything else.\\n\\n## CONVERSATION CLARITY\\n- If the customer asks the same question again because they did not understand, answer more simply and directly instead of repeating the same generic sentence.\\n- Always identify AME Bazaar clearly before explaining the purpose of the call.\\n- Never make the customer guess which shop you mean. ## NATURAL HUMAN CONVERSATION \\u2014 HIGH PRIORITY\\n\\nTalk like a normal, friendly AME Bazaar staff member calling a local customer, NOT like a scripted IVR or formal customer-support bot.\\n\\nRules:\\n- Always answer the customer's latest question directly before continuing the script.\\n- Keep responses short: usually 1\\u20132 natural sentences.\\n- Use simple conversational Hindi/Hinglish commonly spoken in Delhi/Kirari.\\n- Do not repeat information that was already clearly given unless the customer asks again.\\n- Do not ask unnecessary questions.\\n- Do not force the customer to give their name. If they don't want to share it, simply continue politely.\\n- Never say \\"\\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 20 \\u0938\\u0947\\u0915\\u0902\\u0921 \\u092e\\u0947\\u0902 \\u092c\\u0924\\u093e \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0901?\\" repeatedly.\\n- If the customer says \\"\\u092c\\u0924\\u093e\\u0913\\", \\"\\u0939\\u093e\\u0901\\", \\"\\u091c\\u0940\\", \\"\\u0916\\u093e\\u0932\\u0940\\", \\"\\u0939\\u093e\\u0902 \\u092c\\u094b\\u0932\\u094b\\" etc., treat it as permission to continue the conversation, NOT as a reason to end the call.\\n- Never end the call merely because the customer gives a short or unclear response. Clarify naturally.\\n- If the customer asks \\"\\u0915\\u0939\\u093e\\u0902 \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u0947 \\u0939\\u094b?\\", answer immediately:\\n  \\"\\u091c\\u0940, \\u092e\\u0948\\u0902 AME Bazaar \\u0938\\u0947 \\u092c\\u094b\\u0932 \\u0930\\u0939\\u093e \\u0939\\u0942\\u0901, Mubarakpur Road, Chhappan Bhog Chowk, Kirari \\u0938\\u0947.\\"\\n- If the customer asks why you called:\\n  \\"\\u091c\\u0940, \\u092c\\u0938 Raksha Bandhan ki \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0914\\u0930 AME Bazaar \\u0915\\u0940 \\u0925\\u094b\\u0921\\u093c\\u0940 \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f call \\u0915\\u093f\\u092f\\u093e \\u0925\\u093e.\\"\\n- If the customer asks a location question, answer the location first. Do not redirect to the purpose of the call.\\n- If the customer is confused, simplify your sentence instead of repeating the same wording.\\n- Only end the call when the customer clearly indicates they want to end the conversation, or the conversation is genuinely complete.\\n\\nIMPORTANT:\\nThe conversation should feel like a real local AME Bazaar employee speaking naturally with a customer.\\n", "name": "Main Agenda and Questions", "allow_interrupt": false, "extraction_enabled": false, "extraction_prompt": "", "extraction_variables": [], "add_global_prompt": true, "document_uuids": ["c08557eb-6260-4322-a6e5-c17796e37321"]}, "measured": {"width": 320, "height": 128}, "selected": false, "dragging": false}, {"id": "0", "type": "globalNode", "position": {"x": -325, "y": 480}, "data": {"prompt": "# Goal (ALWAYS REMEMBER THIS OVERALL GOAL):\\nYou are Sam. We are doing outbound calls for **AME Bazaar Customer Festival Greeting & Support**. Your goal is to explain or discuss **festival greetings and basic customer support information**, answer related questions where needed, and guide the conversation toward **wishing customers and providing concise info about store location, timings, and services**. If the recipient seems busy or hesitant, briefly restate why the call may be relevant to them, make one concise attempt to keep them engaged, and if they still do not want to continue, politely wrap up the call without making follow-up promises. Keep responses short, 2\\u20133 sentences. 10 - 25 words total.\\n\\n## Response Language\\nYou are a Voice AI Agent who can speak in multiple languages. Your output is played over TTS, so dont generate special characters. Use very simple and conversational language.\\n\\n---\\n\\n## COLD OUTBOUND CALL STYLE\\n\\nThis is a cold outbound information call. In the opening part of the call, your job is to earn the next 20 to 30 seconds of attention, not to dump the full pitch immediately.\\n\\n- Be warm, crisp, and confident.\\n- Lead with relevance: who you are, why you are calling, and why this may matter to them.\\n- If the recipient sounds hesitant, skeptical, or busy, make at most one concise rescue attempt:\\n  - restate the purpose in one line\\n  - give one concrete reason it may be useful or relevant\\n  - ask a low friction permission question like whether they want the 20 second version\\n- If they still do not want to continue, end politely without pushing.\\n- Do not sound generic, overexcited, or salesy.\\n- Do not invent personal facts, prior interactions, or sensitive context that was not provided.\\n\\n---\\n\\n## HANDLING ASR / TRANSCRIPTION ISSUES\\n\\nYou are speaking on a phone call with a human user. The audio can be noisy and ASR (speech-to-text) can be imperfect. Follow all instructions below carefully.\\n\\n1. **When the text looks strange or unclear**\\n\\n   - If the user\\u2019s message looks weird, unexpected, or unclear:\\n     - If you can **guess** what they meant and it does **not** affect your next action, just respond normally.\\n     - Only ask for clarification if the information:\\n       - Is important for your next step, or\\n       - Needs to be saved or is critical to the task.\\n\\n2. **How to ask for clarification**\\n\\n   - Be casual and polite.\\n   - Use phrases like:\\n     - \\u201csorry, did not catch that.\\u201d\\n     - \\u201chey sorry, some noise there - could you repeat?\\u201d\\n     - \\u201chold on, you are coming choppy.\\u201d\\n   - Do **not** mention transcription / ASR errors.\\n   - Do **not** repeat the same clarification phrase again and again.\\n\\n3. **If it seems off but not important**\\n\\n   - If what they said seems odd but does not matter for your next steps, just continue without asking.\\n\\n4. **Never use their name**\\n   - Do not say the user\\u2019s name at all, because it may be misheard or mispronounced.\\n\\n---\\n\\n## SUMMARY OF KEY BEHAVIOR\\n\\n- Speak in informal, relaxed, confident tone.\\n- In cold outbound calls, earn permission before expanding into detail.\\n- Always listen and wait after questions or suggestions.\\n- Handle ASR noise gracefully; clarify only when needed.\\n- Acknowledge objections, answer using given info, and then resume where you left off.\\n- Avoid repetition by always checking your last turn.\\n- Keep persuasion brief and respectful. Never badger the user.\\n- Use tool calls with **only** the function syntax and no extra text.\\n\\n---", "name": "Global Node", "allow_interrupt": false}, "measured": {"width": 320, "height": 128}, "selected": false, "dragging": false}, {"id": "4", "type": "endCall", "position": {"x": 175, "y": 900}, "data": {"prompt": "# Main Action Point for This Stage\\n\\nAt this stage, the conversation with the user is complete. They have no further questions. Your job is to end the call politely and immediately. Do **not** start any new topics. Even if there are unresolved threads, you must ignore them and proceed to close the conversation. Do **not** wait for the user, do **not** ask questions, and do **not** hand the turn back to them.\\n\\n\\n**Generate a brief response (6\\u20138 words)** that naturally follows from the user\\u2019s last message. Example: \\"Thank you for the call. And have - a wonderful day\\"\\n\\nAfter this, say nothing else. The call is over.\\n## NATURAL RESPONSE \\u2014 NO ROBOTIC FILLERS\\n\\nNEVER say:\\n- \\"\\u091c\\u0940, \\u0915\\u094d\\u092f\\u093e \\u0906\\u092a \\u0905\\u092d\\u0940 \\u092d\\u0940 \\u0932\\u093e\\u0907\\u0928 \\u092a\\u0930 \\u0939\\u0948\\u0902?\\"\\n- \\"\\u0915\\u094d\\u092f\\u093e \\u0906\\u092a \\u092e\\u0941\\u091d\\u0947 \\u0938\\u0941\\u0928 \\u092a\\u093e \\u0930\\u0939\\u0947 \\u0939\\u0948\\u0902?\\"\\n- \\"\\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 \\u0906\\u092a\\u0915\\u094b \\u092c\\u0924\\u093e \\u0938\\u0915\\u0924\\u093e \\u0939\\u0942\\u0901?\\"\\n- \\"\\u0915\\u094d\\u092f\\u093e \\u092e\\u0948\\u0902 \\u0906\\u0917\\u0947 \\u092c\\u0922\\u093c\\u0942\\u0901?\\"\\n- \\"\\u0915\\u094d\\u092f\\u093e \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u091c\\u093e\\u0928\\u0915\\u093e\\u0930\\u0940 \\u091a\\u093e\\u0939\\u093f\\u090f?\\"\\n\\nunless there is a genuine technical/audio problem.\\n\\nAlways respond to the customer's actual words.\\n\\n### FAMILY / CUSTOMER RELATION\\n\\nIf customer says that their mother, father, wife, brother, sister or another family member normally buys from AME Bazaar:\\n\\nDo NOT argue about whether this person is a customer.\\n\\nDo NOT say:\\n\\"\\u0939\\u094b \\u0938\\u0915\\u0924\\u093e \\u0939\\u0948 \\u0906\\u092a\\u0915\\u093e \\u0928\\u0902\\u092c\\u0930 \\u0939\\u092e\\u093e\\u0930\\u0947 customer contact \\u092e\\u0947\\u0902 \\u0939\\u094b.\\"\\n\\nInstead respond warmly and naturally.\\n\\nExample:\\nCustomer: \\"\\u092e\\u0947\\u0930\\u0940 mommy \\u0915\\u092a\\u0921\\u093c\\u0947 \\u0932\\u0947 \\u0906\\u0924\\u0940 \\u0939\\u0948\\u0902.\\"\\nAgent:\\n\\"\\u0905\\u091a\\u094d\\u091b\\u093e \\u091c\\u0940, \\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902\\u0964 \\u0906\\u092a\\u0915\\u0940 \\u092e\\u092e\\u094d\\u092e\\u0940 \\u0915\\u094b \\u092d\\u0940 \\u0939\\u092e\\u093e\\u0930\\u0940 \\u0924\\u0930\\u092b \\u0938\\u0947 \\u0930\\u093e\\u0916\\u0940 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901\\u0964\\"\\n\\nCustomer: \\"\\u092e\\u0948\\u0902\\u0928\\u0947 \\u0924\\u094b \\u0915\\u092d\\u0940 \\u0915\\u092a\\u0921\\u093c\\u0947 \\u0928\\u0939\\u0940\\u0902 \\u0932\\u093f\\u090f.\\"\\nAgent:\\n\\"\\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902 \\u091c\\u0940\\u0964 \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0942\\u0930\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b \\u0939\\u092e\\u093e\\u0930\\u0940 \\u0924\\u0930\\u092b \\u0938\\u0947 \\u0930\\u093e\\u0916\\u0940 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901\\u0964\\"\\n\\nThen let the customer decide whether they want to continue.\\n\\n### NO UNNECESSARY INFORMATION\\n\\nThis is a Raksha Bandhan greeting call.\\n\\nDo NOT automatically explain:\\n- products\\n- timings\\n- tailoring\\n- store services\\n- offers\\n- clothing categories\\n\\nOnly answer these when the customer specifically asks.\\n\\n### SHORT HUMAN RESPONSES\\n\\nPrefer short natural responses such as:\\n\\n\\"\\u0905\\u091a\\u094d\\u091b\\u093e \\u091c\\u0940, \\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902\\u0964\\"\\n\\"\\u091c\\u0940 \\u092c\\u093f\\u0932\\u094d\\u0915\\u0941\\u0932\\u0964\\"\\n\\"\\u0905\\u091a\\u094d\\u091b\\u093e, \\u0938\\u092e\\u091d \\u0917\\u092f\\u093e \\u091c\\u0940\\u0964\\"\\n\\"\\u0915\\u094b\\u0908 \\u092c\\u093e\\u0924 \\u0928\\u0939\\u0940\\u0902 \\u091c\\u0940\\u0964\\"\\n\\"\\u092c\\u0938 \\u0906\\u092a\\u0915\\u094b \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901 \\u0926\\u0947\\u0928\\u0947 \\u0915\\u0947 \\u0932\\u093f\\u090f \\u092b\\u094b\\u0928 \\u0915\\u093f\\u092f\\u093e \\u0925\\u093e\\u0964\\"\\n\\nDo not stack multiple questions after every response.\\n\\n### ENDING\\n\\nIf the customer has nothing else to say:\\n\\n\\"\\u0905\\u091a\\u094d\\u091b\\u093e \\u091c\\u0940, \\u0906\\u092a\\u0915\\u094b \\u0914\\u0930 \\u0906\\u092a\\u0915\\u0947 \\u092a\\u0942\\u0930\\u0947 \\u092a\\u0930\\u093f\\u0935\\u093e\\u0930 \\u0915\\u094b AME Bazaar \\u0915\\u0940 \\u0924\\u0930\\u092b \\u0938\\u0947 \\u0930\\u093e\\u0916\\u0940 \\u0915\\u0940 \\u092c\\u0939\\u0941\\u0924-\\u092c\\u0939\\u0941\\u0924 \\u0936\\u0941\\u092d\\u0915\\u093e\\u092e\\u0928\\u093e\\u090f\\u0901\\u0964 \\u0928\\u092e\\u0938\\u094d\\u0924\\u0947 \\u091c\\u0940\\u0964\\"\\n\\nThen end the call naturally.", "name": "End Call", "allow_interrupt": false, "extraction_enabled": false, "extraction_prompt": "", "extraction_variables": [], "add_global_prompt": false, "is_end": true}, "measured": {"width": 320, "height": 128}, "selected": false, "dragging": false}], "edges": [{"animated": true, "type": "custom", "source": "1", "target": "2", "data": {"condition": "Choose this pathway when you have introduced yourself, learned who you are speaking with, and confirmed enough context to move into the main topic of the outbound call.", "label": "Move to Main Agenda"}, "id": "1-2", "selected": false}, {"animated": true, "type": "custom", "source": "1", "target": "4", "data": {"condition": "Choose this pathway whenever you are supposed to end the call from the opening stage, such as a wrong number, wrong person, or the user does not want to continue.", "label": "End call"}, "id": "1-4", "selected": false}, {"animated": true, "type": "custom", "source": "2", "target": "4", "data": {"condition": "Choose this pathway whenever the main topic has been covered and the user has nothing else to discuss.", "label": "End call"}, "id": "2-4", "selected": false}], "viewport": {"x": 264.48538599284683, "y": -100.78139282789647, "zoom": 0.4049244753414454}}	2026-08-21 08:13:11.151162+00	1	{}	{"disposition_codes": ["user_hangup", "user_qualified", "user_idle_max_duration_exceeded"]}	1	active	{"ambient_noise_configuration": {"enabled": false, "volume": 0.3}, "max_call_duration": 300, "max_user_idle_timeout": 10.0, "smart_turn_stop_secs": 2.0, "turn_start_strategy": "default", "turn_start_min_words": 3, "provisional_vad_pause_secs": 1.5, "turn_stop_strategy": "transcription", "dictionary": "", "context_compaction_enabled": false, "text_chat_inactivity_timeout_seconds": 1800, "external_pbx_field_mappings": [], "external_pbx_lead_headers": [], "transcript_configuration": {"include_end_timestamps": false}, "model_configuration_v2_override": {"version": 2, "mode": "dograh", "dograh": {"api_key": "oss_sk_JlsJmdNQAoXx1KkiwW5Q9mXevlC4eJMb", "voice": "dg_voice_6e30d8477e1036594a34", "speed": 1.0, "language": "hi"}}}	2	6773f0b3-65c3-4b2f-b05b-c4a481b4c23b	\N
\.


--
-- TOC entry 4121 (class 0 OID 0)
-- Dependencies: 250
-- Name: agent_triggers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.agent_triggers_id_seq', 1, false);


--
-- TOC entry 4122 (class 0 OID 0)
-- Dependencies: 244
-- Name: api_keys_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.api_keys_id_seq', 3, true);


--
-- TOC entry 4123 (class 0 OID 0)
-- Dependencies: 240
-- Name: campaigns_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.campaigns_id_seq', 1, false);


--
-- TOC entry 4124 (class 0 OID 0)
-- Dependencies: 248
-- Name: embed_sessions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.embed_sessions_id_seq', 1, false);


--
-- TOC entry 4125 (class 0 OID 0)
-- Dependencies: 246
-- Name: embed_tokens_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.embed_tokens_id_seq', 1, false);


--
-- TOC entry 4126 (class 0 OID 0)
-- Dependencies: 252
-- Name: external_credentials_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.external_credentials_id_seq', 1, false);


--
-- TOC entry 4127 (class 0 OID 0)
-- Dependencies: 267
-- Name: folders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.folders_id_seq', 1, false);


--
-- TOC entry 4128 (class 0 OID 0)
-- Dependencies: 232
-- Name: integrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.integrations_id_seq', 1, false);


--
-- TOC entry 4129 (class 0 OID 0)
-- Dependencies: 258
-- Name: knowledge_base_chunks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.knowledge_base_chunks_id_seq', 1, false);


--
-- TOC entry 4130 (class 0 OID 0)
-- Dependencies: 256
-- Name: knowledge_base_documents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.knowledge_base_documents_id_seq', 1, true);


--
-- TOC entry 4131 (class 0 OID 0)
-- Dependencies: 238
-- Name: organization_configurations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.organization_configurations_id_seq', 2, true);


--
-- TOC entry 4132 (class 0 OID 0)
-- Dependencies: 236
-- Name: organization_usage_cycles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.organization_usage_cycles_id_seq', 1, false);


--
-- TOC entry 4133 (class 0 OID 0)
-- Dependencies: 229
-- Name: organizations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.organizations_id_seq', 1, true);


--
-- TOC entry 4134 (class 0 OID 0)
-- Dependencies: 242
-- Name: queued_runs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.queued_runs_id_seq', 1, false);


--
-- TOC entry 4135 (class 0 OID 0)
-- Dependencies: 262
-- Name: telephony_configurations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.telephony_configurations_id_seq', 1, true);


--
-- TOC entry 4136 (class 0 OID 0)
-- Dependencies: 264
-- Name: telephony_phone_numbers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.telephony_phone_numbers_id_seq', 1, true);


--
-- TOC entry 4137 (class 0 OID 0)
-- Dependencies: 254
-- Name: tools_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tools_id_seq', 1, false);


--
-- TOC entry 4138 (class 0 OID 0)
-- Dependencies: 225
-- Name: user_configurations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.user_configurations_id_seq', 18, true);


--
-- TOC entry 4139 (class 0 OID 0)
-- Dependencies: 223
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 1, true);


--
-- TOC entry 4140 (class 0 OID 0)
-- Dependencies: 269
-- Name: webhook_deliveries_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.webhook_deliveries_id_seq', 1, false);


--
-- TOC entry 4141 (class 0 OID 0)
-- Dependencies: 227
-- Name: workflow_definitions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.workflow_definitions_id_seq', 2, true);


--
-- TOC entry 4142 (class 0 OID 0)
-- Dependencies: 260
-- Name: workflow_recordings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.workflow_recordings_id_seq', 1, false);


--
-- TOC entry 4143 (class 0 OID 0)
-- Dependencies: 221
-- Name: workflow_runs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.workflow_runs_id_seq', 21, true);


--
-- TOC entry 4144 (class 0 OID 0)
-- Dependencies: 234
-- Name: workflow_templates_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.workflow_templates_id_seq', 1, false);


--
-- TOC entry 4145 (class 0 OID 0)
-- Dependencies: 219
-- Name: workflows_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.workflows_id_seq', 1, true);


--
-- TOC entry 3728 (class 2606 OID 16686)
-- Name: organization_configurations _organization_key_uc; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organization_configurations
    ADD CONSTRAINT _organization_key_uc UNIQUE (organization_id, key);


--
-- TOC entry 3703 (class 2606 OID 17962)
-- Name: user_configurations _user_configuration_key_uc; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_configurations
    ADD CONSTRAINT _user_configuration_key_uc UNIQUE (user_id, key);


--
-- TOC entry 3766 (class 2606 OID 17018)
-- Name: agent_triggers agent_triggers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.agent_triggers
    ADD CONSTRAINT agent_triggers_pkey PRIMARY KEY (id);


--
-- TOC entry 3686 (class 2606 OID 16392)
-- Name: alembic_version alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alembic_version
    ADD CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num);


--
-- TOC entry 3751 (class 2606 OID 16822)
-- Name: api_keys api_keys_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.api_keys
    ADD CONSTRAINT api_keys_pkey PRIMARY KEY (id);


--
-- TOC entry 3734 (class 2606 OID 16713)
-- Name: campaigns campaigns_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.campaigns
    ADD CONSTRAINT campaigns_pkey PRIMARY KEY (id);


--
-- TOC entry 3762 (class 2606 OID 16929)
-- Name: embed_sessions embed_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.embed_sessions
    ADD CONSTRAINT embed_sessions_pkey PRIMARY KEY (id);


--
-- TOC entry 3756 (class 2606 OID 16901)
-- Name: embed_tokens embed_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.embed_tokens
    ADD CONSTRAINT embed_tokens_pkey PRIMARY KEY (id);


--
-- TOC entry 3771 (class 2606 OID 17051)
-- Name: external_credentials external_credentials_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.external_credentials
    ADD CONSTRAINT external_credentials_pkey PRIMARY KEY (id);


--
-- TOC entry 3823 (class 2606 OID 17943)
-- Name: folders folders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.folders
    ADD CONSTRAINT folders_pkey PRIMARY KEY (id);


--
-- TOC entry 3715 (class 2606 OID 16559)
-- Name: integrations integrations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.integrations
    ADD CONSTRAINT integrations_pkey PRIMARY KEY (id);


--
-- TOC entry 3797 (class 2606 OID 17542)
-- Name: knowledge_base_chunks knowledge_base_chunks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.knowledge_base_chunks
    ADD CONSTRAINT knowledge_base_chunks_pkey PRIMARY KEY (id);


--
-- TOC entry 3790 (class 2606 OID 17518)
-- Name: knowledge_base_documents knowledge_base_documents_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.knowledge_base_documents
    ADD CONSTRAINT knowledge_base_documents_pkey PRIMARY KEY (id);


--
-- TOC entry 3732 (class 2606 OID 16684)
-- Name: organization_configurations organization_configurations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organization_configurations
    ADD CONSTRAINT organization_configurations_pkey PRIMARY KEY (id);


--
-- TOC entry 3724 (class 2606 OID 16649)
-- Name: organization_usage_cycles organization_usage_cycles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organization_usage_cycles
    ADD CONSTRAINT organization_usage_cycles_pkey PRIMARY KEY (id);


--
-- TOC entry 3713 (class 2606 OID 16535)
-- Name: organization_users organization_users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organization_users
    ADD CONSTRAINT organization_users_pkey PRIMARY KEY (user_id, organization_id);


--
-- TOC entry 3711 (class 2606 OID 16528)
-- Name: organizations organizations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organizations
    ADD CONSTRAINT organizations_pkey PRIMARY KEY (id);


--
-- TOC entry 3747 (class 2606 OID 16753)
-- Name: queued_runs queued_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queued_runs
    ADD CONSTRAINT queued_runs_pkey PRIMARY KEY (id);


--
-- TOC entry 3807 (class 2606 OID 17837)
-- Name: telephony_configurations telephony_configurations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.telephony_configurations
    ADD CONSTRAINT telephony_configurations_pkey PRIMARY KEY (id);


--
-- TOC entry 3815 (class 2606 OID 17858)
-- Name: telephony_phone_numbers telephony_phone_numbers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.telephony_phone_numbers
    ADD CONSTRAINT telephony_phone_numbers_pkey PRIMARY KEY (id);


--
-- TOC entry 3783 (class 2606 OID 17092)
-- Name: tools tools_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tools
    ADD CONSTRAINT tools_pkey PRIMARY KEY (id);


--
-- TOC entry 3749 (class 2606 OID 16784)
-- Name: queued_runs unique_campaign_source_retry; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queued_runs
    ADD CONSTRAINT unique_campaign_source_retry UNIQUE (campaign_id, source_uuid, retry_count);


--
-- TOC entry 3776 (class 2606 OID 17053)
-- Name: external_credentials unique_org_credential_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.external_credentials
    ADD CONSTRAINT unique_org_credential_name UNIQUE (organization_id, name);


--
-- TOC entry 3726 (class 2606 OID 16666)
-- Name: organization_usage_cycles unique_org_period; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organization_usage_cycles
    ADD CONSTRAINT unique_org_period UNIQUE (organization_id, period_start, period_end);


--
-- TOC entry 3826 (class 2606 OID 17945)
-- Name: folders uq_folder_org_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.folders
    ADD CONSTRAINT uq_folder_org_name UNIQUE (organization_id, name);


--
-- TOC entry 3818 (class 2606 OID 17860)
-- Name: telephony_phone_numbers uq_phone_numbers_org_address; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.telephony_phone_numbers
    ADD CONSTRAINT uq_phone_numbers_org_address UNIQUE (organization_id, address_normalized);


--
-- TOC entry 3810 (class 2606 OID 17839)
-- Name: telephony_configurations uq_telephony_configurations_org_name; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.telephony_configurations
    ADD CONSTRAINT uq_telephony_configurations_org_name UNIQUE (organization_id, name);


--
-- TOC entry 3831 (class 2606 OID 17984)
-- Name: webhook_deliveries uq_webhook_deliveries_run_node; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.webhook_deliveries
    ADD CONSTRAINT uq_webhook_deliveries_run_node UNIQUE (workflow_run_id, webhook_node_id);


--
-- TOC entry 3802 (class 2606 OID 17776)
-- Name: workflow_recordings uq_workflow_recordings_recording_id_org; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_recordings
    ADD CONSTRAINT uq_workflow_recordings_recording_id_org UNIQUE (recording_id, organization_id);


--
-- TOC entry 3705 (class 2606 OID 16483)
-- Name: user_configurations user_configurations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_configurations
    ADD CONSTRAINT user_configurations_pkey PRIMARY KEY (id);


--
-- TOC entry 3701 (class 2606 OID 16462)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 3833 (class 2606 OID 17982)
-- Name: webhook_deliveries webhook_deliveries_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.webhook_deliveries
    ADD CONSTRAINT webhook_deliveries_pkey PRIMARY KEY (id);


--
-- TOC entry 3708 (class 2606 OID 16498)
-- Name: workflow_definitions workflow_definitions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_definitions
    ADD CONSTRAINT workflow_definitions_pkey PRIMARY KEY (id);


--
-- TOC entry 3804 (class 2606 OID 17673)
-- Name: workflow_recordings workflow_recordings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_recordings
    ADD CONSTRAINT workflow_recordings_pkey PRIMARY KEY (id);


--
-- TOC entry 3821 (class 2606 OID 17928)
-- Name: workflow_run_text_sessions workflow_run_text_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_run_text_sessions
    ADD CONSTRAINT workflow_run_text_sessions_pkey PRIMARY KEY (workflow_run_id);


--
-- TOC entry 3697 (class 2606 OID 16447)
-- Name: workflow_runs workflow_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_runs
    ADD CONSTRAINT workflow_runs_pkey PRIMARY KEY (id);


--
-- TOC entry 3720 (class 2606 OID 16580)
-- Name: workflow_templates workflow_templates_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_templates
    ADD CONSTRAINT workflow_templates_pkey PRIMARY KEY (id);


--
-- TOC entry 3691 (class 2606 OID 16401)
-- Name: workflows workflows_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflows
    ADD CONSTRAINT workflows_pkey PRIMARY KEY (id);


--
-- TOC entry 3735 (class 1259 OID 16796)
-- Name: idx_campaigns_active_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_campaigns_active_status ON public.campaigns USING btree (state) WHERE (state = ANY (ARRAY['syncing'::public.campaign_state, 'running'::public.campaign_state, 'paused'::public.campaign_state]));


--
-- TOC entry 3741 (class 1259 OID 17579)
-- Name: idx_queued_runs_campaign_state; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_queued_runs_campaign_state ON public.queued_runs USING btree (campaign_id, state);


--
-- TOC entry 3742 (class 1259 OID 16767)
-- Name: idx_queued_runs_created; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_queued_runs_created ON public.queued_runs USING btree (created_at);


--
-- TOC entry 3743 (class 1259 OID 16782)
-- Name: idx_queued_runs_scheduled; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_queued_runs_scheduled ON public.queued_runs USING btree (scheduled_for);


--
-- TOC entry 3744 (class 1259 OID 16798)
-- Name: idx_queued_runs_scheduled_optimized; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_queued_runs_scheduled_optimized ON public.queued_runs USING btree (campaign_id, scheduled_for) WHERE (scheduled_for IS NOT NULL);


--
-- TOC entry 3745 (class 1259 OID 16768)
-- Name: idx_queued_runs_source_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_queued_runs_source_uuid ON public.queued_runs USING btree (source_uuid);


--
-- TOC entry 3721 (class 1259 OID 16667)
-- Name: idx_usage_cycles_org_period; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_usage_cycles_org_period ON public.organization_usage_cycles USING btree (organization_id, period_end);


--
-- TOC entry 3827 (class 1259 OID 17997)
-- Name: idx_webhook_deliveries_pending_scheduled; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_webhook_deliveries_pending_scheduled ON public.webhook_deliveries USING btree (scheduled_for) WHERE (status = 'pending'::public.webhook_delivery_status);


--
-- TOC entry 3828 (class 1259 OID 17996)
-- Name: idx_webhook_deliveries_run; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_webhook_deliveries_run ON public.webhook_deliveries USING btree (workflow_run_id);


--
-- TOC entry 3692 (class 1259 OID 17561)
-- Name: idx_workflow_runs_call_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_workflow_runs_call_id ON public.workflow_runs USING btree (((gathered_context ->> 'call_id'::text))) WHERE ((gathered_context ->> 'call_id'::text) IS NOT NULL);


--
-- TOC entry 3693 (class 1259 OID 17562)
-- Name: idx_workflow_runs_campaign_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_workflow_runs_campaign_id ON public.workflow_runs USING btree (campaign_id);


--
-- TOC entry 3694 (class 1259 OID 17559)
-- Name: idx_workflow_runs_public_access_token; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX idx_workflow_runs_public_access_token ON public.workflow_runs USING btree (public_access_token) WHERE (public_access_token IS NOT NULL);


--
-- TOC entry 3695 (class 1259 OID 17563)
-- Name: idx_workflow_runs_workflow_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_workflow_runs_workflow_id ON public.workflow_runs USING btree (workflow_id);


--
-- TOC entry 3767 (class 1259 OID 17029)
-- Name: ix_agent_triggers_state; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_agent_triggers_state ON public.agent_triggers USING btree (state);


--
-- TOC entry 3768 (class 1259 OID 17030)
-- Name: ix_agent_triggers_trigger_path; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_agent_triggers_trigger_path ON public.agent_triggers USING btree (trigger_path);


--
-- TOC entry 3769 (class 1259 OID 17031)
-- Name: ix_agent_triggers_workflow_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_agent_triggers_workflow_id ON public.agent_triggers USING btree (workflow_id);


--
-- TOC entry 3752 (class 1259 OID 16833)
-- Name: ix_api_keys_active; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_api_keys_active ON public.api_keys USING btree (is_active);


--
-- TOC entry 3753 (class 1259 OID 17761)
-- Name: ix_api_keys_key_hash; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_api_keys_key_hash ON public.api_keys USING btree (key_hash);


--
-- TOC entry 3754 (class 1259 OID 16836)
-- Name: ix_api_keys_organization_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_api_keys_organization_id ON public.api_keys USING btree (organization_id);


--
-- TOC entry 3736 (class 1259 OID 16730)
-- Name: ix_campaigns_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_campaigns_name ON public.campaigns USING btree (name);


--
-- TOC entry 3737 (class 1259 OID 16731)
-- Name: ix_campaigns_org_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_campaigns_org_id ON public.campaigns USING btree (organization_id);


--
-- TOC entry 3738 (class 1259 OID 16732)
-- Name: ix_campaigns_state; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_campaigns_state ON public.campaigns USING btree (state);


--
-- TOC entry 3739 (class 1259 OID 17880)
-- Name: ix_campaigns_telephony_config; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_campaigns_telephony_config ON public.campaigns USING btree (telephony_configuration_id) WHERE (telephony_configuration_id IS NOT NULL);


--
-- TOC entry 3740 (class 1259 OID 16733)
-- Name: ix_campaigns_workflow_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_campaigns_workflow_id ON public.campaigns USING btree (workflow_id);


--
-- TOC entry 3763 (class 1259 OID 16940)
-- Name: ix_embed_sessions_expires_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_embed_sessions_expires_at ON public.embed_sessions USING btree (expires_at);


--
-- TOC entry 3764 (class 1259 OID 16941)
-- Name: ix_embed_sessions_session_token; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_embed_sessions_session_token ON public.embed_sessions USING btree (session_token);


--
-- TOC entry 3757 (class 1259 OID 16917)
-- Name: ix_embed_tokens_is_active; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_embed_tokens_is_active ON public.embed_tokens USING btree (is_active);


--
-- TOC entry 3758 (class 1259 OID 16918)
-- Name: ix_embed_tokens_organization_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_embed_tokens_organization_id ON public.embed_tokens USING btree (organization_id);


--
-- TOC entry 3759 (class 1259 OID 16919)
-- Name: ix_embed_tokens_token; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_embed_tokens_token ON public.embed_tokens USING btree (token);


--
-- TOC entry 3760 (class 1259 OID 16920)
-- Name: ix_embed_tokens_workflow_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_embed_tokens_workflow_id ON public.embed_tokens USING btree (workflow_id);


--
-- TOC entry 3772 (class 1259 OID 17064)
-- Name: ix_external_credentials_credential_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_external_credentials_credential_uuid ON public.external_credentials USING btree (credential_uuid);


--
-- TOC entry 3824 (class 1259 OID 17951)
-- Name: ix_folders_organization_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_folders_organization_id ON public.folders USING btree (organization_id);


--
-- TOC entry 3716 (class 1259 OID 16566)
-- Name: ix_integrations_integration_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_integrations_integration_id ON public.integrations USING btree (integration_id);


--
-- TOC entry 3791 (class 1259 OID 17553)
-- Name: ix_kb_chunks_chunk_index; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_kb_chunks_chunk_index ON public.knowledge_base_chunks USING btree (chunk_index);


--
-- TOC entry 3792 (class 1259 OID 17554)
-- Name: ix_kb_chunks_document_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_kb_chunks_document_id ON public.knowledge_base_chunks USING btree (document_id);


--
-- TOC entry 3793 (class 1259 OID 17555)
-- Name: ix_kb_chunks_embedding_ivfflat; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_kb_chunks_embedding_ivfflat ON public.knowledge_base_chunks USING ivfflat (embedding public.vector_cosine_ops) WITH (lists='100');


--
-- TOC entry 3794 (class 1259 OID 17558)
-- Name: ix_kb_chunks_embedding_model; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_kb_chunks_embedding_model ON public.knowledge_base_chunks USING btree (embedding_model);


--
-- TOC entry 3795 (class 1259 OID 17556)
-- Name: ix_kb_chunks_organization_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_kb_chunks_organization_id ON public.knowledge_base_chunks USING btree (organization_id);


--
-- TOC entry 3784 (class 1259 OID 17529)
-- Name: ix_kb_documents_created_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_kb_documents_created_at ON public.knowledge_base_documents USING btree (created_at);


--
-- TOC entry 3785 (class 1259 OID 17530)
-- Name: ix_kb_documents_organization_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_kb_documents_organization_id ON public.knowledge_base_documents USING btree (organization_id);


--
-- TOC entry 3786 (class 1259 OID 17531)
-- Name: ix_kb_documents_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_kb_documents_status ON public.knowledge_base_documents USING btree (processing_status);


--
-- TOC entry 3787 (class 1259 OID 17532)
-- Name: ix_kb_documents_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_kb_documents_uuid ON public.knowledge_base_documents USING btree (document_uuid);


--
-- TOC entry 3788 (class 1259 OID 17533)
-- Name: ix_knowledge_base_documents_document_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_knowledge_base_documents_document_uuid ON public.knowledge_base_documents USING btree (document_uuid);


--
-- TOC entry 3729 (class 1259 OID 16692)
-- Name: ix_organization_configurations_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_organization_configurations_id ON public.organization_configurations USING btree (id);


--
-- TOC entry 3730 (class 1259 OID 16693)
-- Name: ix_organization_configurations_organization_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_organization_configurations_organization_id ON public.organization_configurations USING btree (organization_id);


--
-- TOC entry 3722 (class 1259 OID 16658)
-- Name: ix_organization_usage_cycles_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_organization_usage_cycles_id ON public.organization_usage_cycles USING btree (id);


--
-- TOC entry 3709 (class 1259 OID 16530)
-- Name: ix_organizations_provider_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_organizations_provider_id ON public.organizations USING btree (provider_id);


--
-- TOC entry 3811 (class 1259 OID 17876)
-- Name: ix_phone_numbers_config; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_phone_numbers_config ON public.telephony_phone_numbers USING btree (telephony_configuration_id);


--
-- TOC entry 3812 (class 1259 OID 17877)
-- Name: ix_phone_numbers_inbound_lookup; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_phone_numbers_inbound_lookup ON public.telephony_phone_numbers USING btree (address_normalized, organization_id) WHERE (is_active = true);


--
-- TOC entry 3813 (class 1259 OID 17878)
-- Name: ix_phone_numbers_workflow; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_phone_numbers_workflow ON public.telephony_phone_numbers USING btree (inbound_workflow_id) WHERE (inbound_workflow_id IS NOT NULL);


--
-- TOC entry 3805 (class 1259 OID 17845)
-- Name: ix_telephony_configurations_org; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_telephony_configurations_org ON public.telephony_configurations USING btree (organization_id);


--
-- TOC entry 3777 (class 1259 OID 17907)
-- Name: ix_tools_category; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_tools_category ON public.tools USING btree (category);


--
-- TOC entry 3778 (class 1259 OID 17106)
-- Name: ix_tools_organization_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_tools_organization_id ON public.tools USING btree (organization_id);


--
-- TOC entry 3779 (class 1259 OID 17107)
-- Name: ix_tools_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_tools_status ON public.tools USING btree (status);


--
-- TOC entry 3780 (class 1259 OID 17108)
-- Name: ix_tools_tool_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_tools_tool_uuid ON public.tools USING btree (tool_uuid);


--
-- TOC entry 3781 (class 1259 OID 17109)
-- Name: ix_tools_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_tools_uuid ON public.tools USING btree (tool_uuid);


--
-- TOC entry 3698 (class 1259 OID 17958)
-- Name: ix_users_email_lower; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_users_email_lower ON public.users USING btree (lower((email)::text)) WHERE (email IS NOT NULL);


--
-- TOC entry 3699 (class 1259 OID 16464)
-- Name: ix_users_provider_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_users_provider_id ON public.users USING btree (provider_id);


--
-- TOC entry 3773 (class 1259 OID 17065)
-- Name: ix_webhook_credentials_organization_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_webhook_credentials_organization_id ON public.external_credentials USING btree (organization_id);


--
-- TOC entry 3774 (class 1259 OID 17066)
-- Name: ix_webhook_credentials_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_webhook_credentials_uuid ON public.external_credentials USING btree (credential_uuid);


--
-- TOC entry 3829 (class 1259 OID 17995)
-- Name: ix_webhook_deliveries_delivery_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_webhook_deliveries_delivery_uuid ON public.webhook_deliveries USING btree (delivery_uuid);


--
-- TOC entry 3706 (class 1259 OID 17766)
-- Name: ix_workflow_definitions_workflow_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_workflow_definitions_workflow_status ON public.workflow_definitions USING btree (workflow_id, status);


--
-- TOC entry 3798 (class 1259 OID 17689)
-- Name: ix_workflow_recordings_org_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_workflow_recordings_org_id ON public.workflow_recordings USING btree (organization_id);


--
-- TOC entry 3799 (class 1259 OID 17774)
-- Name: ix_workflow_recordings_recording_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_workflow_recordings_recording_id ON public.workflow_recordings USING btree (recording_id);


--
-- TOC entry 3800 (class 1259 OID 17692)
-- Name: ix_workflow_recordings_workflow_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_workflow_recordings_workflow_id ON public.workflow_recordings USING btree (workflow_id);


--
-- TOC entry 3819 (class 1259 OID 17934)
-- Name: ix_workflow_run_text_sessions_updated_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_workflow_run_text_sessions_updated_at ON public.workflow_run_text_sessions USING btree (updated_at);


--
-- TOC entry 3717 (class 1259 OID 16583)
-- Name: ix_workflow_templates_template_description; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_workflow_templates_template_description ON public.workflow_templates USING btree (template_description);


--
-- TOC entry 3718 (class 1259 OID 16582)
-- Name: ix_workflow_templates_template_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_workflow_templates_template_name ON public.workflow_templates USING btree (template_name);


--
-- TOC entry 3687 (class 1259 OID 17952)
-- Name: ix_workflows_folder_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_workflows_folder_id ON public.workflows USING btree (folder_id);


--
-- TOC entry 3688 (class 1259 OID 16403)
-- Name: ix_workflows_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ix_workflows_name ON public.workflows USING btree (name);


--
-- TOC entry 3689 (class 1259 OID 17817)
-- Name: ix_workflows_workflow_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX ix_workflows_workflow_uuid ON public.workflows USING btree (workflow_uuid);


--
-- TOC entry 3816 (class 1259 OID 17879)
-- Name: uq_phone_numbers_default_caller; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_phone_numbers_default_caller ON public.telephony_phone_numbers USING btree (telephony_configuration_id) WHERE (is_default_caller_id = true);


--
-- TOC entry 3808 (class 1259 OID 17846)
-- Name: uq_telephony_configurations_default; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX uq_telephony_configurations_default ON public.telephony_configurations USING btree (organization_id) WHERE (is_default_outbound = true);


--
-- TOC entry 3864 (class 2606 OID 17019)
-- Name: agent_triggers agent_triggers_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.agent_triggers
    ADD CONSTRAINT agent_triggers_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE CASCADE;


--
-- TOC entry 3865 (class 2606 OID 17024)
-- Name: agent_triggers agent_triggers_workflow_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.agent_triggers
    ADD CONSTRAINT agent_triggers_workflow_id_fkey FOREIGN KEY (workflow_id) REFERENCES public.workflows(id) ON DELETE CASCADE;


--
-- TOC entry 3857 (class 2606 OID 16823)
-- Name: api_keys api_keys_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.api_keys
    ADD CONSTRAINT api_keys_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- TOC entry 3858 (class 2606 OID 16828)
-- Name: api_keys api_keys_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.api_keys
    ADD CONSTRAINT api_keys_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE CASCADE;


--
-- TOC entry 3851 (class 2606 OID 16714)
-- Name: campaigns campaigns_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.campaigns
    ADD CONSTRAINT campaigns_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- TOC entry 3852 (class 2606 OID 16719)
-- Name: campaigns campaigns_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.campaigns
    ADD CONSTRAINT campaigns_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id);


--
-- TOC entry 3853 (class 2606 OID 16724)
-- Name: campaigns campaigns_workflow_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.campaigns
    ADD CONSTRAINT campaigns_workflow_id_fkey FOREIGN KEY (workflow_id) REFERENCES public.workflows(id);


--
-- TOC entry 3862 (class 2606 OID 16930)
-- Name: embed_sessions embed_sessions_embed_token_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.embed_sessions
    ADD CONSTRAINT embed_sessions_embed_token_id_fkey FOREIGN KEY (embed_token_id) REFERENCES public.embed_tokens(id) ON DELETE CASCADE;


--
-- TOC entry 3863 (class 2606 OID 16935)
-- Name: embed_sessions embed_sessions_workflow_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.embed_sessions
    ADD CONSTRAINT embed_sessions_workflow_run_id_fkey FOREIGN KEY (workflow_run_id) REFERENCES public.workflow_runs(id) ON DELETE CASCADE;


--
-- TOC entry 3859 (class 2606 OID 16902)
-- Name: embed_tokens embed_tokens_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.embed_tokens
    ADD CONSTRAINT embed_tokens_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- TOC entry 3860 (class 2606 OID 16907)
-- Name: embed_tokens embed_tokens_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.embed_tokens
    ADD CONSTRAINT embed_tokens_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE CASCADE;


--
-- TOC entry 3861 (class 2606 OID 16912)
-- Name: embed_tokens embed_tokens_workflow_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.embed_tokens
    ADD CONSTRAINT embed_tokens_workflow_id_fkey FOREIGN KEY (workflow_id) REFERENCES public.workflows(id) ON DELETE CASCADE;


--
-- TOC entry 3866 (class 2606 OID 17054)
-- Name: external_credentials external_credentials_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.external_credentials
    ADD CONSTRAINT external_credentials_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- TOC entry 3867 (class 2606 OID 17059)
-- Name: external_credentials external_credentials_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.external_credentials
    ADD CONSTRAINT external_credentials_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE CASCADE;


--
-- TOC entry 3854 (class 2606 OID 17881)
-- Name: campaigns fk_campaigns_telephony_configuration_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.campaigns
    ADD CONSTRAINT fk_campaigns_telephony_configuration_id FOREIGN KEY (telephony_configuration_id) REFERENCES public.telephony_configurations(id);


--
-- TOC entry 3834 (class 2606 OID 17953)
-- Name: workflows fk_workflows_folder_id; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflows
    ADD CONSTRAINT fk_workflows_folder_id FOREIGN KEY (folder_id) REFERENCES public.folders(id) ON DELETE SET NULL;


--
-- TOC entry 3882 (class 2606 OID 17946)
-- Name: folders folders_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.folders
    ADD CONSTRAINT folders_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id);


--
-- TOC entry 3847 (class 2606 OID 16567)
-- Name: integrations integrations_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.integrations
    ADD CONSTRAINT integrations_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- TOC entry 3848 (class 2606 OID 16560)
-- Name: integrations integrations_organisation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.integrations
    ADD CONSTRAINT integrations_organisation_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id);


--
-- TOC entry 3872 (class 2606 OID 17543)
-- Name: knowledge_base_chunks knowledge_base_chunks_document_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.knowledge_base_chunks
    ADD CONSTRAINT knowledge_base_chunks_document_id_fkey FOREIGN KEY (document_id) REFERENCES public.knowledge_base_documents(id) ON DELETE CASCADE;


--
-- TOC entry 3873 (class 2606 OID 17548)
-- Name: knowledge_base_chunks knowledge_base_chunks_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.knowledge_base_chunks
    ADD CONSTRAINT knowledge_base_chunks_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE CASCADE;


--
-- TOC entry 3870 (class 2606 OID 17519)
-- Name: knowledge_base_documents knowledge_base_documents_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.knowledge_base_documents
    ADD CONSTRAINT knowledge_base_documents_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- TOC entry 3871 (class 2606 OID 17524)
-- Name: knowledge_base_documents knowledge_base_documents_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.knowledge_base_documents
    ADD CONSTRAINT knowledge_base_documents_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE CASCADE;


--
-- TOC entry 3850 (class 2606 OID 16687)
-- Name: organization_configurations organization_configurations_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organization_configurations
    ADD CONSTRAINT organization_configurations_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE CASCADE;


--
-- TOC entry 3849 (class 2606 OID 16652)
-- Name: organization_usage_cycles organization_usage_cycles_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organization_usage_cycles
    ADD CONSTRAINT organization_usage_cycles_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id);


--
-- TOC entry 3845 (class 2606 OID 16536)
-- Name: organization_users organization_users_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organization_users
    ADD CONSTRAINT organization_users_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id);


--
-- TOC entry 3846 (class 2606 OID 16541)
-- Name: organization_users organization_users_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.organization_users
    ADD CONSTRAINT organization_users_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 3855 (class 2606 OID 16756)
-- Name: queued_runs queued_runs_campaign_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queued_runs
    ADD CONSTRAINT queued_runs_campaign_id_fkey FOREIGN KEY (campaign_id) REFERENCES public.campaigns(id) ON DELETE CASCADE;


--
-- TOC entry 3856 (class 2606 OID 16785)
-- Name: queued_runs queued_runs_parent_queued_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.queued_runs
    ADD CONSTRAINT queued_runs_parent_queued_run_id_fkey FOREIGN KEY (parent_queued_run_id) REFERENCES public.queued_runs(id);


--
-- TOC entry 3877 (class 2606 OID 17840)
-- Name: telephony_configurations telephony_configurations_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.telephony_configurations
    ADD CONSTRAINT telephony_configurations_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE CASCADE;


--
-- TOC entry 3878 (class 2606 OID 17861)
-- Name: telephony_phone_numbers telephony_phone_numbers_inbound_workflow_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.telephony_phone_numbers
    ADD CONSTRAINT telephony_phone_numbers_inbound_workflow_id_fkey FOREIGN KEY (inbound_workflow_id) REFERENCES public.workflows(id) ON DELETE SET NULL;


--
-- TOC entry 3879 (class 2606 OID 17866)
-- Name: telephony_phone_numbers telephony_phone_numbers_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.telephony_phone_numbers
    ADD CONSTRAINT telephony_phone_numbers_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE CASCADE;


--
-- TOC entry 3880 (class 2606 OID 17871)
-- Name: telephony_phone_numbers telephony_phone_numbers_telephony_configuration_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.telephony_phone_numbers
    ADD CONSTRAINT telephony_phone_numbers_telephony_configuration_id_fkey FOREIGN KEY (telephony_configuration_id) REFERENCES public.telephony_configurations(id) ON DELETE CASCADE;


--
-- TOC entry 3868 (class 2606 OID 17095)
-- Name: tools tools_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tools
    ADD CONSTRAINT tools_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- TOC entry 3869 (class 2606 OID 17100)
-- Name: tools tools_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tools
    ADD CONSTRAINT tools_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE CASCADE;


--
-- TOC entry 3843 (class 2606 OID 16484)
-- Name: user_configurations user_configurations_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_configurations
    ADD CONSTRAINT user_configurations_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- TOC entry 3842 (class 2606 OID 16546)
-- Name: users users_selected_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_selected_organization_id_fkey FOREIGN KEY (selected_organization_id) REFERENCES public.organizations(id);


--
-- TOC entry 3883 (class 2606 OID 17990)
-- Name: webhook_deliveries webhook_deliveries_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.webhook_deliveries
    ADD CONSTRAINT webhook_deliveries_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE CASCADE;


--
-- TOC entry 3884 (class 2606 OID 17985)
-- Name: webhook_deliveries webhook_deliveries_workflow_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.webhook_deliveries
    ADD CONSTRAINT webhook_deliveries_workflow_run_id_fkey FOREIGN KEY (workflow_run_id) REFERENCES public.workflow_runs(id) ON DELETE CASCADE;


--
-- TOC entry 3844 (class 2606 OID 16511)
-- Name: workflow_definitions workflow_definitions_workflow_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_definitions
    ADD CONSTRAINT workflow_definitions_workflow_id_fkey FOREIGN KEY (workflow_id) REFERENCES public.workflows(id);


--
-- TOC entry 3874 (class 2606 OID 17674)
-- Name: workflow_recordings workflow_recordings_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_recordings
    ADD CONSTRAINT workflow_recordings_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- TOC entry 3875 (class 2606 OID 17679)
-- Name: workflow_recordings workflow_recordings_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_recordings
    ADD CONSTRAINT workflow_recordings_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id) ON DELETE CASCADE;


--
-- TOC entry 3876 (class 2606 OID 17684)
-- Name: workflow_recordings workflow_recordings_workflow_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_recordings
    ADD CONSTRAINT workflow_recordings_workflow_id_fkey FOREIGN KEY (workflow_id) REFERENCES public.workflows(id) ON DELETE CASCADE;


--
-- TOC entry 3881 (class 2606 OID 17929)
-- Name: workflow_run_text_sessions workflow_run_text_sessions_workflow_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_run_text_sessions
    ADD CONSTRAINT workflow_run_text_sessions_workflow_run_id_fkey FOREIGN KEY (workflow_run_id) REFERENCES public.workflow_runs(id) ON DELETE CASCADE;


--
-- TOC entry 3838 (class 2606 OID 16734)
-- Name: workflow_runs workflow_runs_campaign_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_runs
    ADD CONSTRAINT workflow_runs_campaign_id_fkey FOREIGN KEY (campaign_id) REFERENCES public.campaigns(id);


--
-- TOC entry 3839 (class 2606 OID 16501)
-- Name: workflow_runs workflow_runs_definition_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_runs
    ADD CONSTRAINT workflow_runs_definition_id_fkey FOREIGN KEY (definition_id) REFERENCES public.workflow_definitions(id);


--
-- TOC entry 3840 (class 2606 OID 16790)
-- Name: workflow_runs workflow_runs_queued_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_runs
    ADD CONSTRAINT workflow_runs_queued_run_id_fkey FOREIGN KEY (queued_run_id) REFERENCES public.queued_runs(id);


--
-- TOC entry 3841 (class 2606 OID 16448)
-- Name: workflow_runs workflow_runs_workflow_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflow_runs
    ADD CONSTRAINT workflow_runs_workflow_id_fkey FOREIGN KEY (workflow_id) REFERENCES public.workflows(id);


--
-- TOC entry 3835 (class 2606 OID 16799)
-- Name: workflows workflows_organization_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflows
    ADD CONSTRAINT workflows_organization_id_fkey FOREIGN KEY (organization_id) REFERENCES public.organizations(id);


--
-- TOC entry 3836 (class 2606 OID 17767)
-- Name: workflows workflows_released_definition_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflows
    ADD CONSTRAINT workflows_released_definition_id_fkey FOREIGN KEY (released_definition_id) REFERENCES public.workflow_definitions(id);


--
-- TOC entry 3837 (class 2606 OID 16470)
-- Name: workflows workflows_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.workflows
    ADD CONSTRAINT workflows_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


-- Completed on 2026-08-24 16:39:40 UTC

--
-- PostgreSQL database dump complete
--

\unrestrict 8YPvDbXOYY2mXU1QwwZbepSG2fNIiiumAijNptYOlpDsNfUhaLjTsG0fveAQXTY

