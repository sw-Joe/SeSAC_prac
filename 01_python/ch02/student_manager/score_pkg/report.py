"""출력 모듈: 받은 값을보기 좋게 출력"""


def print_report(
    name: str, scores: dict, total: int, avg: float, grade: str, weak: list[str]
) -> None:
    """학생 한 명의 성적표 출력"""
    print(f"[{name}]")

    for subject in scores:
        print(f"\t{subject}: {scores[subject]}점")
    print("=====================================")
    print(f"\t총점: {total} | 평균: {avg:.1f}점 | 등급 {grade}")

    if len(weak) == 0:
        print("\t보충 과목: 없음\n")
    else:
        print(f"\t보충 과목: {', '.join(weak)}\n")


def print_ranking(ranking: list[tuple[str, float]]) -> None:
    """학생의 성적 평균 기준 순서 출력"""
    print("===== 순서 =====")
    for rank, (name, avg) in enumerate(ranking, start=1):
        print(f"{rank}위 {name}: {avg:.1f}점")


def print_subject_avg(subject: str, avg: float):
    print(f"{subject} 평균: {avg:.1f}점")
