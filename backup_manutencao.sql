--
-- PostgreSQL database dump
--

\restrict Zs9nR7JoiXGweHwTtuc7KP7kGJPpVVGAPbmhZfnMjM7xxFnnBvHlOH3MjlJt4oY

-- Dumped from database version 19.0
-- Dumped by pg_dump version 19.0

-- Started on 2026-12-12 10:57:24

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
-- TOC entry 908 (class 1247 OID 24584)
-- Name: especialidade_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.especialidade_enum AS ENUM (
    'ELETRICA',
    'MECANICA',
    'AUTOMACAO',
    'HIDRAULICA_PNEUMATICA',
    'GERAL'
);


ALTER TYPE public.especialidade_enum OWNER TO postgres;

--
-- TOC entry 917 (class 1247 OID 24614)
-- Name: estado_ordem_corretiva_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.estado_ordem_corretiva_enum AS ENUM (
    'AGUARDANDO_TECNICO',
    'EM_CURSO',
    'CONCLUIDA'
);


ALTER TYPE public.estado_ordem_corretiva_enum OWNER TO postgres;

--
-- TOC entry 914 (class 1247 OID 24604)
-- Name: estado_ordem_preventiva_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.estado_ordem_preventiva_enum AS ENUM (
    'AGENDADA',
    'EM_CURSO',
    'EM_ATRASO',
    'CONCLUIDA'
);


ALTER TYPE public.estado_ordem_preventiva_enum OWNER TO postgres;

--
-- TOC entry 905 (class 1247 OID 24578)
-- Name: perfil_utilizador_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.perfil_utilizador_enum AS ENUM (
    'GESTOR',
    'TECNICO'
);


ALTER TYPE public.perfil_utilizador_enum OWNER TO postgres;

--
-- TOC entry 911 (class 1247 OID 24596)
-- Name: periodicidade_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.periodicidade_enum AS ENUM (
    'MENSAL',
    'TRIMESTRAL',
    'ANUAL'
);


ALTER TYPE public.periodicidade_enum OWNER TO postgres;

--
-- TOC entry 256 (class 1255 OID 24955)
-- Name: bloquear_alteracao_ordem_concluida(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.bloquear_alteracao_ordem_concluida() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF OLD.somente_leitura = TRUE THEN
        RAISE EXCEPTION 'Ordens de trabalho concluídas são imutáveis e não podem ser alteradas ou eliminadas.';
    END IF;
    RETURN NEW;
END;
$$;


ALTER FUNCTION public.bloquear_alteracao_ordem_concluida() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 253 (class 1259 OID 24907)
-- Name: chat_triagem; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.chat_triagem (
    id integer NOT NULL,
    ordem_corretiva_id integer NOT NULL,
    data_abertura timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ativo boolean DEFAULT true NOT NULL
);


ALTER TABLE public.chat_triagem OWNER TO postgres;

--
-- TOC entry 252 (class 1259 OID 24906)
-- Name: chat_triagem_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.chat_triagem_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.chat_triagem_id_seq OWNER TO postgres;

--
-- TOC entry 5243 (class 0 OID 0)
-- Dependencies: 252
-- Name: chat_triagem_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.chat_triagem_id_seq OWNED BY public.chat_triagem.id;


--
-- TOC entry 236 (class 1259 OID 24705)
-- Name: checklist; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.checklist (
    id integer NOT NULL,
    plano_id integer NOT NULL,
    titulo character varying(150) NOT NULL
);


ALTER TABLE public.checklist OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 24704)
-- Name: checklist_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.checklist_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.checklist_id_seq OWNER TO postgres;

--
-- TOC entry 5244 (class 0 OID 0)
-- Dependencies: 235
-- Name: checklist_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.checklist_id_seq OWNED BY public.checklist.id;


--
-- TOC entry 249 (class 1259 OID 24856)
-- Name: consumo_peca; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.consumo_peca (
    id integer NOT NULL,
    ordem_id integer NOT NULL,
    peca_id integer NOT NULL,
    quantidade_utilizada integer NOT NULL,
    data_registo timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT consumo_peca_quantidade_utilizada_check CHECK ((quantidade_utilizada > 0))
);


ALTER TABLE public.consumo_peca OWNER TO postgres;

--
-- TOC entry 248 (class 1259 OID 24855)
-- Name: consumo_peca_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.consumo_peca_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.consumo_peca_id_seq OWNER TO postgres;

--
-- TOC entry 5245 (class 0 OID 0)
-- Dependencies: 248
-- Name: consumo_peca_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.consumo_peca_id_seq OWNED BY public.consumo_peca.id;


--
-- TOC entry 230 (class 1259 OID 24653)
-- Name: equipamento; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.equipamento (
    id integer NOT NULL,
    codigo character varying(50) NOT NULL,
    nome character varying(150) NOT NULL,
    localizacao character varying(150) NOT NULL,
    dados_tecnicos text,
    ativo boolean DEFAULT true NOT NULL
);


