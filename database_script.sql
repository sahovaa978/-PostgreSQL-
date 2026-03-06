--
-- PostgreSQL database dump
--

\restrict fXen2R07EcVGNdQgJAYfkcNFgwYHeTRQ8tZrk1a92ocgDADMFDl7bT98TSpujbD

-- Dumped from database version 15.3
-- Dumped by pg_dump version 18.1

-- Started on 2026-03-06 11:10:49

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 221 (class 1259 OID 16573)
-- Name: book_copies; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.book_copies (
    copy_id integer NOT NULL,
    book_id integer,
    inventory_number character varying(50),
    purchase_date date,
    price numeric(10,2),
    status character varying(50) DEFAULT 'доступна'::character varying,
    location character varying(100)
);


ALTER TABLE public.book_copies OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 16528)
-- Name: books; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.books (
    book_id integer NOT NULL,
    isbn character varying(20),
    title character varying(255) NOT NULL,
    publisher_id integer,
    publication_year integer,
    pages_count integer,
    language character varying(50),
    price numeric(10,2),
    description text,
    category_id integer
);


ALTER TABLE public.books OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 16586)
-- Name: loans; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.loans (
    loan_id integer NOT NULL,
    copy_id integer,
    reader_id integer,
    employee_id integer,
    loan_date date DEFAULT CURRENT_DATE,
    due_date date,
    return_date date,
    status character varying(50) DEFAULT 'выдана'::character varying
);


ALTER TABLE public.loans OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16550)
-- Name: readers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.readers (
    reader_id integer NOT NULL,
    full_name character varying(255) NOT NULL,
    birth_date date,
    phone character varying(20),
    email character varying(100),
    address character varying(255),
    registration_date date DEFAULT CURRENT_DATE,
    membership_expiry date
);


ALTER TABLE public.readers OWNER TO postgres;

--
-- TOC entry 226 (class 1259 OID 16661)
-- Name: active_loans; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.active_loans AS
 SELECT l.loan_id,
    r.full_name AS reader_name,
    b.title AS book_title,
    bc.inventory_number,
    l.loan_date,
    l.due_date
   FROM (((public.loans l
     JOIN public.readers r ON ((l.reader_id = r.reader_id)))
     JOIN public.book_copies bc ON ((l.copy_id = bc.copy_id)))
     JOIN public.books b ON ((bc.book_id = b.book_id)))
  WHERE ((l.return_date IS NULL) AND ((l.status)::text = 'выдана'::text));


ALTER VIEW public.active_loans OWNER TO postgres;

--
-- TOC entry 216 (class 1259 OID 16520)
-- Name: authors; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.authors (
    author_id integer NOT NULL,
    full_name character varying(255) NOT NULL,
    birth_date date,
    country character varying(100),
    biography text
);


ALTER TABLE public.authors OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 16558)
-- Name: book_authors; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.book_authors (
    book_id integer NOT NULL,
    author_id integer NOT NULL,
    author_order integer
);


ALTER TABLE public.book_authors OWNER TO postgres;

--
-- TOC entry 215 (class 1259 OID 16510)
-- Name: categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categories (
    category_id integer NOT NULL,
    name character varying(100) NOT NULL,
    description character varying(255),
    parent_category_id integer
);


ALTER TABLE public.categories OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16666)
-- Name: debtors; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.debtors AS
 SELECT r.reader_id,
    r.full_name AS reader_name,
    r.phone,
    b.title AS book_title,
    l.due_date,
    (CURRENT_DATE - l.due_date) AS days_overdue
   FROM (((public.loans l
     JOIN public.readers r ON ((l.reader_id = r.reader_id)))
     JOIN public.book_copies bc ON ((l.copy_id = bc.copy_id)))
     JOIN public.books b ON ((bc.book_id = b.book_id)))
  WHERE ((l.return_date IS NULL) AND (l.due_date < CURRENT_DATE))
  ORDER BY (CURRENT_DATE - l.due_date) DESC;


ALTER VIEW public.debtors OWNER TO postgres;

--
-- TOC entry 218 (class 1259 OID 16545)
-- Name: employees; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.employees (
    employee_id integer NOT NULL,
    full_name character varying(255) NOT NULL,
    "position" character varying(100),
    phone character varying(20),
    email character varying(100),
    hire_date date
);


ALTER TABLE public.employees OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16608)
-- Name: fines; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.fines (
    fine_id integer NOT NULL,
    loan_id integer,
    reader_id integer,
    fine_amount numeric(10,2),
    fine_date date DEFAULT CURRENT_DATE,
    payment_date date,
    reason character varying(255),
    status character varying(50) DEFAULT 'не оплачен'::character varying
);


