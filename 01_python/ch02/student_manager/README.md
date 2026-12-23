# 실습

- 학생의 성적을 관리해주는 자동화 프로젝트 `student_manager`를 생성해보자

- `student_manager`폴더 구성 및 역할
    - student_manager/: 프로젝트 폴더
        - app.py: 실행 시작 파일 (모듈을 불러와 순서대로 실행하며 직접 계산하지 않음)
        - score_pkg/: 패키지 폴더
            - _\_init\_\_.py: 패키지 표시 + 모듈 미리 불러오기
            - data.py: 데이터 저장
            - stats.py: 계산
            - grade.py: 판정
            - report.py: 출력
    - data -> stats -> grade -> report -> app순으로 작성