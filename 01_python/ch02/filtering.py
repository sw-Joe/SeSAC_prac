def filter_customers(customers: list, *exclude_ids: str ,**conditions: object):
    """
    쿠폰 발송 고객 추출(필터링) 함수

    Args:
        customers(list): 고객 리스트
        exclude_ids(str) 제외할 고객 id - 가변 위치 인자
        condition(object) 추출 조건 - 가변 키워드 인자

    Returns:
        list: 고객 리스트
    """
    candidate = []
    VALID_CONDITION: set = {"region", "grade", "min_age", "max_age"}    # in을 이용한 set()의 빠른 맴버쉽 검사(O(1))를 이용

    # 조건 검증
    # for condition in conditions:
    #     if condition not in VALID_CONDITION:
    #         print("ERR: 일치하지 않는 조건")
    #         return []

    # set의 부분집합 검사 연산을 이용, 반복문을 사용하지 않고 해결
    if not conditions.keys() <= VALID_CONDITION:
        print("ERR: 일치하지 않는 조건")
        return []

    # 고객 필터링 - 제외시킬 고객 케이스
    for customer in customers:
        if customer["id"] in exclude_ids:    # 반복문 없이 exclude_ids 필터링
            continue

        # 공통 필터링 조건 - 조건 전달 여부 확인 및 고객 데이터와 조건 비교
        # 개별 필터링 조건 - 해당 인자의 필터링 케이스 일치 여부
        if "region" in conditions and customer['region'] != conditions["region"]:
            continue
        if "grade" in conditions and customer['grade'] != conditions["grade"]:
            continue
        if "min_age" in conditions and customer['age'] < conditions["min_age"]:    # 최소 나이 미만
            continue
        if "max_age" in conditions and customer['age'] > conditions["max_age"]:    # 최대 나이 초과
            continue

        candidate.append(customer)    # 모든 필터링 조건을 모두 통과한 경우 고객 추가

    return candidate


if __name__ == "__main__":
    customers = [
        {'id': 'C001', 'age': 24, 'region': '서울', 'grade': 'BASIC'},
        {'id': 'C002', 'age': 31, 'region': '부산', 'grade': 'GOLD'},
        {'id': 'C003', 'age': 45, 'region': '서울', 'grade': 'VIP'},
        {'id': 'C004', 'age': 28, 'region': '서울', 'grade': 'GOLD'},
        {'id': 'C005', 'age': 52, 'region': '대구', 'grade': 'BASIC'},
        {'id': 'C006', 'age': 36, 'region': '경기', 'grade': 'VIP'},
        {'id': 'C007', 'age': 22, 'region': '서울', 'grade': 'BASIC'},
        {'id': 'C008', 'age': 39, 'region': '부산', 'grade': 'GOLD'},
        {'id': 'C009', 'age': 29, 'region': '경기', 'grade': 'GOLD'},
        {'id': 'C010', 'age': 41, 'region': '서울', 'grade': 'GOLD'},
    ]

    r1 = filter_customers(customers)
    r2 = filter_customers(customers, region='서울')
    r3 = filter_customers(customers, region='서울', grade='GOLD')
    r4 = filter_customers(customers, min_age=30, max_age=40)
    r5 = filter_customers(customers, 'C004', 'C009', grade='GOLD', min_age=25)

    print(f"조건 없음                       : {len(r1)}명")
    print(f"서울                            : {len(r2)}명 {[c['id'] for c in r2]}")
    print(f"서울 + GOLD                     : {len(r3)}명 {[c['id'] for c in r3]}")
    print(f"30~40세                         : {len(r4)}명 {[c['id'] for c in r4]}")
    print(f"GOLD, 25세 이상, C004·C009 제외 : {len(r5)}명 {[c['id'] for c in r5]}")