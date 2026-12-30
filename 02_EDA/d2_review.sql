select * from commerce.orders limit 5;

select customer_id, status, promo_id, paid_amount from commerce.orders;

select customer_id 고객_ID,  -- AS 없이 alias 선언
		status 상태,
		promo_id 프로모션_ID,
		paid_amount 지출_금액
from commerce.orders odr;

set search_path to commerce;

select count(*) from orders;  -- commerce.orders

select count(promo_id) from orders; -- NULL 제외

select count(distinct promo_id) from orders; -- NULL 제외

--select distinct promo_id as pid from orders order by pid;

-- ORDER BY: 오름차순 정렬(내림차순으로 하려면 DESC와 함께 적용)
select product_name, price from products order by price; -- price 기준 오름차순 정렬
select product_name, price from products order by price desc; -- price 기준 내림차순 정렬
-- 가격이 동일한 경우 적용할 수 있는 방법
-- price 기준 오름차순 정렬 -- 가격이 같은 경우 product_name(한글) 기준 정렬(길이, 한글순서)
--   오름차순 내림차순이 반대임에 유의
select product_name, price from products order by price desc, product_name asc;

select sum(paid_amount) 총합, 
		round(avg(paid_amount), 1) 평균,
		percentile_cont(0.5) within group (order by paid_amount) 중앙값,
		min(paid_amount) 최소값,
		max(paid_amount) 최대값
from orders
where status = '완료' and order_ts >= '2026-01-01' and order_ts < '2026-12-31';ㅁ


-- GROUP BY: 그룹별로 집계, 범주형 컬럼만 집계 가능
select customer_id 고객ID,
		sum(paid_amount) 총합, 
		round(avg(paid_amount), 1) 평균,
		percentile_cont(0.5) within group (order by paid_amount) 중앙값
from orders group by customer_id;

select distinct status from orders;

select channel, status, count(*) as 주문_수 from orders
group by channel, status order by channel, status;

select channel, status, count(*) as 주문_수, round(avg(paid_amount), 1) as 결제금액_평균 
from orders
group by channel, status order by channel, 주문_수;

select promo_id, count(*) as 주문_수 from orders
where order_ts >= '2026-01-01' and order_ts < '2026-12-31'
group by promo_id having count(*) >= 100 order by 주문_수;
-- HAVING에 SELECT에서 적용한 alias를 사용하면 에러
-- GROUP BY에서 alias 사용은 가능