ALTER TABLE public.equipamento OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 24652)
-- Name: equipamento_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.equipamento_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.equipamento_id_seq OWNER TO postgres;

--
-- TOC entry 5246 (class 0 OID 0)
-- Dependencies: 229
-- Name: equipamento_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.equipamento_id_seq OWNED BY public.equipamento.id;


--
-- TOC entry 228 (class 1259 OID 24636)
-- Name: indisponibilidade; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.indisponibilidade (
    id integer NOT NULL,
    tecnico_id integer NOT NULL,
    data_inicio date NOT NULL,
    data_fim date NOT NULL,
    motivo character varying(255),
    CONSTRAINT indisponibilidade_check CHECK ((data_fim >= data_inicio))
);


ALTER TABLE public.indisponibilidade OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 24635)
-- Name: indisponibilidade_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.indisponibilidade_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.indisponibilidade_id_seq OWNER TO postgres;

--
-- TOC entry 5247 (class 0 OID 0)
-- Dependencies: 227
-- Name: indisponibilidade_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.indisponibilidade_id_seq OWNED BY public.indisponibilidade.id;


--
-- TOC entry 238 (class 1259 OID 24722)
-- Name: item_checklist; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.item_checklist (
    id integer NOT NULL,
    checklist_id integer NOT NULL,
    descricao text NOT NULL,
    obrigatorio boolean DEFAULT true NOT NULL
);


ALTER TABLE public.item_checklist OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 24721)
-- Name: item_checklist_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.item_checklist_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.item_checklist_id_seq OWNER TO postgres;

--
-- TOC entry 5248 (class 0 OID 0)
-- Dependencies: 237
-- Name: item_checklist_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.item_checklist_id_seq OWNED BY public.item_checklist.id;


--
-- TOC entry 255 (class 1259 OID 24927)
-- Name: mensagem; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mensagem (
    id integer NOT NULL,
    chat_id integer NOT NULL,
    tecnico_id integer NOT NULL,
    conteudo text NOT NULL,
    data_hora timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.mensagem OWNER TO postgres;

--
-- TOC entry 254 (class 1259 OID 24926)
-- Name: mensagem_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.mensagem_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.mensagem_id_seq OWNER TO postgres;

--
-- TOC entry 5249 (class 0 OID 0)
-- Dependencies: 254
-- Name: mensagem_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.mensagem_id_seq OWNED BY public.mensagem.id;


--
-- TOC entry 251 (class 1259 OID 24880)
-- Name: notificacao; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notificacao (
    id integer NOT NULL,
    ordem_id integer NOT NULL,
    tecnico_id integer NOT NULL,
    mensagem text NOT NULL,
    data_envio timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    ativa boolean DEFAULT true NOT NULL
);


ALTER TABLE public.notificacao OWNER TO postgres;

--
-- TOC entry 250 (class 1259 OID 24879)
-- Name: notificacao_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.notificacao_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.notificacao_id_seq OWNER TO postgres;

--
-- TOC entry 5250 (class 0 OID 0)
-- Dependencies: 250
-- Name: notificacao_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.notificacao_id_seq OWNED BY public.notificacao.id;


--
-- TOC entry 245 (class 1259 OID 24824)
-- Name: ordem_corretiva; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ordem_corretiva (
    ordem_id integer NOT NULL,
    natureza_avaria public.especialidade_enum NOT NULL,
    estado public.estado_ordem_corretiva_enum DEFAULT 'AGUARDANDO_TECNICO'::public.estado_ordem_corretiva_enum NOT NULL,
    causa_avaria text,
    procedimento_resolucao text
);


ALTER TABLE public.ordem_corretiva OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 24780)
-- Name: ordem_preventiva; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ordem_preventiva (
    ordem_id integer NOT NULL,
    plano_id integer NOT NULL,
    data_prevista date NOT NULL,
    estado public.estado_ordem_preventiva_enum DEFAULT 'AGENDADA'::public.estado_ordem_preventiva_enum NOT NULL
);


ALTER TABLE public.ordem_preventiva OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 24763)
-- Name: ordem_tecnico; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ordem_tecnico (
    ordem_id integer NOT NULL,
    tecnico_id integer NOT NULL
);


ALTER TABLE public.ordem_tecnico OWNER TO postgres;

--
-- TOC entry 240 (class 1259 OID 24741)
-- Name: ordem_trabalho; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ordem_trabalho (
    id integer NOT NULL,
    equipamento_id integer NOT NULL,
    data_criacao timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    data_conclusao timestamp without time zone,
    tecnico_responsavel_fecho_id integer,
    somente_leitura boolean DEFAULT false NOT NULL
);


ALTER TABLE public.ordem_trabalho OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 24740)
-- Name: ordem_trabalho_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.ordem_trabalho_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.ordem_trabalho_id_seq OWNER TO postgres;

