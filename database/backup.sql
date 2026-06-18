--
-- PostgreSQL database dump
--

-- Dumped from database version 17.5
-- Dumped by pg_dump version 17.5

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

ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_role_id_fkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_unit_id_fkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_supplier_id_fkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_manufacturer_id_fkey;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_category_id_fkey;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_status_id_fkey;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_pickup_point_id_fkey;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_client_id_fkey;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS order_items_product_id_fkey;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS order_items_order_id_fkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_login_key;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS uq_orders_order_number;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS uq_order_items_order_product;
ALTER TABLE IF EXISTS ONLY public.units DROP CONSTRAINT IF EXISTS units_pkey;
ALTER TABLE IF EXISTS ONLY public.units DROP CONSTRAINT IF EXISTS units_name_key;
ALTER TABLE IF EXISTS ONLY public.suppliers DROP CONSTRAINT IF EXISTS suppliers_pkey;
ALTER TABLE IF EXISTS ONLY public.suppliers DROP CONSTRAINT IF EXISTS suppliers_name_key;
ALTER TABLE IF EXISTS ONLY public.roles DROP CONSTRAINT IF EXISTS roles_pkey;
ALTER TABLE IF EXISTS ONLY public.roles DROP CONSTRAINT IF EXISTS roles_name_key;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_sku_key;
ALTER TABLE IF EXISTS ONLY public.products DROP CONSTRAINT IF EXISTS products_pkey;
ALTER TABLE IF EXISTS ONLY public.product_categories DROP CONSTRAINT IF EXISTS product_categories_pkey;
ALTER TABLE IF EXISTS ONLY public.product_categories DROP CONSTRAINT IF EXISTS product_categories_name_key;
ALTER TABLE IF EXISTS ONLY public.pickup_points DROP CONSTRAINT IF EXISTS pickup_points_point_number_key;
ALTER TABLE IF EXISTS ONLY public.pickup_points DROP CONSTRAINT IF EXISTS pickup_points_pkey;
ALTER TABLE IF EXISTS ONLY public.pickup_points DROP CONSTRAINT IF EXISTS pickup_points_address_key;
ALTER TABLE IF EXISTS ONLY public.orders DROP CONSTRAINT IF EXISTS orders_pkey;
ALTER TABLE IF EXISTS ONLY public.order_statuses DROP CONSTRAINT IF EXISTS order_statuses_pkey;
ALTER TABLE IF EXISTS ONLY public.order_statuses DROP CONSTRAINT IF EXISTS order_statuses_name_key;
ALTER TABLE IF EXISTS ONLY public.order_items DROP CONSTRAINT IF EXISTS order_items_pkey;
ALTER TABLE IF EXISTS ONLY public.manufacturers DROP CONSTRAINT IF EXISTS manufacturers_pkey;
ALTER TABLE IF EXISTS ONLY public.manufacturers DROP CONSTRAINT IF EXISTS manufacturers_name_key;
ALTER TABLE IF EXISTS public.users ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.units ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.suppliers ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.roles ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.products ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.product_categories ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.pickup_points ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.orders ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.order_statuses ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.order_items ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.manufacturers ALTER COLUMN id DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.users_id_seq;
DROP TABLE IF EXISTS public.users;
DROP SEQUENCE IF EXISTS public.units_id_seq;
DROP TABLE IF EXISTS public.units;
DROP SEQUENCE IF EXISTS public.suppliers_id_seq;
DROP TABLE IF EXISTS public.suppliers;
DROP SEQUENCE IF EXISTS public.roles_id_seq;
DROP TABLE IF EXISTS public.roles;
DROP SEQUENCE IF EXISTS public.products_id_seq;
DROP TABLE IF EXISTS public.products;
DROP SEQUENCE IF EXISTS public.product_categories_id_seq;
DROP TABLE IF EXISTS public.product_categories;
DROP SEQUENCE IF EXISTS public.pickup_points_id_seq;
DROP TABLE IF EXISTS public.pickup_points;
DROP SEQUENCE IF EXISTS public.orders_id_seq;
DROP TABLE IF EXISTS public.orders;
DROP SEQUENCE IF EXISTS public.order_statuses_id_seq;
DROP TABLE IF EXISTS public.order_statuses;
DROP SEQUENCE IF EXISTS public.order_items_id_seq;
DROP TABLE IF EXISTS public.order_items;
DROP SEQUENCE IF EXISTS public.manufacturers_id_seq;
DROP TABLE IF EXISTS public.manufacturers;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: manufacturers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.manufacturers (
    id integer NOT NULL,
    name character varying(120) NOT NULL
);


