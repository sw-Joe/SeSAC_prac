set search_path to cafe;

-- 1. reader 권한 확인
select current_user, session_user;  -- 현재 사용자, 세션 사용자 확인
set role reader;.5

select count(*) from orders;