--
-- TOC entry 5251 (class 0 OID 0)
-- Dependencies: 239
-- Name: ordem_trabalho_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.ordem_trabalho_id_seq OWNED BY public.ordem_trabalho.id;


--
-- TOC entry 247 (class 1259 OID 24841)
-- Name: peca; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.peca (
    id integer NOT NULL,
    codigo character varying(50) NOT NULL,
    designacao character varying(150) NOT NULL,
    quantidade_stock integer DEFAULT 0 NOT NULL,
    CONSTRAINT peca_quantidade_stock_check CHECK ((quantidade_stock >= 0))
);


ALTER TABLE public.peca OWNER TO postgres;

--
-- TOC entry 246 (class 1259 OID 24840)
-- Name: peca_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.peca_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.peca_id_seq OWNER TO postgres;

--
-- TOC entry 5252 (class 0 OID 0)
-- Dependencies: 246
-- Name: peca_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.peca_id_seq OWNED BY public.peca.id;


--
-- TOC entry 234 (class 1259 OID 24689)
-- Name: plano_preventivo; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.plano_preventivo (
    id integer NOT NULL,
    equipamento_id integer NOT NULL,
    periodicidade public.periodicidade_enum NOT NULL,
    especialidade_exigida public.especialidade_enum NOT NULL
);


ALTER TABLE public.plano_preventivo OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 24688)
-- Name: plano_preventivo_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.plano_preventivo_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.plano_preventivo_id_seq OWNER TO postgres;

--
-- TOC entry 5253 (class 0 OID 0)
-- Dependencies: 233
-- Name: plano_preventivo_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.plano_preventivo_id_seq OWNED BY public.plano_preventivo.id;


--
-- TOC entry 232 (class 1259 OID 24670)
-- Name: terminal_maquina; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.terminal_maquina (
    id integer NOT NULL,
    equipamento_id integer NOT NULL,
    identificador_terminal character varying(100) NOT NULL
);


ALTER TABLE public.terminal_maquina OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 24669)
-- Name: terminal_maquina_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.terminal_maquina_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.terminal_maquina_id_seq OWNER TO postgres;

--
-- TOC entry 5254 (class 0 OID 0)
-- Dependencies: 231
-- Name: terminal_maquina_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.terminal_maquina_id_seq OWNED BY public.terminal_maquina.id;


--
-- TOC entry 226 (class 1259 OID 24622)
-- Name: utilizador; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.utilizador (
    id integer NOT NULL,
    nome_utilizador character varying(100) NOT NULL,
    palavra_passe character varying(255) NOT NULL,
    perfil public.perfil_utilizador_enum NOT NULL,
    especialidade public.especialidade_enum NOT NULL
);


ALTER TABLE public.utilizador OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 24621)
-- Name: utilizador_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.utilizador_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.utilizador_id_seq OWNER TO postgres;

--
-- TOC entry 5255 (class 0 OID 0)
-- Dependencies: 225
-- Name: utilizador_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.utilizador_id_seq OWNED BY public.utilizador.id;


--
-- TOC entry 244 (class 1259 OID 24801)
-- Name: validacao_item_checklist; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.validacao_item_checklist (
    id integer NOT NULL,
    ordem_preventiva_id integer NOT NULL,
    item_checklist_id integer NOT NULL,
    verificado boolean DEFAULT false NOT NULL,
    data_validacao timestamp without time zone
);


ALTER TABLE public.validacao_item_checklist OWNER TO postgres;

--
-- TOC entry 243 (class 1259 OID 24800)
-- Name: validacao_item_checklist_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.validacao_item_checklist_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.validacao_item_checklist_id_seq OWNER TO postgres;

--
-- TOC entry 5256 (class 0 OID 0)
-- Dependencies: 243
-- Name: validacao_item_checklist_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.validacao_item_checklist_id_seq OWNED BY public.validacao_item_checklist.id;


--
-- TOC entry 4970 (class 2604 OID 24910)
-- Name: chat_triagem id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_triagem ALTER COLUMN id SET DEFAULT nextval('public.chat_triagem_id_seq'::regclass);


--
-- TOC entry 4953 (class 2604 OID 24708)
-- Name: checklist id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.checklist ALTER COLUMN id SET DEFAULT nextval('public.checklist_id_seq'::regclass);


--
-- TOC entry 4965 (class 2604 OID 24859)
-- Name: consumo_peca id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consumo_peca ALTER COLUMN id SET DEFAULT nextval('public.consumo_peca_id_seq'::regclass);


--
-- TOC entry 4949 (class 2604 OID 24656)
-- Name: equipamento id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.equipamento ALTER COLUMN id SET DEFAULT nextval('public.equipamento_id_seq'::regclass);


--
-- TOC entry 4948 (class 2604 OID 24639)
-- Name: indisponibilidade id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.indisponibilidade ALTER COLUMN id SET DEFAULT nextval('public.indisponibilidade_id_seq'::regclass);