ALTER TABLE public.manufacturers OWNER TO postgres;

--
-- Name: manufacturers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.manufacturers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.manufacturers_id_seq OWNER TO postgres;

--
-- Name: manufacturers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.manufacturers_id_seq OWNED BY public.manufacturers.id;


--
-- Name: order_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_items (
    id integer NOT NULL,
    order_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity integer NOT NULL,
    CONSTRAINT ck_order_items_quantity_positive CHECK ((quantity > 0))
);


ALTER TABLE public.order_items OWNER TO postgres;

--
-- Name: order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_items_id_seq OWNER TO postgres;

--
-- Name: order_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_items_id_seq OWNED BY public.order_items.id;


--
-- Name: order_statuses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.order_statuses (
    id integer NOT NULL,
    name character varying(80) NOT NULL
);


ALTER TABLE public.order_statuses OWNER TO postgres;

--
-- Name: order_statuses_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.order_statuses_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.order_statuses_id_seq OWNER TO postgres;

--
-- Name: order_statuses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.order_statuses_id_seq OWNED BY public.order_statuses.id;


--
-- Name: orders; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.orders (
    id integer NOT NULL,
    order_number character varying(60) NOT NULL,
    status_id integer NOT NULL,
    pickup_point_id integer NOT NULL,
    client_id integer,
    pickup_code character varying(30),
    order_date date NOT NULL,
    delivery_date date
);


ALTER TABLE public.orders OWNER TO postgres;

--
-- Name: orders_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.orders_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.orders_id_seq OWNER TO postgres;

--
-- Name: orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.orders_id_seq OWNED BY public.orders.id;


--
-- Name: pickup_points; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pickup_points (
    id integer NOT NULL,
    point_number integer,
    address character varying(240) NOT NULL
);


ALTER TABLE public.pickup_points OWNER TO postgres;

--
-- Name: pickup_points_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.pickup_points_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pickup_points_id_seq OWNER TO postgres;

--
-- Name: pickup_points_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.pickup_points_id_seq OWNED BY public.pickup_points.id;


--
-- Name: product_categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.product_categories (
    id integer NOT NULL,
    name character varying(120) NOT NULL
);


ALTER TABLE public.product_categories OWNER TO postgres;

--
-- Name: product_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.product_categories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.product_categories_id_seq OWNER TO postgres;

--
-- Name: product_categories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.product_categories_id_seq OWNED BY public.product_categories.id;


--
-- Name: products; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.products (
    id integer NOT NULL,
    sku character varying(60) NOT NULL,
    name character varying(160) NOT NULL,
    category_id integer NOT NULL,
    description text NOT NULL,
    manufacturer_id integer NOT NULL,
    supplier_id integer NOT NULL,
    price numeric(10,2) NOT NULL,
    unit_id integer NOT NULL,
    stock_quantity integer NOT NULL,
    discount_percent numeric(5,2) NOT NULL,
    image_path character varying(260),
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_products_discount_range CHECK (((discount_percent >= (0)::numeric) AND (discount_percent <= (100)::numeric))),
    CONSTRAINT ck_products_price_non_negative CHECK ((price >= (0)::numeric)),
    CONSTRAINT ck_products_stock_non_negative CHECK ((stock_quantity >= 0))
);


ALTER TABLE public.products OWNER TO postgres;

--
-- Name: products_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.products_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.products_id_seq OWNER TO postgres;

--
-- Name: products_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.products_id_seq OWNED BY public.products.id;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.roles (
    id integer NOT NULL,
    name character varying(30) NOT NULL,
    title character varying(80) NOT NULL
);


ALTER TABLE public.roles OWNER TO postgres;

--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.roles_id_seq OWNER TO postgres;

--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.roles_id_seq OWNED BY public.roles.id;


