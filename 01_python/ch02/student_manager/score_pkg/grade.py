"""등급 판정 모듈: 계산된 숫자 기반으로 등급, 보충 과목을 판단"""


def get_grade(avg: float) -> str:
    """학생 한 명의 전체 평균"""
    if avg >= 90:
        return "A"
    elif avg >= 80:
        return "B"
    elif avg >= 70:
        return "C"
    elif avg >= 60:
        return "D"
    else:
        return "F"


def find_weak_subjects(scores: dict, std: int = 80) -> list[str]:
    """기준 점수 미만인 과목을 리스트로 반환"""
    weak: list[str] = []

    for subject in scores:
        if scores[subject] < std:
            weak.append(subject)

    return weak