--
-- TOC entry 4954 (class 2604 OID 24725)
-- Name: item_checklist id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_checklist ALTER COLUMN id SET DEFAULT nextval('public.item_checklist_id_seq'::regclass);


--
-- TOC entry 4973 (class 2604 OID 24930)
-- Name: mensagem id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mensagem ALTER COLUMN id SET DEFAULT nextval('public.mensagem_id_seq'::regclass);


--
-- TOC entry 4967 (class 2604 OID 24883)
-- Name: notificacao id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificacao ALTER COLUMN id SET DEFAULT nextval('public.notificacao_id_seq'::regclass);


--
-- TOC entry 4956 (class 2604 OID 24744)
-- Name: ordem_trabalho id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordem_trabalho ALTER COLUMN id SET DEFAULT nextval('public.ordem_trabalho_id_seq'::regclass);


--
-- TOC entry 4963 (class 2604 OID 24844)
-- Name: peca id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.peca ALTER COLUMN id SET DEFAULT nextval('public.peca_id_seq'::regclass);


--
-- TOC entry 4952 (class 2604 OID 24692)
-- Name: plano_preventivo id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.plano_preventivo ALTER COLUMN id SET DEFAULT nextval('public.plano_preventivo_id_seq'::regclass);


--
-- TOC entry 4951 (class 2604 OID 24673)
-- Name: terminal_maquina id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.terminal_maquina ALTER COLUMN id SET DEFAULT nextval('public.terminal_maquina_id_seq'::regclass);


--
-- TOC entry 4947 (class 2604 OID 24625)
-- Name: utilizador id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.utilizador ALTER COLUMN id SET DEFAULT nextval('public.utilizador_id_seq'::regclass);


--
-- TOC entry 4960 (class 2604 OID 24804)
-- Name: validacao_item_checklist id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.validacao_item_checklist ALTER COLUMN id SET DEFAULT nextval('public.validacao_item_checklist_id_seq'::regclass);


--
-- TOC entry 5235 (class 0 OID 24907)
-- Dependencies: 253
-- Data for Name: chat_triagem; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.chat_triagem (id, ordem_corretiva_id, data_abertura, ativo) FROM stdin;
1	2	2026-12-12 10:51:42.384851	f
\.


--
-- TOC entry 5218 (class 0 OID 24705)
-- Dependencies: 236
-- Data for Name: checklist; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.checklist (id, plano_id, titulo) FROM stdin;
1	1	Checklist Mensal - Prensa Hidráulica
\.


--
-- TOC entry 5231 (class 0 OID 24856)
-- Dependencies: 249
-- Data for Name: consumo_peca; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.consumo_peca (id, ordem_id, peca_id, quantidade_utilizada, data_registo) FROM stdin;
1	1	1	2	2026-12-12 10:51:42.384851
\.


--
-- TOC entry 5212 (class 0 OID 24653)
-- Dependencies: 230
-- Data for Name: equipamento; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.equipamento (id, codigo, nome, localizacao, dados_tecnicos, ativo) FROM stdin;
1	PRENSA-01	Prensa Hidráulica 200T	Linha A - Setor 1	Pressão máx: 200 bar; Motor: 15kW	t
2	TORNO-02	Torno CNC XYZ	Linha B - Setor 2	Potência: 22kW; Tensão: 400V	t
\.


--
-- TOC entry 5210 (class 0 OID 24636)
-- Dependencies: 228
-- Data for Name: indisponibilidade; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.indisponibilidade (id, tecnico_id, data_inicio, data_fim, motivo) FROM stdin;
1	3	2026-08-01	2026-08-15	Férias de verão
\.


--
-- TOC entry 5220 (class 0 OID 24722)
-- Dependencies: 238
-- Data for Name: item_checklist; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.item_checklist (id, checklist_id, descricao, obrigatorio) FROM stdin;
1	1	Verificar nível e pressão do óleo hidráulico	t
2	1	Inspecionar correias e rolamentos	t
3	1	Limpeza exterior do painel	f
\.


--
-- TOC entry 5237 (class 0 OID 24927)
-- Dependencies: 255
-- Data for Name: mensagem; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mensagem (id, chat_id, tecnico_id, conteudo, data_hora) FROM stdin;
1	1	2	Vou assumir esta avaria no Torno 02 assim que fechar a inspeção.	2026-12-12 10:51:42.384851
\.


--
-- TOC entry 5233 (class 0 OID 24880)
-- Dependencies: 251
-- Data for Name: notificacao; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.notificacao (id, ordem_id, tecnico_id, mensagem, data_envio, ativa) FROM stdin;
1	1	3	Manutenção preventiva MENSAL agendada para PRENSA-01.	2026-12-12 10:51:42.384851	f
2	2	2	Avaria ELETRICA reportada em TORNO-02.	2026-12-12 10:51:42.384851	f
\.