--
-- Name: suppliers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.suppliers (
    id integer NOT NULL,
    name character varying(120) NOT NULL
);


ALTER TABLE public.suppliers OWNER TO postgres;

--
-- Name: suppliers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.suppliers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.suppliers_id_seq OWNER TO postgres;

--
-- Name: suppliers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.suppliers_id_seq OWNED BY public.suppliers.id;


--
-- Name: units; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.units (
    id integer NOT NULL,
    name character varying(40) NOT NULL
);


ALTER TABLE public.units OWNER TO postgres;

--
-- Name: units_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.units_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.units_id_seq OWNER TO postgres;

--
-- Name: units_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.units_id_seq OWNED BY public.units.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id integer NOT NULL,
    login character varying(120) NOT NULL,
    password_hash character varying(128) NOT NULL,
    full_name character varying(160) NOT NULL,
    role_id integer NOT NULL
);


ALTER TABLE public.users OWNER TO postgres;

--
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
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: manufacturers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.manufacturers ALTER COLUMN id SET DEFAULT nextval('public.manufacturers_id_seq'::regclass);


--
-- Name: order_items id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items ALTER COLUMN id SET DEFAULT nextval('public.order_items_id_seq'::regclass);


--
-- Name: order_statuses id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_statuses ALTER COLUMN id SET DEFAULT nextval('public.order_statuses_id_seq'::regclass);


--
-- Name: orders id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders ALTER COLUMN id SET DEFAULT nextval('public.orders_id_seq'::regclass);


--
-- Name: pickup_points id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pickup_points ALTER COLUMN id SET DEFAULT nextval('public.pickup_points_id_seq'::regclass);


--
-- Name: product_categories id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_categories ALTER COLUMN id SET DEFAULT nextval('public.product_categories_id_seq'::regclass);


