-- 0. 환경 점검
--|-------------
select current_user, current_database(), current_schemas(false);  -- 접속 계정, DB 확인

select table_schema, table_name
from information_schema.tables
where table_schema in ('commerce', 'finance')
order by table_schema, table_name;  -- table_schema, table_name 순, 알파벳 순으로 정렬

-- SELECT 쿼리 시 테이블 앞의 스키마 이름을 생략하기 위해 기본 경로를 지정할 때 사용
-- SET search_path TO 스키마명1, 스키마명2, public;
-- 영구 적용 시: ALTER ROLE 사용자명 SET search_path TO 스키마명1, public;


-- 1. SELECT 기본
--|-----------------------
select * from commerce.products limit 5;

select product_name as 상품명, price as 판매가  -- AS: 필요 열에 대해 별칭 붙이기
from commerce.products limit 5;  -- LIMIT: 출력 개수 제한


-- 2. DISTINCT, ORDER BY
--|-------------------------

-- commerce.orders 테이블의 channel 열에 대해 고유값(중복제거)만 반환
select distinct channel from commerce.orders; -- DISTINCT: unique한 값만 대상으로 하여

select product_name, price from commerce.products
order by price desc, product_id;  -- 특정 열 기준 내림차순(DESC) 정렬하여 다른 특정 열 대상


-- 3. WHERE
--|-------------------------
select count(*) as 주문_수 from commerce.orders;  -- count(): 개수 반환 - 23,493

select count(*) as 주문_수 from commerce.orders
where status = '완료'  -- 조건
	and paid_amount >= 100000
	and order_ts >= '2026-03-01'
	and order_ts < '2026-04-01';  -- 결과: 229

select count(*) as 주문_수 from commerce.orders
where status = '완료'
	and paid_amount >= 100000
	and order_ts between '2026-03-01' and '2026-04-01';  -- 결과: 229

select count(*) from commerce.orders where status in ('취소', '반품');  -- 둘 중 하나인 행 2,315

select count(*) from commerce.orders where status = '완료';  -- 21,178

select * from commerce.orders
where promo_id is null limit 10; -- IS: 객체가 맞는지 비교

-- 결측치
select distinct promo_id from commerce.orders order by promo_id;

select order_id, promo_id, paid_amount, discount_amount from commerce.orders
where promo_id is not null; -- NULL은 알 수 없는 값이므로 '='로 비교 불가

select count(*) from commerce.orders where promo_id is null;

-- 특정 열, 특정 값을 제외한 출력
select count(*) from commerce.orders where promo_id <> 'PRO1';  -- 결과: 899
-- '<>': NULL 행을 결과에서 제외
-- 프로모션이 붙은 주문 중 PR01이 아닌 주문의 개수
-- select count(*) from commerce.orders where promo_id is not 'PRO1';  -- 에러

select count(*) from commerce.orders 
where promo_id <> 'PRO1'
or promo_id is null; -- 결과: 23493


-- prac
-- Q1. 가격이 비싼 상품 기준 상품명, 가격 상위 5개 출력
select product_name as 상품명, price as 가격 from commerce.products
order by price desc limit 5;

-- Q2
select * from commerce.customers limit 3;  -- commerce.customers 컬럼 종류 확인
-- select distinct grade from commerce.customers;  -- grade의 값 종류 확인

select count(*) from commerce.customers
where grade in ('우수', 'VIP') and joined_at > '2026-01-01';

-- Q3
select distinct product_name from commerce.products
where product_name like '%ml'
order by product_name desc;


-- 4. 집계 함수
--|------------
-- count(*): NULL 행도 집계
-- count(열), count(distinct 열): **NULL 제외**
select count(*) as 전체_행,
	count(promo_id) as promo_id_있음,
	count(distinct customer_id) as 고객_수
from commerce.orders;

select count(distinct grade) from commerce.customers
-- select distinct count(grade) from commerce.customers -- 에러

-- 기초통계량
select sum(paid_amount) as 합계,
		round(avg(paid_amount)) as 평균,
		min(paid_amount) as 최소,
		max(paid_amount) as 최대,
		percentile_cont(0.5) within group (order by paid_amount) as 중앙값