--
-- TOC entry 5227 (class 0 OID 24824)
-- Dependencies: 245
-- Data for Name: ordem_corretiva; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ordem_corretiva (ordem_id, natureza_avaria, estado, causa_avaria, procedimento_resolucao) FROM stdin;
2	ELETRICA	CONCLUIDA	Fusível principal queimado por pico de tensão	Substituição do fusível de 32A e teste de isolamento
\.


--
-- TOC entry 5224 (class 0 OID 24780)
-- Dependencies: 242
-- Data for Name: ordem_preventiva; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ordem_preventiva (ordem_id, plano_id, data_prevista, estado) FROM stdin;
1	1	2026-12-12	CONCLUIDA
\.


--
-- TOC entry 5223 (class 0 OID 24763)
-- Dependencies: 241
-- Data for Name: ordem_tecnico; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ordem_tecnico (ordem_id, tecnico_id) FROM stdin;
1	3
2	2
\.


--
-- TOC entry 5222 (class 0 OID 24741)
-- Dependencies: 240
-- Data for Name: ordem_trabalho; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ordem_trabalho (id, equipamento_id, data_criacao, data_conclusao, tecnico_responsavel_fecho_id, somente_leitura) FROM stdin;
1	1	2026-12-12 10:51:42.384851	2026-12-12 10:51:42.384851	3	t
2	2	2026-12-12 10:51:42.384851	2026-12-12 10:51:42.384851	2	t
\.


--
-- TOC entry 5229 (class 0 OID 24841)
-- Dependencies: 247
-- Data for Name: peca; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.peca (id, codigo, designacao, quantidade_stock) FROM stdin;
2	FUS-002	Fusível Industrial 32A	5
1	ROL-001	Rolamento SKF 6205	8
\.


--
-- TOC entry 5216 (class 0 OID 24689)
-- Dependencies: 234
-- Data for Name: plano_preventivo; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.plano_preventivo (id, equipamento_id, periodicidade, especialidade_exigida) FROM stdin;
1	1	MENSAL	MECANICA
\.


--
-- TOC entry 5214 (class 0 OID 24670)
-- Dependencies: 232
-- Data for Name: terminal_maquina; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.terminal_maquina (id, equipamento_id, identificador_terminal) FROM stdin;
1	1	TERM-PRENSA-01
\.


--
-- TOC entry 5208 (class 0 OID 24622)
-- Dependencies: 226
-- Data for Name: utilizador; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.utilizador (id, nome_utilizador, palavra_passe, perfil, especialidade) FROM stdin;
1	carlos.gestor	hash_segura_gestor	GESTOR	GERAL
2	ana.eletrica	hash_segura_ana	TECNICO	ELETRICA
3	joao.mecanica	hash_segura_joao	TECNICO	MECANICA
\.


--
-- TOC entry 5226 (class 0 OID 24801)
-- Dependencies: 244
-- Data for Name: validacao_item_checklist; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.validacao_item_checklist (id, ordem_preventiva_id, item_checklist_id, verificado, data_validacao) FROM stdin;
1	1	1	t	2026-12-12 10:51:42.384851
2	1	2	t	2026-12-12 10:51:42.384851
3	1	3	t	2026-12-12 10:51:42.384851
\.


--
-- TOC entry 5257 (class 0 OID 0)
-- Dependencies: 252
-- Name: chat_triagem_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.chat_triagem_id_seq', 1, true);


--
-- TOC entry 5258 (class 0 OID 0)
-- Dependencies: 235
-- Name: checklist_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.checklist_id_seq', 1, true);


--
-- TOC entry 5259 (class 0 OID 0)
-- Dependencies: 248
-- Name: consumo_peca_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.consumo_peca_id_seq', 2, true);


--
-- TOC entry 5260 (class 0 OID 0)
-- Dependencies: 229
-- Name: equipamento_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.equipamento_id_seq', 3, true);


--
-- TOC entry 5261 (class 0 OID 0)
-- Dependencies: 227
-- Name: indisponibilidade_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.indisponibilidade_id_seq', 2, true);


--
-- TOC entry 5262 (class 0 OID 0)
-- Dependencies: 237
-- Name: item_checklist_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.item_checklist_id_seq', 3, true);


--
-- TOC entry 5263 (class 0 OID 0)
-- Dependencies: 254
-- Name: mensagem_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.mensagem_id_seq', 1, true);


--
-- TOC entry 5264 (class 0 OID 0)
-- Dependencies: 250
-- Name: notificacao_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.notificacao_id_seq', 2, true);


--
-- TOC entry 5265 (class 0 OID 0)
-- Dependencies: 239
-- Name: ordem_trabalho_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.ordem_trabalho_id_seq', 3, true);


--
-- TOC entry 5266 (class 0 OID 0)
-- Dependencies: 246
-- Name: peca_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.peca_id_seq', 2, true);


--
-- TOC entry 5267 (class 0 OID 0)
-- Dependencies: 233
-- Name: plano_preventivo_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.plano_preventivo_id_seq', 1, true);


