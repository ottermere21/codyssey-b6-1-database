-- =========================================================
-- 유기동물 입양 센터 보너스 과제 SQL (SQLite)
-- =========================================================
-- [DB 고유 문법 명시]
-- 1. PRAGMA foreign_keys = ON;: SQLite 외래 키 무결성 검증 활성화
-- 2. strftime('%Y-%m', ...): SQLite의 날짜 포맷 추출 함수

PRAGMA foreign_keys = ON;

-- =========================================================
-- 보너스 1. 조인 1개를 두 방식으로 풀기 (JOIN vs 서브쿼리)
-- 요구사항: 아직 입양 신청 기록이 한 건도 없는 보호 동물 조회
-- =========================================================

-- [방식 A] LEFT JOIN + IS NULL
SELECT a.id, a.name, a.species, a.breed, a.rescued_at
FROM animal a
LEFT JOIN adoption ap ON a.id = ap.animal_id
WHERE ap.id IS NULL
ORDER BY a.rescued_at ASC;

-- [방식 B] NOT EXISTS 서브쿼리
SELECT a.id, a.name, a.species, a.breed, a.rescued_at
FROM animal a
WHERE NOT EXISTS (
    SELECT 1
    FROM adoption ap
    WHERE ap.animal_id = a.id
)
ORDER BY a.rescued_at ASC;

-- =========================================================
-- 보너스 2. 데이터 정합성 깨뜨려 보기 (일부러 FK 에러 유발)
-- 목적: 존재하지 않는 animal_id(999)를 참조해 INSERT 시 FK 제약이 차단하는지 확인
-- =========================================================

-- [실패 테스트] animal 테이블에 id = 999가 없으므로 FOREIGN KEY constraint failed 발생
INSERT INTO adoption (animal_id, adopter_id, adoption_status, adoption_fee, applied_at)
VALUES (999, 1, 'PENDING', 50000, '2026-05-12');

-- =========================================================
-- 보너스 3. 미니 리포트 만들기 (핵심 지표 3개)
-- =========================================================

-- [핵심 지표 1] 동물 종류별 입양 완료율 (%)
SELECT species,
       COUNT(*) AS total_animals,
       SUM(CASE WHEN status = 'ADOPTED' THEN 1 ELSE 0 END) AS adopted_count,
       ROUND(100.0 * SUM(CASE WHEN status = 'ADOPTED' THEN 1 ELSE 0 END) / COUNT(*), 1) AS adoption_rate_pct
FROM animal
GROUP BY species
ORDER BY adoption_rate_pct DESC;

-- [핵심 지표 2] 월별 구조 동물 수 추이
SELECT strftime('%Y-%m', rescued_at) AS rescued_month,
       COUNT(*) AS rescued_count
FROM animal
GROUP BY rescued_month
ORDER BY rescued_month ASC;

-- [핵심 지표 3] 보호 동물별 누적 진료비 vs 입양 책임비 현황 (입양 완료/예약/대기 전체)
SELECT a.id,
       a.name,
       a.species,
       a.status,
       COALESCE(m.total_medical_cost, 0) AS total_medical_cost,
       COALESCE(ap.completed_fee, 0) AS completed_adoption_fee
FROM animal a
LEFT JOIN (
    SELECT animal_id, SUM(cost) AS total_medical_cost
    FROM medical_record
    GROUP BY animal_id
) m ON a.id = m.animal_id
LEFT JOIN (
    SELECT animal_id, SUM(adoption_fee) AS completed_fee
    FROM adoption
    WHERE adoption_status = 'COMPLETED'
    GROUP BY animal_id
) ap ON a.id = ap.animal_id
ORDER BY total_medical_cost DESC, a.id ASC;