--
-- Name: products id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products ALTER COLUMN id SET DEFAULT nextval('public.products_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles ALTER COLUMN id SET DEFAULT nextval('public.roles_id_seq'::regclass);


--
-- Name: suppliers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.suppliers ALTER COLUMN id SET DEFAULT nextval('public.suppliers_id_seq'::regclass);


--
-- Name: units id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.units ALTER COLUMN id SET DEFAULT nextval('public.units_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: manufacturers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.manufacturers (id, name) FROM stdin;
1	М500
2	Изостронг
3	Knauf
4	MixMaster
5	ЛСР
6	ВОЛМА
7	Vinylon
8	Павловский завод
9	Weber
10	Hesler
11	Armero
12	Wenzo Roma
13	KILIMGRIN
14	Исток
15	RUIZ
16	Husqvarna
17	Delta
\.


--
-- Data for Name: order_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_items (id, order_id, product_id, quantity) FROM stdin;
1	1	1	2
2	1	2	2
3	2	3	1
4	2	4	1
5	3	5	10
6	3	6	10
7	4	7	5
8	4	8	4
9	5	9	2
10	5	10	2
11	6	11	1
12	6	12	1
13	7	13	10
14	7	14	10
15	8	15	5
16	8	16	4
17	9	17	5
18	9	18	1
21	10	19	5
22	10	20	5
\.


--
-- Data for Name: order_statuses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.order_statuses (id, name) FROM stdin;
1	Новый
2	В работе
3	Готов к выдаче
4	Завершен
5	Отменен
\.


--
-- Data for Name: orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.orders (id, order_number, status_id, pickup_point_id, client_id, pickup_code, order_date, delivery_date) FROM stdin;
1	1	4	1	7	901	2025-02-27	2025-04-20
2	2	4	11	8	902	2024-09-28	2025-04-21
3	3	4	2	9	903	2025-03-21	2025-04-22
4	4	4	11	10	904	2025-02-20	2025-04-23
5	5	4	2	7	905	2025-03-17	2025-04-24
6	6	4	15	8	906	2025-03-01	2025-04-25
7	7	4	3	9	907	2025-02-28	2025-04-26
8	8	1	19	10	908	2025-03-31	2025-04-27
9	9	1	5	9	909	2025-04-02	2025-04-28
10	10	1	19	10	911	2025-04-03	2025-04-29
\.


--
-- Data for Name: pickup_points; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.pickup_points (id, point_number, address) FROM stdin;
1	1	420151, г. Лесной, ул. Вишневая, 32
2	2	125061, г. Лесной, ул. Подгорная, 8
3	3	630370, г. Лесной, ул. Шоссейная, 24
4	4	400562, г. Лесной, ул. Зеленая, 32
5	5	614510, г. Лесной, ул. Маяковского, 47
6	6	410542, г. Лесной, ул. Светлая, 46
7	7	620839, г. Лесной, ул. Цветочная, 8
8	8	443890, г. Лесной, ул. Коммунистическая, 1
9	9	603379, г. Лесной, ул. Спортивная, 46
10	10	603721, г. Лесной, ул. Гоголя, 41
11	11	410172, г. Лесной, ул. Северная, 13
12	12	614611, г. Лесной, ул. Молодежная, 50
13	13	454311, г.Лесной, ул. Новая, 19
14	14	660007, г.Лесной, ул. Октябрьская, 19
15	15	603036, г. Лесной, ул. Садовая, 4
16	16	394060, г.Лесной, ул. Фрунзе, 43
17	17	410661, г. Лесной, ул. Школьная, 50
18	18	625590, г. Лесной, ул. Коммунистическая, 20
19	19	625683, г. Лесной, ул. 8 Марта
20	20	450983, г.Лесной, ул. Комсомольская, 26
21	21	394782, г. Лесной, ул. Чехова, 3
22	22	603002, г. Лесной, ул. Дзержинского, 28
23	23	450558, г. Лесной, ул. Набережная, 30
24	24	344288, г. Лесной, ул. Чехова, 1
25	25	614164, г.Лесной,  ул. Степная, 30
26	26	394242, г. Лесной, ул. Коммунистическая, 43
27	27	660540, г. Лесной, ул. Солнечная, 25
28	28	125837, г. Лесной, ул. Шоссейная, 40
29	29	125703, г. Лесной, ул. Партизанская, 49
30	30	625283, г. Лесной, ул. Победы, 46
31	31	614753, г. Лесной, ул. Полевая, 35
32	32	426030, г. Лесной, ул. Маяковского, 44
33	33	450375, г. Лесной ул. Клубная, 44
34	34	625560, г. Лесной, ул. Некрасова, 12
35	35	630201, г. Лесной, ул. Комсомольская, 17
36	36	190949, г. Лесной, ул. Мичурина, 26
\.


--
-- Data for Name: product_categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.product_categories (id, name) FROM stdin;
1	Общестроительные материалы
2	Стеновые и фасадные материалы
3	Сухие строительные смеси и гидроизоляция
4	Ручной инструмент
5	Защита лица, глаз, головы
\.


--
-- Data for Name: products; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.products (id, sku, name, category_id, description, manufacturer_id, supplier_id, price, unit_id, stock_quantity, discount_percent, image_path, created_at) FROM stdin;
1	PMEZMH	Цемент	1	Цемент Евроцемент М500 Д0 ЦЕМ I 42,5 50 кг	1	1	440.00	1	34	8.00	/static/img/products/PMEZMH.jpg	2026-06-18 21:53:59.929864
2	BPV4MM	Пленка техническая	1	Пленка техническая полиэтиленовая Изостронг 60 мк 3 м рукав 1,5 м, пог.м	2	2	8.00	1	2	8.00	/static/img/products/BPV4MM.jpg	2026-06-18 21:53:59.929864
3	JVL42J	Пленка техническая	1	Пленка техническая полиэтиленовая Изостронг 100 мк 3 м рукав 1,5 м, пог.м	2	2	13.00	1	34	4.00	/static/img/products/JVL42J.jpg	2026-06-18 21:53:59.929864
4	F895RB	Песок строительный	1	Песок строительный 50 кг	3	3	102.00	1	7	6.00	/static/img/products/F895RB.jpg	2026-06-18 21:53:59.929864
5	3XBOTN	Керамзит фракция	1	Керамзит фракция 10-20 мм 0,05 куб.м	4	4	110.00	1	21	5.00	/static/img/products/3XBOTN.jpeg	2026-06-18 21:53:59.929864
6	3L7RCZ	Газобетон	2	Газобетон ЛСР 100х250х625 мм D400	5	5	7400.00	1	20	2.00	/static/img/products/3L7RCZ.jpg	2026-06-18 21:53:59.929864
7	S72AM3	Пазогребневая плита	2	Пазогребневая плита ВОЛМА Гидро 667х500х80 мм полнотелая	6	6	500.00	1	35	5.00	/static/img/products/S72AM3.jpg	2026-06-18 21:53:59.929864
8	2G3280	Угол наружный	2	Угол наружный Vinylon 3050 мм серо-голубой	7	7	795.00	1	20	9.00	/static/img/products/2G3280.jpg	2026-06-18 21:53:59.929864
9	MIO8YV	Кирпич	2	Кирпич рядовой Боровичи полнотелый М150 250х120х65 мм 1NF	6	6	30.00	1	31	9.00	/static/img/products/MIO8YV.jpg	2026-06-18 21:53:59.929864
10	UER2QD	Скоба для пазогребневой плиты	2	Скоба для пазогребневой плиты Knauf С1 120х100 мм	3	3	25.00	1	27	8.00	/static/img/products/UER2QD.jpg	2026-06-18 21:53:59.929864
11	ZR70B4	Кирпич	2	Кирпич рядовой силикатный Павловский завод полнотелый М200 250х120х65 мм 1NF	8	8	16.00	1	0	3.00	\N	2026-06-18 21:53:59.929864
12	LPDDM4	Штукатурка гипсовая	3	Штукатурка гипсовая Knauf Ротбанд 30 кг	3	3	500.00	1	38	6.00	\N	2026-06-18 21:53:59.929864
13	LQ48MW	Штукатурка гипсовая	3	Штукатурка гипсовая Knauf МП-75 машинная 30 кг	9	9	462.00	1	33	6.00	\N	2026-06-18 21:53:59.929864
14	O43COU	Шпаклевка	3	Шпаклевка полимерная Weber.vetonit LR + для сухих помещений белая 20 кг	6	6	750.00	1	16	1.00	\N	2026-06-18 21:53:59.929864
15	M26EXW	Клей для плитки, керамогранита и камня	3	Клей для плитки, керамогранита и камня Крепс Усиленный серый (класс С1) 25 кг	3	3	340.00	1	0	8.00	\N	2026-06-18 21:53:59.929864
16	K0YACK	Смесь цементно-песчаная	3	Смесь цементно-песчаная (ЦПС) 300 по ТУ MixMaster Универсал 25 кг	4	4	160.00	1	19	8.00	\N	2026-06-18 21:53:59.929864
17	ASPXSG	Ровнитель	3	Ровнитель (наливной пол) финишный Weber.vetonit 4100 самовыравнивающийся высокопрочный 20 кг	9	9	711.00	1	20	10.00	\N	2026-06-18 21:53:59.929864
18	ZKQ5FF	Лезвие для ножа	4	Лезвие для ножа Hesler 18 мм прямое (10 шт.)	10	10	65.00	1	6	6.00	\N	2026-06-18 21:53:59.929864
19	4WZEOT	Лезвие для ножа	4	Лезвие для ножа Armero 18 мм прямое (10 шт.)	11	11	110.00	1	17	6.00	\N	2026-06-18 21:53:59.929864
20	4JR1HN	Шпатель	4	Шпатель малярный 100 мм с пластиковой ручкой	10	10	26.00	1	7	6.00	\N	2026-06-18 21:53:59.929864
21	Z3XFSP	Нож строительный	4	Нож строительный Hesler 18 мм с ломающимся лезвием пластиковый корпус	10	10	63.00	1	5	8.00	\N	2026-06-18 21:53:59.929864
22	I6MH89	Валик	4	Валик Wenzo Roma полиакрил 250 мм ворс 18 мм для красок грунтов и антисептиков на водной основе с рукояткой	12	12	326.00	1	3	12.00	\N	2026-06-18 21:53:59.929864
23	83M5ME	Кисть	4	Кисть плоская смешанная щетина 100х12 мм для красок и антисептиков на водной основе	11	11	122.00	1	26	9.00	\N	2026-06-18 21:53:59.929864
24	61PGH3	Очки защитные	5	Очки защитные Delta Plus KILIMANDJARO (KILIMGRIN) открытые с прозрачными линзами	13	13	184.00	1	25	6.00	\N	2026-06-18 21:53:59.929864
25	GN6ICZ	Каска защитная	5	Каска защитная Исток (КАС001О) оранжевая	14	14	154.00	1	8	15.00	\N	2026-06-18 21:53:59.929864
26	Z3LO0U	Очки защитные	5	Очки защитные Delta Plus RUIZ (RUIZ1VI) закрытые с прозрачными линзами	15	15	228.00	1	11	9.00	\N	2026-06-18 21:53:59.929864
27	QHNOKR	Маска защитная	5	Маска защитная Исток (ЩИТ001) ударопрочная и термостойкая	14	14	251.00	1	22	2.00	\N	2026-06-18 21:53:59.929864
28	EQ6RKO	Подшлемник	5	Подшлемник для каски одноразовый	16	16	36.00	1	22	17.00	\N	2026-06-18 21:53:59.929864
29	81F1WG	Каска защитная	5	Каска защитная Delta Plus BASEBALL DIAMOND V UP (DIAM5UPBCFLBS) белая	17	17	1500.00	1	13	2.00	\N	2026-06-18 21:53:59.929864
30	0YGHZ7	Очки защитные	5	Очки защитные Husqvarna Clear (5449638-01) открытые с прозрачными линзами	16	16	700.00	1	36	9.00	\N	2026-06-18 21:53:59.929864
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (id, name, title) FROM stdin;
1	client	Клиент
2	manager	Менеджер
3	admin	Администратор
\.


--
-- Data for Name: suppliers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.suppliers (id, name) FROM stdin;
1	М500
2	Изостронг
3	Knauf
4	MixMaster
5	ЛСР
6	ВОЛМА
7	Vinylon
8	Павловский завод
9	Weber
10	Hesler
11	Armero
12	Wenzo Roma
13	KILIMGRIN
14	Исток
15	RUIZ
16	Husqvarna
17	Delta
\.


--
-- Data for Name: units; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.units (id, name) FROM stdin;
1	шт.
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, login, password_hash, full_name, role_id) FROM stdin;
1	94d5ous@gmail.com	d2820f125d23c3d0fafe06916a704986f3089e5fa0479b4c25161a272f00438a	Ворсин Петр Евгеньевич	3
2	uth4iz@mail.com	38bdbfe589c9f06ae66e0239e387560ec6fd0f1e461bbd920d27acf00673177b	Старикова Елена Павловна	3
3	yzls62@outlook.com	fd08d92fd54f393f46a1fc4ffbfcf83ba802e83683c4d7eafe8b5178c053915e	Одинцов Серафим Артёмович	3
4	1diph5e@tutanota.com	47893730c731bbab53f3e8c59d168ccc3267ddcc79aff8381f587db373c5ab4d	Степанов Михаил Артёмович	2
5	tjde7c@yahoo.com	8ed59a1b6200df2d0961eebadedcd75ff2f2cf193a41e5bcfa5992f4d2d734c1	Ворсин Петр Евгеньевич	2
6	wpmrc3do@tutanota.com	78eb1d08c2fdb9cb0a859a37e0e8604953f47a8819dc829d0efcc6f0699d0af7	Старикова Елена Павловна	2
7	5d4zbu@tutanota.com	af40c4a08e1773a45a62c360eddb28141191c5ece01f7c596a76a12f119b18a5	Михайлюк Анна Вячеславовна	1
8	ptec8ym@yahoo.com	717ee3bd45179a9ce91b03f015b98ba49a209ea704f0fbd8454f3c5e1b6c372d	Ситдикова Елена Анатольевна	1
9	1qz4kw@mail.com	eb7e715f922a40093afa46d1e1522b1ae83bf7bc4a1c1c2775c4f3cd1f8505dd	Никифорова Весения Николаевна	1
10	4np6se@mail.com	28fd0b15dd21c70fb93c7a8869bde5b3ea30b05d9000c8233f961666925697c2	Сазонов Руслан Германович	1
11	client	186474c1f2c2f735a54c2cf82ee8e87f2a5cd30940e280029363fecedfc5328c	Демо Клиент	1
12	manager	866485796cfa8d7c0cf7111640205b83076433547577511d81f8030ae99ecea5	Демо Менеджер	2
13	admin	240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9	Демо Администратор	3
\.


--
-- Name: manufacturers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.manufacturers_id_seq', 17, true);


--
-- Name: order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_items_id_seq', 22, true);


--
-- Name: order_statuses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.order_statuses_id_seq', 5, true);


--
-- Name: orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.orders_id_seq', 10, true);


--
-- Name: pickup_points_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.pickup_points_id_seq', 36, true);


--
-- Name: product_categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.product_categories_id_seq', 5, true);


--
-- Name: products_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.products_id_seq', 30, true);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 3, true);


--
-- Name: suppliers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.suppliers_id_seq', 17, true);


--
-- Name: units_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.units_id_seq', 1, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 13, true);


--
-- Name: manufacturers manufacturers_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.manufacturers
    ADD CONSTRAINT manufacturers_name_key UNIQUE (name);


--
-- Name: manufacturers manufacturers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.manufacturers
    ADD CONSTRAINT manufacturers_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_pkey PRIMARY KEY (id);


--
-- Name: order_statuses order_statuses_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_statuses
    ADD CONSTRAINT order_statuses_name_key UNIQUE (name);


--
-- Name: order_statuses order_statuses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_statuses
    ADD CONSTRAINT order_statuses_pkey PRIMARY KEY (id);


--
-- Name: orders orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pkey PRIMARY KEY (id);


--
-- Name: pickup_points pickup_points_address_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pickup_points
    ADD CONSTRAINT pickup_points_address_key UNIQUE (address);


--
-- Name: pickup_points pickup_points_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pickup_points
    ADD CONSTRAINT pickup_points_pkey PRIMARY KEY (id);


--
-- Name: pickup_points pickup_points_point_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pickup_points
    ADD CONSTRAINT pickup_points_point_number_key UNIQUE (point_number);


--
-- Name: product_categories product_categories_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_categories
    ADD CONSTRAINT product_categories_name_key UNIQUE (name);


--
-- Name: product_categories product_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.product_categories
    ADD CONSTRAINT product_categories_pkey PRIMARY KEY (id);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: products products_sku_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_sku_key UNIQUE (sku);


--
-- Name: roles roles_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_name_key UNIQUE (name);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: suppliers suppliers_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_name_key UNIQUE (name);


--
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (id);


--
-- Name: units units_name_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.units
    ADD CONSTRAINT units_name_key UNIQUE (name);


--
-- Name: units units_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.units
    ADD CONSTRAINT units_pkey PRIMARY KEY (id);


--
-- Name: order_items uq_order_items_order_product; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT uq_order_items_order_product UNIQUE (order_id, product_id);


--
-- Name: orders uq_orders_order_number; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT uq_orders_order_number UNIQUE (order_number);


--
-- Name: users users_login_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_login_key UNIQUE (login);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: order_items order_items_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.orders(id) ON DELETE CASCADE;


--
-- Name: order_items order_items_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.order_items
    ADD CONSTRAINT order_items_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE RESTRICT;


--
-- Name: orders orders_client_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_client_id_fkey FOREIGN KEY (client_id) REFERENCES public.users(id);


--
-- Name: orders orders_pickup_point_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_pickup_point_id_fkey FOREIGN KEY (pickup_point_id) REFERENCES public.pickup_points(id);


--
-- Name: orders orders_status_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.orders
    ADD CONSTRAINT orders_status_id_fkey FOREIGN KEY (status_id) REFERENCES public.order_statuses(id);


--
-- Name: products products_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.product_categories(id);


--
-- Name: products products_manufacturer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_manufacturer_id_fkey FOREIGN KEY (manufacturer_id) REFERENCES public.manufacturers(id);


--
-- Name: products products_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id);


--
-- Name: products products_unit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_unit_id_fkey FOREIGN KEY (unit_id) REFERENCES public.units(id);


--
-- Name: users users_role_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_role_id_fkey FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- PostgreSQL database dump complete
--