--
-- TOC entry 5268 (class 0 OID 0)
-- Dependencies: 231
-- Name: terminal_maquina_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.terminal_maquina_id_seq', 1, true);


--
-- TOC entry 5269 (class 0 OID 0)
-- Dependencies: 225
-- Name: utilizador_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.utilizador_id_seq', 3, true);


--
-- TOC entry 5270 (class 0 OID 0)
-- Dependencies: 243
-- Name: validacao_item_checklist_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.validacao_item_checklist_id_seq', 3, true);


--
-- TOC entry 5027 (class 2606 OID 24920)
-- Name: chat_triagem chat_triagem_ordem_corretiva_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_triagem
    ADD CONSTRAINT chat_triagem_ordem_corretiva_id_key UNIQUE (ordem_corretiva_id);


--
-- TOC entry 5029 (class 2606 OID 24918)
-- Name: chat_triagem chat_triagem_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_triagem
    ADD CONSTRAINT chat_triagem_pkey PRIMARY KEY (id);


--
-- TOC entry 4997 (class 2606 OID 24713)
-- Name: checklist checklist_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.checklist
    ADD CONSTRAINT checklist_pkey PRIMARY KEY (id);


--
-- TOC entry 4999 (class 2606 OID 24715)
-- Name: checklist checklist_plano_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.checklist
    ADD CONSTRAINT checklist_plano_id_key UNIQUE (plano_id);


--
-- TOC entry 5023 (class 2606 OID 24868)
-- Name: consumo_peca consumo_peca_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consumo_peca
    ADD CONSTRAINT consumo_peca_pkey PRIMARY KEY (id);


--
-- TOC entry 4985 (class 2606 OID 24668)
-- Name: equipamento equipamento_codigo_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.equipamento
    ADD CONSTRAINT equipamento_codigo_key UNIQUE (codigo);


--
-- TOC entry 4987 (class 2606 OID 24666)
-- Name: equipamento equipamento_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.equipamento
    ADD CONSTRAINT equipamento_pkey PRIMARY KEY (id);


--
-- TOC entry 4983 (class 2606 OID 24646)
-- Name: indisponibilidade indisponibilidade_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.indisponibilidade
    ADD CONSTRAINT indisponibilidade_pkey PRIMARY KEY (id);


--
-- TOC entry 5001 (class 2606 OID 24734)
-- Name: item_checklist item_checklist_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_checklist
    ADD CONSTRAINT item_checklist_pkey PRIMARY KEY (id);


--
-- TOC entry 5031 (class 2606 OID 24940)
-- Name: mensagem mensagem_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mensagem
    ADD CONSTRAINT mensagem_pkey PRIMARY KEY (id);


--
-- TOC entry 5025 (class 2606 OID 24895)
-- Name: notificacao notificacao_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificacao
    ADD CONSTRAINT notificacao_pkey PRIMARY KEY (id);


--
-- TOC entry 5017 (class 2606 OID 24834)
-- Name: ordem_corretiva ordem_corretiva_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordem_corretiva
    ADD CONSTRAINT ordem_corretiva_pkey PRIMARY KEY (ordem_id);


--
-- TOC entry 5010 (class 2606 OID 24789)
-- Name: ordem_preventiva ordem_preventiva_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordem_preventiva
    ADD CONSTRAINT ordem_preventiva_pkey PRIMARY KEY (ordem_id);


--
-- TOC entry 5006 (class 2606 OID 24769)
-- Name: ordem_tecnico ordem_tecnico_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordem_tecnico
    ADD CONSTRAINT ordem_tecnico_pkey PRIMARY KEY (ordem_id, tecnico_id);


--
-- TOC entry 5004 (class 2606 OID 24752)
-- Name: ordem_trabalho ordem_trabalho_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordem_trabalho
    ADD CONSTRAINT ordem_trabalho_pkey PRIMARY KEY (id);


--
-- TOC entry 5019 (class 2606 OID 24854)
-- Name: peca peca_codigo_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.peca
    ADD CONSTRAINT peca_codigo_key UNIQUE (codigo);


--
-- TOC entry 5021 (class 2606 OID 24852)
-- Name: peca peca_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.peca
    ADD CONSTRAINT peca_pkey PRIMARY KEY (id);


--
-- TOC entry 4995 (class 2606 OID 24698)
-- Name: plano_preventivo plano_preventivo_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.plano_preventivo
    ADD CONSTRAINT plano_preventivo_pkey PRIMARY KEY (id);


--
-- TOC entry 4989 (class 2606 OID 24680)
-- Name: terminal_maquina terminal_maquina_equipamento_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.terminal_maquina
    ADD CONSTRAINT terminal_maquina_equipamento_id_key UNIQUE (equipamento_id);


--
-- TOC entry 4991 (class 2606 OID 24682)
-- Name: terminal_maquina terminal_maquina_identificador_terminal_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.terminal_maquina
    ADD CONSTRAINT terminal_maquina_identificador_terminal_key UNIQUE (identificador_terminal);