ALTER TABLE public.fines OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16642)
-- Name: reviews; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.reviews (
    review_id integer NOT NULL,
    book_id integer,
    reader_id integer,
    rating integer,
    comment text,
    review_date date DEFAULT CURRENT_DATE,
    CONSTRAINT reviews_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


ALTER TABLE public.reviews OWNER TO postgres;

--
-- TOC entry 228 (class 1259 OID 16671)
-- Name: popular_books; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.popular_books AS
 SELECT b.book_id,
    b.title AS book_title,
    a.full_name AS author_name,
    count(l.loan_id) AS times_borrowed,
    avg(rv.rating) AS avg_rating
   FROM ((((public.books b
     LEFT JOIN public.loans l ON ((b.book_id = ( SELECT book_copies.book_id
           FROM public.book_copies
          WHERE (book_copies.copy_id = l.copy_id)))))
     LEFT JOIN public.book_authors ba ON ((b.book_id = ba.book_id)))
     LEFT JOIN public.authors a ON ((ba.author_id = a.author_id)))
     LEFT JOIN public.reviews rv ON ((b.book_id = rv.book_id)))
  GROUP BY b.book_id, b.title, a.full_name
  ORDER BY (count(l.loan_id)) DESC;


ALTER VIEW public.popular_books OWNER TO postgres;

--
-- TOC entry 214 (class 1259 OID 16503)
-- Name: publishers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.publishers (
    publisher_id integer NOT NULL,
    name character varying(255) NOT NULL,
    address character varying(255),
    city character varying(100),
    country character varying(100),
    phone character varying(50),
    email character varying(100)
);


ALTER TABLE public.publishers OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 16625)
-- Name: reservations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.reservations (
    reservation_id integer NOT NULL,
    book_id integer,
    reader_id integer,
    reservation_date date DEFAULT CURRENT_DATE,
    expiration_date date,
    status character varying(50) DEFAULT 'активна'::character varying
);


ALTER TABLE public.reservations OWNER TO postgres;

--
-- TOC entry 3426 (class 0 OID 16520)
-- Dependencies: 216
-- Data for Name: authors; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.authors (author_id, full_name, birth_date, country, biography) FROM stdin;
1	Лев Николаевич Толстой	1828-09-09	Россия	Великий русский писатель
2	Фёдор Михайлович Достоевский	1821-11-11	Россия	Русский писатель и мыслитель
3	Михаил Афанасьевич Булгаков	1891-05-15	Россия	Русский писатель и драматург
4	Эрих Мария Ремарк	1898-06-22	Германия	Немецкий писатель
5	Джоан Роулинг	1965-07-31	Великобритания	Автор книг о Гарри Поттере
6	Билл Любанович	1960-01-01	США	Автор книг по программированию
\.


--
-- TOC entry 3430 (class 0 OID 16558)
-- Dependencies: 220
-- Data for Name: book_authors; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.book_authors (book_id, author_id, author_order) FROM stdin;
1	1	1
2	2	1
3	6	1
4	3	1
5	4	1
6	6	1
7	1	1
8	5	1
\.


--
-- TOC entry 3431 (class 0 OID 16573)
-- Dependencies: 221
-- Data for Name: book_copies; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.book_copies (copy_id, book_id, inventory_number, purchase_date, price, status, location) FROM stdin;
1	1	INV-001-2020	2020-05-10	650.00	доступна	Зал №1, стеллаж 5
2	1	INV-002-2020	2020-05-10	650.00	доступна	Зал №1, стеллаж 5
3	2	INV-003-2021	2021-03-15	450.00	выдана	Зал №2, стеллаж 3
4	3	INV-004-2022	2022-01-20	890.00	доступна	Зал №3, стеллаж 1
5	3	INV-005-2022	2022-01-20	890.00	доступна	Зал №3, стеллаж 1
6	4	INV-006-2021	2021-11-11	550.00	на реставрации	Ремонтная зона
7	5	INV-007-2020	2020-09-30	520.00	доступна	Зал №1, стеллаж 4
8	8	INV-008-2023	2023-02-14	680.00	доступна	Детский зал
9	8	INV-009-2023	2023-02-14	680.00	доступна	Детский зал
10	6	INV-010-2023	2023-06-01	750.00	доступна	Зал №3, стеллаж 2
\.


