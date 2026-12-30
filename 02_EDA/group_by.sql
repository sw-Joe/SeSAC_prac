-- 주문별 총 수량
select order_id, sum(quantity) from commerce.order_items
group by order_id;


-- 주문번호와 수량 조합별 그룹
select order_id, quantity from commerce.order_items
group by order_id, quantity;
