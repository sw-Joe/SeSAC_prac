"""
통계값 산출 모듈:
    점수 계산 후 숫자로 반환
"""


def calc_total(scores: dict[str, int]) -> int:
    """학생 한 명의 총점 계산"""
    return sum(scores.values())


def calc_avg(scores: dict[str, int]) -> float:
    """학생 한 명의 성적 평균"""
    return calc_total(scores) / len(scores)


def calc_subject_avg(students: dict, subject: str) -> float:
    """특정 과목의 전체 학생 평균"""
    total: int = 0

    for name in students:
        total += students[name][subject]  # 한 학생의 특정 과목에 대한 값: 누적합

    return total / len(students)


def calc_ranking(students: dict) -> list[tuple[str, float]]:
    """평균순 내림차순 리스트 반환"""
    result: list[tuple] = []    # (학생명, 학생마다의 전과목 평균값) 리스트

    for name in students:
        result.append((name, calc_avg(students[name]))) 

    # 오름차순, 내림차순 정렬
    # 딕셔너리(대상)의 두 번째 요소의 값을 기준으로 
    # 내림차순(reverse=True) 정렬
    return sorted(result, key=lambda x: x[1], reverse=True)


if __name__ == "__main__":
    test_data = {"a": 1, "b": 2, "c": 3}
    test_data_dict = {
        "1": {"a": 1, "b": 2, "c": 3},  # 2
        "2": {"a": 4, "b": 5, "c": 6},  # 5
        "3": {"a": 7, "b": 8, "c": 9},  # 8
    }

    print(calc_total(test_data))
    print(calc_avg(test_data))
    print(calc_subject_avg(test_data_dict, "a"))
    print(calc_ranking(test_data_dict))