--
-- TOC entry 4993 (class 2606 OID 24678)
-- Name: terminal_maquina terminal_maquina_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.terminal_maquina
    ADD CONSTRAINT terminal_maquina_pkey PRIMARY KEY (id);


--
-- TOC entry 4979 (class 2606 OID 24634)
-- Name: utilizador utilizador_nome_utilizador_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.utilizador
    ADD CONSTRAINT utilizador_nome_utilizador_key UNIQUE (nome_utilizador);


--
-- TOC entry 4981 (class 2606 OID 24632)
-- Name: utilizador utilizador_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.utilizador
    ADD CONSTRAINT utilizador_pkey PRIMARY KEY (id);


--
-- TOC entry 5012 (class 2606 OID 24813)
-- Name: validacao_item_checklist validacao_item_checklist_ordem_preventiva_id_item_checklist_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.validacao_item_checklist
    ADD CONSTRAINT validacao_item_checklist_ordem_preventiva_id_item_checklist_key UNIQUE (ordem_preventiva_id, item_checklist_id);


--
-- TOC entry 5014 (class 2606 OID 24811)
-- Name: validacao_item_checklist validacao_item_checklist_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.validacao_item_checklist
    ADD CONSTRAINT validacao_item_checklist_pkey PRIMARY KEY (id);


--
-- TOC entry 5015 (class 1259 OID 24954)
-- Name: idx_corretiva_estado; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_corretiva_estado ON public.ordem_corretiva USING btree (estado);


--
-- TOC entry 5002 (class 1259 OID 24951)
-- Name: idx_ordem_equipamento; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_ordem_equipamento ON public.ordem_trabalho USING btree (equipamento_id);


--
-- TOC entry 5007 (class 1259 OID 24952)
-- Name: idx_preventiva_data; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_preventiva_data ON public.ordem_preventiva USING btree (data_prevista);


--
-- TOC entry 5008 (class 1259 OID 24953)
-- Name: idx_preventiva_estado; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_preventiva_estado ON public.ordem_preventiva USING btree (estado);


--
-- TOC entry 5053 (class 2620 OID 24956)
-- Name: ordem_trabalho trg_ordem_imutavel; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_ordem_imutavel BEFORE DELETE OR UPDATE ON public.ordem_trabalho FOR EACH ROW EXECUTE FUNCTION public.bloquear_alteracao_ordem_concluida();


--
-- TOC entry 5050 (class 2606 OID 24921)
-- Name: chat_triagem chat_triagem_ordem_corretiva_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.chat_triagem
    ADD CONSTRAINT chat_triagem_ordem_corretiva_id_fkey FOREIGN KEY (ordem_corretiva_id) REFERENCES public.ordem_corretiva(ordem_id) ON DELETE CASCADE;


--
-- TOC entry 5035 (class 2606 OID 24716)
-- Name: checklist checklist_plano_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.checklist
    ADD CONSTRAINT checklist_plano_id_fkey FOREIGN KEY (plano_id) REFERENCES public.plano_preventivo(id) ON DELETE CASCADE;


--
-- TOC entry 5046 (class 2606 OID 24869)
-- Name: consumo_peca consumo_peca_ordem_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consumo_peca
    ADD CONSTRAINT consumo_peca_ordem_id_fkey FOREIGN KEY (ordem_id) REFERENCES public.ordem_trabalho(id) ON DELETE RESTRICT;


--
-- TOC entry 5047 (class 2606 OID 24874)
-- Name: consumo_peca consumo_peca_peca_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consumo_peca
    ADD CONSTRAINT consumo_peca_peca_id_fkey FOREIGN KEY (peca_id) REFERENCES public.peca(id) ON DELETE RESTRICT;


--
-- TOC entry 5032 (class 2606 OID 24647)
-- Name: indisponibilidade indisponibilidade_tecnico_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.indisponibilidade
    ADD CONSTRAINT indisponibilidade_tecnico_id_fkey FOREIGN KEY (tecnico_id) REFERENCES public.utilizador(id) ON DELETE CASCADE;


--
-- TOC entry 5036 (class 2606 OID 24735)
-- Name: item_checklist item_checklist_checklist_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_checklist
    ADD CONSTRAINT item_checklist_checklist_id_fkey FOREIGN KEY (checklist_id) REFERENCES public.checklist(id) ON DELETE CASCADE;


--
-- TOC entry 5051 (class 2606 OID 24941)
-- Name: mensagem mensagem_chat_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mensagem
    ADD CONSTRAINT mensagem_chat_id_fkey FOREIGN KEY (chat_id) REFERENCES public.chat_triagem(id) ON DELETE CASCADE;


--
-- TOC entry 5052 (class 2606 OID 24946)
-- Name: mensagem mensagem_tecnico_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mensagem
    ADD CONSTRAINT mensagem_tecnico_id_fkey FOREIGN KEY (tecnico_id) REFERENCES public.utilizador(id) ON DELETE RESTRICT;


