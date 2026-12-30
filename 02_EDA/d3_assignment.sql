/* =====================================================
   finance 스키마 : 금융 앱 가입 퍼널 데이터 (실습용 합성 데이터)
   -----------------------------------------------------
    퍼널: 
        - 고객이 목표까지 가는 과정을 단계로 나누고, 단계마다 몇 명이 남고 빠지는지 보는 분석방법
        - 뒤로 갈수록 인원이 줄어 깔때기 모양이 된다고 해서 붙은 이름 

   가입 흐름
   가입시작 → 약관동의 → 본인확인 → 계좌개설 → 첫입금 → 첫거래

   1) customers     : 고객 속성 (1행 = 고객 1명)
      - customer_id(PK), signup_channel(가입 채널: 광고, 검색, 추천 등), 
        age_band, device_os(가입기기 os), app_version(가입 당시 앱 버전), 
        region, joined_at

   2) funnel_steps  : 가입 단계 기준표 (1행 = 단계 1개)
      - step_no(PK, 단계 순서), step_name

   3) signup_events : 가입 이벤트 로그 (1행 = 단계 시도 1건)
      - event_id(PK), customer_id, step_name, event_ts
      - status      : 각 단계의 성공 / 실패 / 취소
      - fail_reason : 실패·취소 사유
      - amount      : 금액(원), 첫입금·첫거래 성공 건

   테이블 관계
   - customers.customer_id  (1) : (N) signup_events.customer_id
   - funnel_steps.step_name (1) : (N) signup_events.step_name

   ※ 한 고객이 같은 단계를 여러 번 시도할 수 있음
     → 이벤트 수 ≠ 고객 수 : COUNT(*)와 COUNT(DISTINCT customer_id) 구분
   ===================================================== */
set search_path to finance;

select * from funnel_steps;
select * from signup_events;


-- 1. 단계별 이벤트 수 (단계 번호 순)
-- 출력 컬럼: step_no, step_name, 이벤트_수
select f.step_no, f.step_name, count(*) 이벤트_수 from signup_events s
join funnel_steps f on f.step_name = s.step_name
group by f.step_no order by f.step_no;


-- 2. 이벤트 status별 건수와 각 status의 전체대비 비중 (분모: 전체 이벤트 수)
-- 2.1 전체 이벤트 수 먼저 확인
select count(*) from signup_events; -- 92,824 

-- 2.2 전체 이벤트 수 대비 status별 건수 및 비율 
-- 출력 컬럼: status, 상태별_건수, 비중 
select status,
		count(*) 건수,
		round(100.0 * count(*) / sum(count(*)) over(), 1) 비율	
from signup_events
group by status order by count(*) desc;


-- 3. 가입 채널별 고객 수
-- 출력 컬럼: signup_channel, 고객수 
select signup_channel, count(*) 고객_수 from customers
group by signup_channel order by count(*) desc, signup_channel asc;


-- 4. 단계별 이벤트 수와 각 단계에서의 서로 다른 고객 수 
-- 출력 컬럼: step_no, step_name, 이벤트_수, 고객_수
select f.step_no 단계_번호,
		f.step_name 단계_이름,
		count(*) 이벤트_수,
		count(distinct s.customer_id) 고객_수
from signup_events s
join funnel_steps f on f.step_name = s.step_name
group by f.step_no order by count(*);
-- group by f.step_no, f.step_name order by count(*);


-- 5. 계좌개설 단계에서 성공한 이벤트가 있는 고객 수 
-- 출력 컬럼: step_name, status, 고객_수(중복X)
select step_name, status, count(distinct customer_id) from signup_events
where step_name = '계좌개설' and status = '성공'
group by step_name, status;


-- 6. 가입 채널별 첫 입금 성공 고객 수 
-- 출력 컬럼: signup_channel, 고객_수
select c.signup_channel, 
		count(distinct s.customer_id) 고객_수 
from signup_events s
join customers c on c.customer_id = s.customer_id
where s.step_name = '첫입금' and s.status = '성공'
group by c.signup_channel order by count(*) desc, c.signup_channel asc;


-- 7. 계좌개설 성공 이벤트가 한 번도 없는 고객 수 (조건을 on에 둠) -- LEFT JOIN
-- 출력컬럼: 고객_수

-- ANTI JOIN을 통해 해결하는 문제
-- 오른쪽 테이블에 원본 데이터가 존재하더라도, ON 조건을 만족하는 행이 없다면 NULL이 생성됨에 유의
select count(*) from customers c
left join signup_events s 
	on s.customer_id = c.customer_id -- 92,824
	and s.step_name = '계좌개설'
	and s.status = '성공'  -- 해당 조건 미충족 이벤트 행을 전부 NULL로 채움(LEFT JOIN)
where s.event_id is null;  -- event_id가 NULL인 데이터만 다시 필터링

-- 출력용
select * from customers c
left join signup_events s 
	on s.customer_id = c.customer_id -- 92,824
	-- 조건에 맞지 않는 경우 행 자체가 삭제됨
	and s.step_name = '계좌개설'
	and s.status = '성공' -- 20,204
where s.event_id is null;

select * from customers order by customer_id;
select * from signup_events order by customer_id;
select * from customers c
left join signup_events s 
	on s.customer_id = c.customer_id
order by c.customer_id, s.customer_id;

select * from customers c
left join signup_events s 
	on s.customer_id = c.customer_id -- 92,824
where s.event_id is null;

-- EDA start
select * from signup_events;
select count(*) from customers; -- 20,060
select count(*) from signup_events; -- 92,824

select * from customers c
left join signup_events s 
	on s.customer_id = c.customer_id -- s.fail_reason, s.amount에 nu
where s.customer_id is null; -- 결과 없음 -> 모든 회원은 이벤트에 참여하였다
	
select count(*) from signup_events s
join customers c on c.customer_id = s.customer_id; -- 92,824
-- EDA end


-- 8. 실패 사유별 건수 상위 5개 
-- 출력컬럼: fail_reason, 실패사유_건수
select fail_reason, count(*) from signup_events
where status = '실패' group by fail_reason order by count(*) desc limit 5;

