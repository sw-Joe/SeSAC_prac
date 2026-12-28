-- 1. 계정 생성
-- 	 계정은 DB당 하나가 아니라 서버 전체에 생성

create role reader login password 'reader 1234';
create role writer login password 'writer1234';

-- 2. 권한 부어
--    권한은 DB -> Schema -> table 하나씩 순서로 부여해야 함
grant connect on database cafe to reader, writer;

grant usage on schema public to reader, writer;

grant select on all tables in schema public to reader;
grant select, insert, update on all tables in schema public to writer;

alter default privileges in schema public grant select on tables to reader;
alter default privileges in schema public grant select, insert, update on tables to writer;