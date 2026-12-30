set search_path to commerce;

-- JOIN
--|-------

-- INNER JOIN
-- orders에 customers를 JOIN

-- 결과 확인을 위한 출력
select count(*) from orders;  -- 23,493
select count(*) from customers;  -- 8,025 

-- orders 테이블에 customers 데이터를 INNER JOIN하여 고객마다 grade를 표시
select grade, count(*) 고객_수 from customers group by grade order by 고객_수;

select c.customer_id, c.grade, o.order_id, o.paid_amount
from orders o
join customers c on c.customer_id = o.customer_id;  -- 23,493

select count(*)
from (
	select c.customer_id, c.grade, o.order_id, o.paid_amount
	from orders o
	join customers c on c.customer_id = o.customer_id
); -- Nested Query

-- 동일 컬럼의 합계 결과가 다른 경우
-- JOIN 후에 특정 컬럼의 합계(sum) 결과가 JOIN 전 합계 결과와 다른 이유
select * from order_items;

-- 데이터 개수 확인
-- orders -- 23,493
select count(*) from order_items; -- 42,474

select count(*) from (
	select * from orders o
	join order_items i on i.order_id = o.order_id
); -- 42,474

-- JOIN 전 결제 금액 확인
select sum(paid_amount) from orders; -- 989,311,310

-- JOIN 후
select sum(o.paid_amount) from orders o
join order_items i on i.order_id = o.order_id; -- 2,250,970,300

select i.order_id, o.paid_amount, count(*) from orders o
join order_items i on i.order_id = o.order_id
group by i.order_id, o.paid_amount order by count(*) desc;


-- LEFT JOIN: 짝이 없는 행 확인
--|------------------------------
-- order 기준 customers를 LEFT JOIN, 데이터 개수 확인
select * from orders o
left join customers c on c.customer_id = o.customer_id;

-- orders -- 23,493
-- customers -- 8,025
select count(*) from (
	select * from orders o -- left 테이블: 한개  이상의 key 존재
	left join customers c on c.customer_id = o.customer_id -- right 테이블
-- left에 따라 데이터가 없어질 수 있음
); -- 23,493

select count(*) from orders o
left join customers c on c.customer_id = o.customer_id
where c.customer_id is null; -- 0

-- customers 기준 orders를 LEFT JOIN, 데이터 개수 확인

select count(*) from customers c
left join orders o on o.customer_id = c.customer_id; -- 24,371

select count(*) from customers c
left join orders o on o.customer_id = c.customer_id 
where o.customer_id is null; -- 878
-- null 수: 주문이 없는 고객의 수

select * from customers c
left join orders o on o.customer_id = c.customer_id 
where o.customer_id is null;

-- left join에서의 조건 적용
-- 주문을 한 번도 안 해본 고객 조회
-- A. ON 다음에 조건 적용
select c.customer_id, c.gender, c.grade, o.order_id, o.status, o.paid_amount
from customers c left join orders o 
	on o.customer_id = c.customer_id
	and o.status = '완료'
	-- 모든 고객 정보 + 주문을 완료한 정보
	-- 주문 안 한 고객 -> 있음 -> order_id에 null 존재
where o.order_id is null; -- 주문을 한 번도 안 한 고객만 남음
-- 취소 및 반려 고객은 해당 테이블에 존재하지 않음

select c.customer_id, c.gender, c.grade, o.order_id, o.status, o.paid_amount
from customers c left join orders o 
	on o.customer_id = c.customer_id
	and o.status = '완료'
order by o.order_id nulls first; -- null 값이 먼저 보이도록 정렬

-- B. 조건을 where에 달 경우
select c.customer_id, c.gender, c.grade, o.order_id, o.status, o.paid_amount
from customers c left join orders o 
	on o.customer_id = c.customer_id
where o.status = '완료' and o.order_id is null; -- 모순된 조건이므로 해당 행 없음

-- 테이블 3개 JOIN
-- 주문서 한 개의 상품 목록 조회
-- orders 기준 INNER JOIN
select * from orders o 
	join order_items i on i.order_id = o.order_id
	join products p on p.product_id = i.product_id;

-- 특정 주문서의 정보만 확인
select o.order_id, p.product_name, i.quantity from orders o 
	join order_items i on i.order_id = o.order_id
	join products p on p.product_id = i.product_id
where o.order_id ='O0000001';

-- Q1. 고객 등급별 주문 수와 결제 금액 합
select c.grade, count(*) 주문_수, sum(o.paid_amount) 주문액_총합 from orders o
	join customers c on c.customer_id = o.customer_id
group by c.grade order by count(*) desc;

-- Q2, 상품별 판매 수량 상위 5개 상품의 상품 id, name, 수량 조회
-- 판매 수량: order_items
-- 상품 id, name: product
-- 상품 수량: order_items - sum(quantity)
select p.product_id, p.product_name, sum(i.quantity) 판매수량 from order_items i
	join products p on p.product_id = i.product_id
group by p.product_id order by sum(i.quantity) desc limit 5;