--
-- TOC entry 5048 (class 2606 OID 24896)
-- Name: notificacao notificacao_ordem_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificacao
    ADD CONSTRAINT notificacao_ordem_id_fkey FOREIGN KEY (ordem_id) REFERENCES public.ordem_trabalho(id) ON DELETE CASCADE;


--
-- TOC entry 5049 (class 2606 OID 24901)
-- Name: notificacao notificacao_tecnico_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notificacao
    ADD CONSTRAINT notificacao_tecnico_id_fkey FOREIGN KEY (tecnico_id) REFERENCES public.utilizador(id) ON DELETE CASCADE;


--
-- TOC entry 5045 (class 2606 OID 24835)
-- Name: ordem_corretiva ordem_corretiva_ordem_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordem_corretiva
    ADD CONSTRAINT ordem_corretiva_ordem_id_fkey FOREIGN KEY (ordem_id) REFERENCES public.ordem_trabalho(id) ON DELETE CASCADE;


--
-- TOC entry 5041 (class 2606 OID 24790)
-- Name: ordem_preventiva ordem_preventiva_ordem_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordem_preventiva
    ADD CONSTRAINT ordem_preventiva_ordem_id_fkey FOREIGN KEY (ordem_id) REFERENCES public.ordem_trabalho(id) ON DELETE CASCADE;


--
-- TOC entry 5042 (class 2606 OID 24795)
-- Name: ordem_preventiva ordem_preventiva_plano_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordem_preventiva
    ADD CONSTRAINT ordem_preventiva_plano_id_fkey FOREIGN KEY (plano_id) REFERENCES public.plano_preventivo(id) ON DELETE RESTRICT;


--
-- TOC entry 5039 (class 2606 OID 24770)
-- Name: ordem_tecnico ordem_tecnico_ordem_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordem_tecnico
    ADD CONSTRAINT ordem_tecnico_ordem_id_fkey FOREIGN KEY (ordem_id) REFERENCES public.ordem_trabalho(id) ON DELETE CASCADE;


--
-- TOC entry 5040 (class 2606 OID 24775)
-- Name: ordem_tecnico ordem_tecnico_tecnico_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordem_tecnico
    ADD CONSTRAINT ordem_tecnico_tecnico_id_fkey FOREIGN KEY (tecnico_id) REFERENCES public.utilizador(id) ON DELETE RESTRICT;


--
-- TOC entry 5037 (class 2606 OID 24753)
-- Name: ordem_trabalho ordem_trabalho_equipamento_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordem_trabalho
    ADD CONSTRAINT ordem_trabalho_equipamento_id_fkey FOREIGN KEY (equipamento_id) REFERENCES public.equipamento(id) ON DELETE RESTRICT;


--
-- TOC entry 5038 (class 2606 OID 24758)
-- Name: ordem_trabalho ordem_trabalho_tecnico_responsavel_fecho_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ordem_trabalho
    ADD CONSTRAINT ordem_trabalho_tecnico_responsavel_fecho_id_fkey FOREIGN KEY (tecnico_responsavel_fecho_id) REFERENCES public.utilizador(id);


--
-- TOC entry 5034 (class 2606 OID 24699)
-- Name: plano_preventivo plano_preventivo_equipamento_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.plano_preventivo
    ADD CONSTRAINT plano_preventivo_equipamento_id_fkey FOREIGN KEY (equipamento_id) REFERENCES public.equipamento(id) ON DELETE CASCADE;


--
-- TOC entry 5033 (class 2606 OID 24683)
-- Name: terminal_maquina terminal_maquina_equipamento_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.terminal_maquina
    ADD CONSTRAINT terminal_maquina_equipamento_id_fkey FOREIGN KEY (equipamento_id) REFERENCES public.equipamento(id) ON DELETE CASCADE;


--
-- TOC entry 5043 (class 2606 OID 24819)
-- Name: validacao_item_checklist validacao_item_checklist_item_checklist_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.validacao_item_checklist
    ADD CONSTRAINT validacao_item_checklist_item_checklist_id_fkey FOREIGN KEY (item_checklist_id) REFERENCES public.item_checklist(id) ON DELETE RESTRICT;


--
-- TOC entry 5044 (class 2606 OID 24814)
-- Name: validacao_item_checklist validacao_item_checklist_ordem_preventiva_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.validacao_item_checklist
    ADD CONSTRAINT validacao_item_checklist_ordem_preventiva_id_fkey FOREIGN KEY (ordem_preventiva_id) REFERENCES public.ordem_preventiva(ordem_id) ON DELETE CASCADE;


-- Completed on 2026-12-12 10:57:24

--
-- PostgreSQL database dump complete
--

\unrestrict Zs9nR7JoiXGweHwTtuc7KP7kGJPpVVGAPbmhZfnMjM7xxFnnBvHlOH3MjlJt4oY

