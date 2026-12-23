from score_pkg import grade, report, stats
from score_pkg.data import students


def main():
    print("===== 학생 성적 관리 =====\n")

    # 1. 학생별 성적표
    for name in students:
        scores = students[name]
        total = stats.calc_total(scores)
        avg: float = stats.calc_avg(scores)
        level: str = grade.get_grade(avg)
        weak: list[str] = grade.find_weak_subjects(scores)

        report.print_report(name, scores, total, avg, level, weak)

    print()
    # 2. 평균 순위
    report.print_ranking(stats.calc_ranking(students))

    print()
    # 3. 과목별 평균
    print("===== 과목별 평균 =====")

    for subject in ["수학", "영어", "과학"]:
        report.print_subject_avg(subject, stats.calc_subject_avg(students, subject))


if __name__ == "__main__":
    main()
