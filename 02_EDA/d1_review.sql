create schema if not exists library;
set search_path to library;

-- =========================================
-- 1. MEMBER
-- =========================================

CREATE TABLE member (
    member_id  SERIAL PRIMARY KEY,
    name       VARCHAR(50)  NOT NULL,
    email      VARCHAR(100) NOT NULL,
    joined_on  DATE NOT NULL DEFAULT CURRENT_DATE
);


-- =========================================
-- 2. BOOK
-- =========================================

CREATE TABLE book (
    ISBN       CHAR(13) PRIMARY KEY,
    title      VARCHAR(200) NOT NULL,
    published  INTEGER,

    CONSTRAINT chk_book_isbn
        CHECK (BTRIM(ISBN) ~ '^[0-9]{13}$'),

    CONSTRAINT chk_book_published
        CHECK (published BETWEEN 1450 AND 2100)
);


-- =========================================
-- 3. AUTHOR
-- =========================================

CREATE TABLE author (
    author_id  SERIAL PRIMARY KEY,
    name       VARCHAR(20) NOT NULL
);


-- =========================================
-- 4. BOOK_AUTHORS
-- =========================================

CREATE TABLE book_authors (
    ISBN       CHAR(13) NOT NULL,
    author_id  INTEGER NOT NULL,

    PRIMARY KEY (ISBN, author_id),

    CONSTRAINT fk_book_authors_book
        FOREIGN KEY (ISBN)
        REFERENCES book (ISBN),

    CONSTRAINT fk_book_authors_author
        FOREIGN KEY (author_id)
        REFERENCES author (author_id)
);


-- =========================================
-- 5. COPY
-- =========================================

CREATE TABLE copy (
    copy_id  SERIAL PRIMARY KEY,
    ISBN     CHAR(13) NOT NULL,
    shelf    VARCHAR(10) NOT NULL,

    CONSTRAINT fk_copy_book
        FOREIGN KEY (ISBN)
        REFERENCES book (ISBN)
);


-- =========================================
-- 6. CHECKOUT
-- =========================================

CREATE TABLE checkout (
    checkout_id  SERIAL PRIMARY KEY,
    member_id    INTEGER NOT NULL,
    copy_id      INTEGER NOT NULL,
    checkout_on  DATE NOT NULL,
    due_on       DATE NOT NULL,
    returned_on  DATE,

    CONSTRAINT fk_checkout_member
        FOREIGN KEY (member_id)
        REFERENCES member (member_id),

    CONSTRAINT fk_checkout_copy
        FOREIGN KEY (copy_id)
        REFERENCES copy (copy_id),

    CONSTRAINT chk_checkout_due
        CHECK (due_on >= checkout_on),

    CONSTRAINT chk_checkout_returned
        CHECK (
            returned_on IS NULL
            OR returned_on >= checkout_on
        )
);


-- 샘플데이터 생성
INSERT INTO member (name, email, joined_on)
VALUES
    ('김철수', 'chulsoo@example.com', '2026-01-10'),
    ('이영희', 'younghee@example.com', '2026-02-15'),
    ('박민수', 'minsu@example.com', '2026-03-20'),
    ('최지우', 'jiwoo@example.com', '2026-04-05'),
    ('정수현', 'suhyun@example.com', '2026-05-12');

INSERT INTO book (ISBN, title, published)
VALUES
    ('9780132350884', 'Clean Code', 2008),
    ('9780134685991', 'Effective Java', 2017),
    ('9781491950357', 'Designing Data-Intensive Applications', 2017),
    ('9780135957059', 'The Pragmatic Programmer', 2019),
    ('9781617294433', 'Spring in Action', 2022);

INSERT INTO author (name)
VALUES
    ('Robert C. Martin'),
    ('Joshua Bloch'),
    ('Martin Kleppmann'),
    ('David Thomas'),
    ('Andrew Hunt');

INSERT INTO book_authors (ISBN, author_id)
VALUES
    ('9780132350884', 1),
    ('9780134685991', 2),
    ('9781491950357', 3),
    ('9780135957059', 4),
    ('9780135957059', 5),
    ('9781617294433', 1),
    ('9781617294433', 2);

INSERT INTO copy (ISBN, shelf)
VALUES
    ('9780132350884', 'A-01'),
    ('9780132350884', 'A-01'),
    ('9780134685991', 'A-02'),
    ('9780134685991', 'A-02'),
    ('9781491950357', 'B-01'),
    ('9780135957059', 'B-02'),
    ('9780135957059', 'B-02'),
    ('9781617294433', 'C-01');

INSERT INTO checkout (
    member_id,
    copy_id,
    checkout_on,
    due_on,
    returned_on
)
VALUES
    (1, 1, CURRENT_DATE - 20, CURRENT_DATE - 6, CURRENT_DATE - 8),
    (2, 3, CURRENT_DATE - 15, CURRENT_DATE - 1, CURRENT_DATE - 3),
    (3, 5, CURRENT_DATE - 10, CURRENT_DATE + 4, NULL),
    (1, 2, CURRENT_DATE - 5, CURRENT_DATE + 9, NULL),
    (4, 6, CURRENT_DATE - 30, CURRENT_DATE - 16, CURRENT_DATE - 15),
    (5, 8, CURRENT_DATE - 3, CURRENT_DATE + 11, NULL),
    (2, 4, CURRENT_DATE - 40, CURRENT_DATE - 26, CURRENT_DATE - 25);


-- 조회
SELECT * FROM member;
SELECT * FROM book;
SELECT * FROM author;
SELECT * FROM book_authors;
SELECT * FROM copy;
SELECT * FROM checkout;

