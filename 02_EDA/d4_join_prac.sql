-- Semi-Join과 Anti-Join

-- Semi-Join
-- - 메인 테이블의 행 중에서 다른 테이블에 일치하는 데이터가 '존재하는' 행만 반환

-- Anti-Join
-- - 세미조인의 반대 개념
-- - 메인 테이블의 행 중에서 다른 테이블에 일치하는 데이터가 '존재하지 않는' 행만 반환



set search_path to finance;

-- Semi-Join 예제
/*
첫입금 단계를 성공(status = '성공')한 이력이 있는 고객의 
  customer_id, signup_channel, device_os, joined_at을 조회 (고객당 1행만 출력, 중복 불가)
*/
-- explain (analyze, buffers) -- Hash Right Semi Join
select c.customer_id, c.signup_channel, c.device_os, c.joined_at from customers c
where exists (
	select 1 from signup_events s
	where s.customer_id = c.customer_id and s.step_name = '첫입금' and s.status = '성공' 
);



-- Anti-Join 예제
/*
가입시작을 수행했으나, 이후 계좌개설을 성공(status = '성공')한 이력이 전혀 없는 이탈 고객의 
customer_id, app_version, device_os, region을 조회
*/
-- 가입 시작 : signup_events.step_name (id 1)

--explain (analyze, buffers)
select c.customer_id, c.app_version, c.device_os, c.region from customers c
left join signup_events s on s.customer_id = c.customer_id and s.step_name = '계좌개설' and s.status = '성공'
where s.event_id is null;


-- 정답
-- 주의: e_open.step_name과 e_open.status 조건을 WHERE 절로 내리면 결과가 0건이 됩니다.
explain (analyze, buffers) -- Hash Join, Hasj Right Join
SELECT DISTINCT
    c.customer_id,
    c.app_version,
    c.device_os,
    c.region
FROM finance.customers c
INNER JOIN finance.signup_events e_start
    ON e_start.customer_id = c.customer_id
   AND e_start.step_name = '가입시작'
LEFT JOIN finance.signup_events e_open
    ON e_open.customer_id = c.customer_id
   AND e_open.step_name = '계좌개설'
   AND e_open.status = '성공'
WHERE e_open.event_id IS NULL;