from commerce.orders;

select round(avg(paid_amount), 2) as 평균 from commerce.orders; -- 42,110.9
select round(avg(paid_amount), 3) as 평균 from commerce.orders; -- 42,110.897

-- 사분위수(qurtile)
-- within group: 그룹 명시, order by: 그 그룹의 정렬된 목록에서 퍼센트 분위로 출력
select percentile_cont(0.25) within group (order by paid_amount) as 제1사분위수,
		percentile_cont(0.5) within group (order by paid_amount) as 제2사분위수,
		percentile_cont(0.75) within group (order by paid_amount) as 제3사분위수
from commerce.orders;

-- GROUP BY
select status, count(*) as 주문_수 from commerce.orders
group by status;

select status, count(*) as 주문_수 from commerce.orders
group by status order by 주문_수 desc;

select status, round(avg(paid_amount), 2) as 주문_수 from commerce.orders
where status = '취소' group by status;

-- 분모: 전체 주문 수
select count(*) from commerce.orders;  -- 23493

select status,
		count(*) as 주문_수,
		round(100.0 * count(*) / 23493, 1) as 비율_percentage
from commerce.orders group by status order by 주문_수 desc;

SELECT 
    status,
    COUNT(*) AS 주문_수,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 1) AS 비율_percentage
FROM commerce.orders
GROUP BY status
ORDER BY 주문_수 DESC;

-- 여러 열로 묶기 - 여러 개의 행 group
-- channel, status 순 정렬
select channel, status, count(*) as 주문_수 from commerce.orders
group by channel, status order by channel, status;

-- status, channel 순 정렬
select status, channel, count(*) as 주문_수 from commerce.orders
group by status, channel order by status, channel;

select channel, status, count(*) as 주문_수 from commerce.orders
group by channel, status order by count(*) desc;

-- HAVING; 묵은 뒤의 결과를 거르는 조건							-- 쿼리 처리 순서
select promo_id, count(*) as 주문_수 from commerce.orders -- (1) FROM, (5) SELECT
where promo_id is not null					-- (2) WHERE
group by promo_id having count(*) >= 100  -- (3) GROUP BY, (4) HAVING
order by 주문_수 desc;							-- (6) ORDER BY

-- prac
-- Q1. 우리 플랫폼의 전체 고객 수, 연령층 데이터가 존재하는 데이터 수, 서로 다른 연령층 수
select * from commerce.customers;
select count(*) as 전체_고객_수, 
		count(age_band) as NULL_제외_데이터_수, 
		count(distinct age_band) as 서로_다른_연령층_수 
from commerce.customers;

-- Q2. 채널 별 주문 수, 평균 결제금액, 중앙값 결제 금액
select channel, 
		count(*) as 주문_수,
		round(avg(paid_amount), 2) as 평균_결제금액,
		percentile_cont(0.5) within group (order by paid_amount) as 중앙값
from commerce.orders group by channel order by 주문_수 desc;
-- 평균, 중앙값 - 데이터를 대표, 요약

-- Q3. 월별 주문 수와 결제금액 합
-- order_ts(일자 및 시각) 문자열 파싱
select substr(order_ts, 1, 7) as 월,
		count(*) as 주문_수,
		sum(paid_amount) as 결제금액_합
from commerce.orders group by 월; -- group by가 그룹으로 묶어 중복을 제거하므로 distinct 불요

-- Q4. 주문 수가 200건 이상인 프로모션
--select * from commerce.orders;
select promo_id, count(*) as 주문_수 from commerce.orders
where promo_id is not null group by promo_id having count(*) >= 200
order by count(*);

--select * from commerce.orders;
--select promo_id, count(promo_id) as 주문_수 
-- count(promo_id)는 count(*)와 동일 - WHERE이 먼저 실행되며 NULL이 모두 제외되므로
--from commerce.orders group by promo_id having 주문_수 >= 200;
-- HAVING이 SELECT보다 먼저 실행되기에 '주문_수'를 불러오지 못하고 에러 발생

