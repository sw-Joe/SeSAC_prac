-- Window Function
--|-------------------
set search_path to commerce;

-- GROUP BY와의 차이
-- GROUP BY로 고객별 결제 총액 조회
select customer_id, sum(paid_amount) from orders
group by customer_id order by customer_id;

-- window 함수를 사용하여 작성
-- 결제액별 누적 합계액
-- PARTITION BY - 그룹으로 묶을 열을 선택
select order_id, customer_id, paid_amount,
	sum(paid_amount) over (partition by customer_id) 고객_총액
from orders order by customer_id;

-- 고객 총액 조회: ORDER BY
select order_id, customer_id, paid_amount,
	-- 집계함수에 지정된 컬럼 기준
	sum(paid_amount) over (order by paid_amount) -- 누적 집계(이 경우 누적합)
	-- 그룹으로 묶을 대상이 paid_amount가 됨 -- 지정하지 않았음(생략)
from orders order by paid_amount;
-- PARTITION이 생략되면 전체 행을 하나의 그룹으로 인식(하나의 그룹이 집계 대상)
-- ORDER BY는 대상 컬럼을 정렬 후 누적 집계를 진행

-- PARTITION BY 없이 ORDER BY만 있을 경우 정렬 값이 같은 행을 함께 계산 후 누적

-- PARTITION BY & ORDER BY
select order_id, customer_id, paid_amount,
	sum(paid_amount) over (
	partition by customer_id  -- 고객별 그룹 생성(고객마다 별도 계산)
	order by paid_amount      -- '결제액'순 누적합
) as 고객_총액
from orders

-- 다른 예시
-- 
select order_id, customer_id, paid_amount, order_ts,
	sum(paid_amount) over (
	partition by customer_id  -- 고객별 그룹 생성(고객마다 별도 계산)
	order by order_ts      -- '시간'순 누적합
) as 고객_총액
from orders 

select order_id, customer_id, paid_amount, order_ts,
	sum(paid_amount) over (
	order by order_ts      -- '시간'순 누적합
) as 고객_총액
from orders


--------------------------------------------------------------------------------


-- Q1. 고객별로 그룹핑 후 각 고객의 결제액 평균 조회
select order_id, customer_id, paid_amount, order_ts,
	round(avg(paid_amount) over (partition by customer_id), 1) 결제_평균
from orders;


--------------------------------------------------------------------------------

-- 비율과 분모
-- 전체 주문에서 주문 상태별 비율 조회

-- A. 윈도우 함수 미사용 방식 -- 전체 개수 하드코딩
select count(*) from orders; -- 23,493, 전체 행 개수

select status,
		count(*) 상태별_건수,
		round(100.0 * count(*) / 23493, 1) 비율
from orders
group by status;


-- B. 윈도우 함수, GROUP BY 사용 방식
SELECT 
    status,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) over (), 1) AS 비율
FROM commerce.orders
GROUP BY status
ORDER BY 주문_수 DESC;


-- C. 윈도우 함수만 사용 -- 참고
SELECT DISTINCT
    status,
    COUNT(*) OVER (PARTITION BY status) AS 상태별_건수,
    ROUND(100.0 * COUNT(*) OVER (PARTITION BY status) / COUNT(*) OVER (), 1) AS 비율
FROM commerce.orders;


-- PARTITION BY
-- 그룹별로 비율 계산 시 분모는 PARTITION BY 안으로 넣음
-- '채널별' 주문상태 비율 조회할 경우 분모는 어떤 컬럼으로 설정해야 할지 생각해보자
select channel, status, 
		count(*) 채널별_주문상태_건수,
		round(100.0 * count(*) / sum(count(*)) over (partition by channel), 1) 주문상태_비율 
from orders
group by channel, status
order by channel, status;


-- 순위 매기기
-- 채널 안에서 판매 수량 상위 3개 상품 조회, 완료 상품만
-- 채널: orders.channel
-- 판매 수량: order_items.quantity

-- 채널별 각 상품의 주문 수량 조회
select o.channel,
		i.product_id,
		sum(i.quantity) 상품별_주문_수 -- 상품별 주문 수량
from orders o
join order_items i on i.order_id = o.order_id
where o.status = '완료'
group by o.channel, i.product_id; -- 채널별 고유 상품별로 그룹 생성(채널별 상품 수량이므로)

-- 위 테이블에서 채널별로 상품별 주문수량 순으로 내림차순 정렬 후 순위 매기기(CTE 적용)
with t as (
	select o.channel,
		i.product_id,
		sum(i.quantity) 상품별_주문_수
	from orders o
	join order_items i on i.order_id = o.order_id
	where o.status = '완료'
	group by o.channel, i.product_id
),
t2 as (
	select *,
		rank() over (partition by channel order by 상품별_주문_수 desc) 순위
		-- rank()는 순서를 매기는 함수, 괄호 안 컬럼 선택필요 x
		-- 따라서 무엇을 기준으로 순위를 매길지는 ORDER BY로 정함
	from t
)
select channel, product_id, 상품별_주문_수, 순위 from t2
where 순위 <= 3 order by channel, 순위;


-- LAG
-- 직전 행의 값을 가져와 증감률 구하기
-- 상반기 월별 주문 수 증감률 계산

-- 증감률: 100 * (금월 - 전월) / 전월

-- 금월, 전월 주문수량 구하기
-- 상반기 월별 주문수량 집계
select substr(order_ts, 1, 7) as yyyy_mm,
		count(*) as 주문수량,
from orders
where status = '완료' and order_ts >= '2026-01-01' and order_ts < '2026-07-01'
group by yyyy_mm order by yyyy_mm;
-- group by 1; -- 이렇게 지정한 컬럼 중 첫번째 컬럼을 GROUP BY에 지정하는 것도 가능

-- 전월 주문수량을 LAG()로 가져와 전월대비 증감률 계산
with monthly as (
	select substr(order_ts, 1, 7) as yyyy_mm,
		count(*) as 주문수량
	from orders
	where status = '완료' and order_ts >= '2026-01-01' and order_ts < '2026-07-01'
	group by yyyy_mm order by yyyy_mm
)
select yyyy_mm, 주문수량,
	lag(주문수량) over (order by yyyy_mm) as 전월수량,
	round(100.0 * (주문수량 - lag(주문수량) over (order by yyyy_mm)) / lag(주문수량) over (order by yyyy_mm), 1) as 증감률
from monthly order by yyyy_mm;
