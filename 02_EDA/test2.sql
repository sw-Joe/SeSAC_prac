-- 문자열 속성 검증 쿼리

-- 1. 현재 데이터베이스의 Collation 확인
SELECT datname, datcollate, datctype 
FROM pg_database 
WHERE datname = current_database();

-- 2. 해당 컬럼의 Collation 및 데이터 바이트(HEX) 확인
SELECT 
    product_name,
    length(product_name) AS char_len,
    octet_length(product_name) AS byte_len,
    encode(convert_to(product_name, 'UTF8'), 'hex') AS utf8_hex,
    price
FROM products
WHERE product_name LIKE '에어 마우스%'
ORDER BY price DESC, product_name ASC;



-- 행 개수 검증

-- 1. customers 테이블 내 중복된 customer_id 확인
SELECT customer_id, COUNT(*) AS cnt
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- 2. 실제 조인 결과에서 1건 이상 증식된 orders의 customer_id 확인
SELECT o.customer_id, COUNT(*) AS join_cnt
FROM orders o
LEFT JOIN customers c ON c.customer_id = o.customer_id
GROUP BY o.customer_id
HAVING COUNT(*) > (
    SELECT COUNT(*) 
    FROM orders o2 
    WHERE o2.customer_id = o.customer_id
);

-- 단일 스냅샷 시점에서 orders 건수와 LEFT JOIN 건수를 동시에 비교
SELECT
    (SELECT COUNT(*) FROM orders) AS orders_cnt,
    (SELECT COUNT(*) FROM orders o LEFT JOIN customers c ON c.customer_id = o.customer_id) AS join_cnt;

-- 현재 참조 중인 테이블의 스키마 위치 확인 (PostgreSQL)
SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_name IN ('orders', 'customers');