--
-- TOC entry 3427 (class 0 OID 16528)
-- Dependencies: 217
-- Data for Name: books; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.books (book_id, isbn, title, publisher_id, publication_year, pages_count, language, price, description, category_id) FROM stdin;
1	978-5-699-12345-6	Война и мир	1	2015	1300	русский	650.00	Роман Льва Толстого	2
2	978-5-17-098765-4	Преступление и наказание	2	2018	650	русский	450.00	Роман Достоевского	2
3	978-5-4461-23456-7	Python для начинающих	3	2022	400	русский	890.00	Самоучитель по Python	6
4	978-5-00195-6789-0	Мастер и Маргарита	4	2020	480	русский	550.00	Роман Булгакова	3
5	978-5-389-12345-8	Три товарища	5	2019	380	русский	520.00	Роман Ремарка	2
6	978-5-04-112233-4	SQL для начинающих	2	2023	350	русский	750.00	Основы SQL	6
7	978-5-699-55667-9	История России	1	2021	600	русский	1200.00	Полный курс истории	7
8	978-5-00169-8877-2	Гарри Поттер	4	2018	450	русский	680.00	Первая книга о Гарри Поттере	8
\.


--
-- TOC entry 3425 (class 0 OID 16510)
-- Dependencies: 215
-- Data for Name: categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.categories (category_id, name, description, parent_category_id) FROM stdin;
1	Художественная литература	Проза, поэзия, драматургия	\N
2	Роман	Крупное повествовательное произведение	1
3	Фантастика	Научная фантастика, фэнтези	1
4	Детектив	Преступления и расследования	1
5	Научная литература	Учебники, монографии	\N
6	Программирование	Книги по разработке ПО	5
7	История	Исторические исследования	5
8	Детская литература	Книги для детей	\N
\.


--
-- TOC entry 3428 (class 0 OID 16545)
-- Dependencies: 218
-- Data for Name: employees; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.employees (employee_id, full_name, "position", phone, email, hire_date) FROM stdin;
1	Иванова Мария Петровна	библиотекарь	+7-999-111-22-33	ivanova@library.ru	2020-01-15
2	Петров Сергей Иванович	библиотекарь	+7-999-222-33-44	petrov@library.ru	2021-03-10
3	Сидорова Анна Сергеевна	старший библиотекарь	+7-999-333-44-55	sidorova@library.ru	2019-05-20
4	Козлов Дмитрий Николаевич	администратор	+7-999-444-55-66	kozlov@library.ru	2018-08-01
5	Новикова Елена Викторовна	библиотекарь	+7-999-555-66-77	novikova@library.ru	2022-02-14
\.


--
-- TOC entry 3433 (class 0 OID 16608)
-- Dependencies: 223
-- Data for Name: fines; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.fines (fine_id, loan_id, reader_id, fine_amount, fine_date, payment_date, reason, status) FROM stdin;
1	2	2	50.00	2024-02-20	\N	просрочка возврата	не оплачен
2	4	4	30.00	2024-02-27	2024-02-28	просрочка возврата	оплачен
3	5	5	40.00	2024-03-01	\N	просрочка возврата	не оплачен
4	6	6	25.00	2024-03-06	\N	просрочка возврата	не оплачен
5	1	1	0.00	2024-02-16	2024-02-16	возврат вовремя	оплачен
\.


--
-- TOC entry 3432 (class 0 OID 16586)
-- Dependencies: 222
-- Data for Name: loans; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.loans (loan_id, copy_id, reader_id, employee_id, loan_date, due_date, return_date, status) FROM stdin;
1	1	1	1	2024-02-01	2024-02-15	2024-02-14	возвращена
2	3	2	1	2024-02-05	2024-02-19	\N	выдана
3	4	3	2	2024-02-10	2024-02-24	2024-02-20	возвращена
4	7	4	2	2024-02-12	2024-02-26	\N	выдана
5	9	5	3	2024-02-15	2024-02-29	\N	выдана
6	2	6	1	2024-02-20	2024-03-05	\N	выдана
7	5	1	3	2024-02-22	2024-03-07	2024-03-01	возвращена
8	8	3	2	2024-02-25	2024-03-10	\N	выдана
\.


--
-- TOC entry 3424 (class 0 OID 16503)
-- Dependencies: 214
-- Data for Name: publishers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.publishers (publisher_id, name, address, city, country, phone, email) FROM stdin;
1	Эксмо	ул. Зорге, 1	Москва	Россия	+7-495-123-45-67	info@eksmo.ru
2	АСТ	ул. Пресненская, 2	Москва	Россия	+7-495-765-43-21	info@ast.ru
3	Питер	пр. Невский, 3	Санкт-Петербург	Россия	+7-812-333-22-11	info@piter.ru
4	МИФ	ул. Тверская, 4	Москва	Россия	+7-495-444-55-66	info@mif.ru
5	Азбука	наб. реки Фонтанки, 5	Санкт-Петербург	Россия	+7-812-777-88-99	info@azbuka.ru
\.


