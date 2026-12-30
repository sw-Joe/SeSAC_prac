-- CTE(Common Table Expression)
-- WITH
--|----------------------------------
set search_path to commerce;

-- 고객별 주문 수를 먼저 만들고 그 결과를 다시 주문 횟수별 고객수로 집계
-- CTE 사용하지 않은 쿼리
select customer_id, count(*) as order_cnt from orders group by customer_id;

-- 위에서 조회한 데이터를 하나의 임시테이블로 지정 후 다시 그룹
with cust_orders as (
	select customer_id, count(*) as order_cnt from orders group by customer_id
)
select order_cnt, count(*) as 고객_수 from cust_orders 
group by order_cnt order by order_cnt desc;

-- 서브쿼리(중첩 쿼리)와 비교 - 가독성
-- 실행 결과는 같음
select order_cnt, count(*) as 고객_수 from (
	select customer_id, count(*) as order_cnt
	from orders group by customer_id
)
group by order_cnt
order by order_cnt desc;

-- 중첩이 깊어지면 WITH 활용 시 SELECT만 바꾸면 중간 단계를 이름으로 확인 가능
with 주문완료t as (
	select * from orders where status ='완료'
), -- 주문 완료t 기준 고객별 주문금액 합산
고객별t as (
	select customer_id, sum(paid_amount) as 고객별_주문총액 from 주문완료t 
	group by customer_id 
)
--select * from 고객별t;
--select * from 주문완료t;
-- 주문 완료 고객 중 주문 금액이 총 10만원이 넘는 고객만 조회
select * from 고객별t where 고객별_주문총액 > 100000 order by 고객별_주문총액 desc;

-- 깊은 서브쿼리의 경우
select * from (
	select customer_id, sum(paid_amount) as 고객별_주문총액 from (
		select * from orders where status ='완료' -- 주문완료t
	) 
	group by customer_id 
) -- 고객별t
where 고객별_주문총액 > 100000 order by 고객별_주문총액 desc;


-- JOIN 전에 집계
-- 주문별 상품 수 테이블과 orders를 JOIN, 
-- 주문 완료 기준 채널별 주문 수, 결제 총액, 총 주문수량 조회
select order_id, sum(quantity) as 수량_합계
from order_items group by order_id;

with item_sum as (
	select order_id, sum(quantity) as 수량_합계
	from order_items group by order_id
)
select o.channel 채널,
		count(*) 채널별_주문_수,
		sum(o.paid_amount) 결제_총액,
		sum(i.수량_합계) 상품_총_수량
from orders o
join item_sum i on i.order_id = o.order_id
where o.status = '완료'
group by o.channel;


-- CTE 여러 개 
-- 프로모션 사용 여부별 요약 조회
-- 프로모션 사용
-- 주문_수 : 
-- 주문액_평균
-- 주문액_중앙값
with 프로모션_사용됨 as (
	select paid_amount,
			-- where 조건으로 거르는 것이 아닌 true/false 컬럼으로 추가
			(promo_id is not null) as promo_used
	from orders where status = '완료'
),
요약 as (
	select promo_used, 
		count(*) 프로모션_사용_별_주문_수,
		round(avg(paid_amount)) as 주문액_평균,
		percentile_cont(0.5) within group (order by paid_amount) as 주문액_중앙값
	from 프로모션_사용됨 group by promo_used
)
select * from 요약;
--select count(*) from 프로모션_사용됨;
