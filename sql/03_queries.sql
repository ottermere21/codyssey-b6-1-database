-- =========================================================
-- 유기동물 입양 센터 핵심 SQL 쿼리 15개 (SQLite)
-- =========================================================
-- [DB 고유 문법 명시]
-- PRAGMA foreign_keys = ON;: SQLite 외래 키 무결성 검증 활성화

PRAGMA foreign_keys = ON;

-- ---------------------------------------------------------
-- [기본 조회 1] 입양 대기 중인 강아지를 어린 나이순(개월 수 오름차순)으로 조회
-- ---------------------------------------------------------
SELECT id, name, breed, age_months, gender, rescued_at
FROM animal
WHERE status = 'WAITING'
  AND species = '강아지'
ORDER BY age_months ASC;

-- ---------------------------------------------------------
-- [기본 조회 2] 입양 대기 중인 동물 중 가장 최근에 구조된 상위 5마리 조회
-- ---------------------------------------------------------
SELECT id, name, species, breed, rescued_at
FROM animal
WHERE status = 'WAITING'
ORDER BY rescued_at DESC
LIMIT 5;

-- ---------------------------------------------------------
-- [기본 조회 3] 반려동물 양육 경험이 있는 입양 희망자 목록을 이름순으로 조회
-- ---------------------------------------------------------
SELECT id, name, email, housing_type, created_at
FROM adopter
WHERE has_pet_experience = 1
ORDER BY name ASC;

-- ---------------------------------------------------------
-- [기본 조회 4] 진료비가 50,000원 이상인 고액 진료 기록을 비용이 높은 순으로 조회
-- ---------------------------------------------------------
SELECT id, animal_id, checkup_type, cost, vet_name, treated_at
FROM medical_record
WHERE cost >= 50000
ORDER BY cost DESC;

-- ---------------------------------------------------------
-- [조인 1 - INNER JOIN] 입양 신청/완료된 동물과 신청자 이름, 책임비, 진행 상태 조회
-- ---------------------------------------------------------
SELECT ap.id AS adoption_id,
       a.name AS animal_name,
       a.species,
       ad.name AS adopter_name,
       ap.adoption_status,
       ap.adoption_fee,
       ap.applied_at
FROM adoption ap
INNER JOIN animal a ON ap.animal_id = a.id
INNER JOIN adopter ad ON ap.adopter_id = ad.id
ORDER BY ap.applied_at DESC;

-- ---------------------------------------------------------
-- [조인 2 - INNER JOIN] 진료 기록이 있는 동물의 이름, 종류, 진료 항목, 비용 조회
-- ---------------------------------------------------------
SELECT a.name AS animal_name,
       a.species,
       m.checkup_type,
       m.cost,
       m.vet_name,
       m.treated_at
FROM medical_record m
INNER JOIN animal a ON m.animal_id = a.id
ORDER BY m.treated_at DESC;

-- ---------------------------------------------------------
-- [조인 3 - LEFT JOIN] 모든 보호 동물의 입양 신청 현황 조회 (신청 이력이 없는 동물 포함)
-- ---------------------------------------------------------
SELECT a.id AS animal_id,
       a.name AS animal_name,
       a.species,
       a.status AS animal_status,
       ap.adoption_status,
       ap.applied_at
FROM animal a
LEFT JOIN adoption ap ON a.id = ap.animal_id
ORDER BY a.id ASC;

-- ---------------------------------------------------------
-- [조인 4 - LEFT JOIN] 모든 보호 동물의 진료 횟수와 총 진료비 조회 (진료 기록 없는 동물 포함)
-- ---------------------------------------------------------
SELECT a.id AS animal_id,
       a.name AS animal_name,
       a.species,
       COUNT(m.id) AS checkup_count,
       COALESCE(SUM(m.cost), 0) AS total_medical_cost
FROM animal a
LEFT JOIN medical_record m ON a.id = m.animal_id
GROUP BY a.id, a.name, a.species
ORDER BY total_medical_cost DESC, a.id ASC;

-- ---------------------------------------------------------
-- [집계 1] 동물 종류(species)별 보호 마릿수와 평균 나이(개월 수) 집계
-- ---------------------------------------------------------
SELECT species,
       COUNT(*) AS animal_count,
       ROUND(AVG(age_months), 1) AS avg_age_months
FROM animal
GROUP BY species
ORDER BY animal_count DESC;

-- ---------------------------------------------------------
-- [집계 2] 수의사별 진료 건수, 총 진료비, 평균 진료비 집계
-- ---------------------------------------------------------
SELECT vet_name,
       COUNT(*) AS treatment_count,
       SUM(cost) AS total_cost,
       ROUND(AVG(cost), 0) AS avg_cost
FROM medical_record
GROUP BY vet_name
ORDER BY total_cost DESC;

-- ---------------------------------------------------------
-- [집계 3] 입양 상태(adoption_status)별 신청 건수와 책임비 합계 집계
-- ---------------------------------------------------------
SELECT adoption_status,
       COUNT(*) AS request_count,
       SUM(adoption_fee) AS total_fee
FROM adoption
GROUP BY adoption_status
ORDER BY request_count DESC;

-- ---------------------------------------------------------
-- [서브쿼리 1] 아직 단 한 번도 입양 신청을 받지 못한 보호 동물 조회
-- ---------------------------------------------------------
SELECT id, name, species, breed, age_months, rescued_at
FROM animal
WHERE id NOT IN (
    SELECT DISTINCT animal_id
    FROM adoption
)
ORDER BY rescued_at ASC;

-- ---------------------------------------------------------
-- [수정 - UPDATE] 입양 승인(APPROVED) 상태인 치즈(animal_id = 4)의 입양을 최종 완료(COMPLETED) 처리
-- ---------------------------------------------------------
UPDATE adoption
SET adoption_status = 'COMPLETED',
    adopted_at = '2026-05-10'
WHERE animal_id = 4
  AND adoption_status = 'APPROVED';

UPDATE animal
SET status = 'ADOPTED'
WHERE id = 4;

-- 수정 결과 확인
SELECT a.id, a.name, a.status, ap.adoption_status, ap.adopted_at
FROM animal a
INNER JOIN adoption ap ON a.id = ap.animal_id
WHERE a.id = 4;

-- ---------------------------------------------------------
-- [삭제 - DELETE] 반려(REJECTED)된 입양 신청 기록을 정리하여 삭제
-- ---------------------------------------------------------
DELETE FROM adoption
WHERE adoption_status = 'REJECTED';

-- 삭제 후 남은 입양 신청 건수 및 목록 확인
SELECT id, animal_id, adopter_id, adoption_status, applied_at
FROM adoption
ORDER BY id ASC;

-- ---------------------------------------------------------
-- [인덱스 - CREATE INDEX] 입양 신청 테이블의 animal_id 컬럼에 인덱스 생성
-- 적용 이유: 특정 동물의 입양 신청 이력을 조회하거나 animal 테이블과 JOIN할 때 전체 테이블 스캔을 줄여 조회 속도를 높이기 위함
-- ---------------------------------------------------------
CREATE INDEX idx_adoption_animal_id ON adoption(animal_id);

-- 생성된 인덱스 목록 확인 (SQLite 고유 문법: PRAGMA index_list)
PRAGMA index_list('adoption');