--
-- TOC entry 3429 (class 0 OID 16550)
-- Dependencies: 219
-- Data for Name: readers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.readers (reader_id, full_name, birth_date, phone, email, address, registration_date, membership_expiry) FROM stdin;
1	Смирнов Алексей Иванович	1990-05-15	+7-911-123-45-67	alexey@mail.ru	ул. Ленина, 10-15	2024-01-10	2025-01-10
2	Кузнецова Ольга Петровна	1985-08-22	+7-911-234-56-78	olga@yandex.ru	ул. Гагарина, 5-30	2024-01-15	2025-01-15
3	Васильев Игорь Дмитриевич	2000-03-10	+7-911-345-67-89	igor@bk.ru	ул. Пушкина, 20-5	2024-02-01	2025-02-01
4	Попова Татьяна Сергеевна	1995-11-30	+7-911-456-78-90	tanya@gmail.com	ул. Советская, 8-12	2024-02-10	2025-02-10
5	Соколов Андрей Викторович	1980-07-25	+7-911-567-89-01	andrey@inbox.ru	ул. Мира, 15-7	2024-01-20	2025-01-20
6	Михайлова Елена Александровна	2002-12-05	+7-911-678-90-12	elena@list.ru	ул. Лермонтова, 3-1	2024-03-01	2025-03-01
\.


--
-- TOC entry 3434 (class 0 OID 16625)
-- Dependencies: 224
-- Data for Name: reservations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.reservations (reservation_id, book_id, reader_id, reservation_date, expiration_date, status) FROM stdin;
1	3	2	2024-02-18	2024-02-28	активна
2	5	4	2024-02-20	2024-03-01	активна
3	8	1	2024-02-22	2024-03-03	активна
4	1	6	2024-02-23	2024-03-04	активна
5	6	3	2024-02-24	2024-03-05	активна
6	4	5	2024-02-25	2024-03-06	активна
\.


--
-- TOC entry 3435 (class 0 OID 16642)
-- Dependencies: 225
-- Data for Name: reviews; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.reviews (review_id, book_id, reader_id, rating, comment, review_date) FROM stdin;
1	1	1	5	Великая книга, обязательна к прочтению!	2024-02-15
2	2	2	5	Достоевский гений, очень глубоко	2024-02-18
3	3	3	4	Хорошая книга для начинающих, всё понятно	2024-02-21
4	4	4	5	Любимый роман, читал несколько раз	2024-02-22
5	5	5	5	Ремарк всегда в самое сердце	2024-02-23
6	8	6	5	Детям очень нравится, отличная книга	2024-02-24
7	1	3	4	Классика, но местами тяжело читать	2024-02-25
8	6	4	5	SQL наконец стал понятен, спасибо	2024-02-26
\.


--
-- TOC entry 3243 (class 2606 OID 16526)
-- Name: authors authors_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.authors
    ADD CONSTRAINT authors_pkey PRIMARY KEY (author_id);


--
-- TOC entry 3251 (class 2606 OID 16562)
-- Name: book_authors book_authors_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.book_authors
    ADD CONSTRAINT book_authors_pkey PRIMARY KEY (book_id, author_id);


--
-- TOC entry 3253 (class 2606 OID 16580)
-- Name: book_copies book_copies_inventory_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.book_copies
    ADD CONSTRAINT book_copies_inventory_number_key UNIQUE (inventory_number);


--
-- TOC entry 3255 (class 2606 OID 16578)
-- Name: book_copies book_copies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.book_copies
    ADD CONSTRAINT book_copies_pkey PRIMARY KEY (copy_id);


--
-- TOC entry 3245 (class 2606 OID 16534)
-- Name: books books_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.books
    ADD CONSTRAINT books_pkey PRIMARY KEY (book_id);


--
-- TOC entry 3241 (class 2606 OID 16514)
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (category_id);


--
-- TOC entry 3247 (class 2606 OID 16549)
-- Name: employees employees_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.employees
    ADD CONSTRAINT employees_pkey PRIMARY KEY (employee_id);


--
-- TOC entry 3259 (class 2606 OID 16614)
-- Name: fines fines_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fines
    ADD CONSTRAINT fines_pkey PRIMARY KEY (fine_id);


