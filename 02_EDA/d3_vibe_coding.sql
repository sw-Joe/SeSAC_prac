-- LLM 활용한 쿼리 생성
--|-------------------

-- Q1. 프로모션 유형 별 주문 수와 할인액 합
/*
- 프로모션 내용도 출력
 프롬프트:
 commerce.orders, commerce.promotions 테이블 통해
   프로모션 유형 별 주문 수와 할인액 합을 조회할 수 있는 PostgreSQL 쿼리 작성
 출력할 컬럼: promotion_id(promo_id), promotion_name, order_count, total_dc_amount
*/

set search_path to comerce;

SELECT
    p.promo_id,
    p.promo_name,
    COUNT(o.order_id) AS order_count,
    SUM(o.discount_amount) AS total_dc_amount
FROM commerce.orders AS o
JOIN commerce.promotions AS p
    ON o.promo_id = p.promo_id
GROUP BY
    p.promo_id,
    p.promo_name
ORDER BY
    p.promo_id;

-- COALESCE(값1, 값2, ..): 왼쪽값 기준으로 NULL값이면 오른쪽 값 반환


-- Q2. 지역별 완료 주문 수 상위 5개 지역
-- 지역 별(customers.region)
-- 완료(orders.status)
-- 주문 수()
/*
 *commerce.customers, commerce.orders 테이블을 통해 
 * 지역별 '완료' 주문 수 상위 5개 지역을 조회할 수 있는 쿼리 작성
 * 조회할 컬럼명: 지역, 주문_수
 * */
SELECT
    c.region AS 지역,
    COUNT(o.order_id) AS 주문_수
FROM commerce.customers AS c
INNER JOIN commerce.orders AS o
    ON c.customer_id = o.customer_id
WHERE o.status = '완료'
GROUP BY c.region
ORDER BY 주문_수 DESC
LIMIT 5;


/* Q3. 상품 카테고리별 판매 수량 합을 출력
 * 상품 카테고리: products.category
 * 판매 수량 합: sum(order_items.quantity)
 * PostgreSQL 쿼리 작성
 */ 
SELECT
    p.category AS 상품_카테고리,
    SUM(oi.quantity) AS 판매_수량_합
FROM commerce.products AS p
INNER JOIN commerce.order_items AS oi
    ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY 판매_수량_합 DESC;