--
-- TOC entry 3257 (class 2606 OID 16592)
-- Name: loans loans_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.loans
    ADD CONSTRAINT loans_pkey PRIMARY KEY (loan_id);


--
-- TOC entry 3239 (class 2606 OID 16509)
-- Name: publishers publishers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.publishers
    ADD CONSTRAINT publishers_pkey PRIMARY KEY (publisher_id);


--
-- TOC entry 3249 (class 2606 OID 16557)
-- Name: readers readers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.readers
    ADD CONSTRAINT readers_pkey PRIMARY KEY (reader_id);


--
-- TOC entry 3261 (class 2606 OID 16631)
-- Name: reservations reservations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reservations
    ADD CONSTRAINT reservations_pkey PRIMARY KEY (reservation_id);


--
-- TOC entry 3263 (class 2606 OID 16650)
-- Name: reviews reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_pkey PRIMARY KEY (review_id);


--
-- TOC entry 3267 (class 2606 OID 16568)
-- Name: book_authors book_authors_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.book_authors
    ADD CONSTRAINT book_authors_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.authors(author_id) ON DELETE CASCADE;


--
-- TOC entry 3268 (class 2606 OID 16563)
-- Name: book_authors book_authors_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.book_authors
    ADD CONSTRAINT book_authors_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.books(book_id) ON DELETE CASCADE;


--
-- TOC entry 3269 (class 2606 OID 16581)
-- Name: book_copies book_copies_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.book_copies
    ADD CONSTRAINT book_copies_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.books(book_id) ON DELETE CASCADE;


--
-- TOC entry 3265 (class 2606 OID 16540)
-- Name: books books_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.books
    ADD CONSTRAINT books_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.categories(category_id);


--
-- TOC entry 3266 (class 2606 OID 16535)
-- Name: books books_publisher_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.books
    ADD CONSTRAINT books_publisher_id_fkey FOREIGN KEY (publisher_id) REFERENCES public.publishers(publisher_id);


--
-- TOC entry 3264 (class 2606 OID 16515)
-- Name: categories categories_parent_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_parent_category_id_fkey FOREIGN KEY (parent_category_id) REFERENCES public.categories(category_id);


--
-- TOC entry 3273 (class 2606 OID 16615)
-- Name: fines fines_loan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fines
    ADD CONSTRAINT fines_loan_id_fkey FOREIGN KEY (loan_id) REFERENCES public.loans(loan_id);


--
-- TOC entry 3274 (class 2606 OID 16620)
-- Name: fines fines_reader_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.fines
    ADD CONSTRAINT fines_reader_id_fkey FOREIGN KEY (reader_id) REFERENCES public.readers(reader_id);


--
-- TOC entry 3270 (class 2606 OID 16593)
-- Name: loans loans_copy_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.loans
    ADD CONSTRAINT loans_copy_id_fkey FOREIGN KEY (copy_id) REFERENCES public.book_copies(copy_id);


--
-- TOC entry 3271 (class 2606 OID 16603)
-- Name: loans loans_employee_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.loans
    ADD CONSTRAINT loans_employee_id_fkey FOREIGN KEY (employee_id) REFERENCES public.employees(employee_id);


--
-- TOC entry 3272 (class 2606 OID 16598)
-- Name: loans loans_reader_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.loans
    ADD CONSTRAINT loans_reader_id_fkey FOREIGN KEY (reader_id) REFERENCES public.readers(reader_id);


--
-- TOC entry 3275 (class 2606 OID 16632)
-- Name: reservations reservations_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reservations
    ADD CONSTRAINT reservations_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.books(book_id);


--
-- TOC entry 3276 (class 2606 OID 16637)
-- Name: reservations reservations_reader_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reservations
    ADD CONSTRAINT reservations_reader_id_fkey FOREIGN KEY (reader_id) REFERENCES public.readers(reader_id);


--
-- TOC entry 3277 (class 2606 OID 16651)
-- Name: reviews reviews_book_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_book_id_fkey FOREIGN KEY (book_id) REFERENCES public.books(book_id);


--
-- TOC entry 3278 (class 2606 OID 16656)
-- Name: reviews reviews_reader_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_reader_id_fkey FOREIGN KEY (reader_id) REFERENCES public.readers(reader_id);


-- Completed on 2026-03-06 11:10:49

--
-- PostgreSQL database dump complete
--

\unrestrict fXen2R07EcVGNdQgJAYfkcNFgwYHeTRQ8tZrk1a92ocgDADMFDl7bT98TSpujbD

