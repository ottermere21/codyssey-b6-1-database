# codyssey-b6-1-database

> **미션**: 정보를 깔끔하게 정리하는 디지털 서랍장 만들기
> **도메인 주제**: 유기동물 입양 센터 데이터베이스 설계 및 SQL 실습

백엔드 프레임워크(Spring/Django/Express 등)와 고급 DB 기능(View, 프로시저, 트리거) 없이, **스키마 설계(PK/FK/제약조건) → 샘플 데이터 입력 → 요구사항 SQL 15개 해결**의 전체 흐름을 SQLite로 구현한 결과물입니다.

---

## 1. 개발 환경 및 제약 사항 준수

* **DB**: `SQLite` (로컬 CLI 실행, macOS 내장 `sqlite3 3.54.0`)
  * DB 선정 배경 및 타 RDBMS 비교는 [CONCEPT.md](./CONCEPT.md) 참고
* **DB 고유 문법 주석 명시**: `PRAGMA foreign_keys = ON;`, `AUTOINCREMENT`, `CURRENT_TIMESTAMP`, `strftime()` 등 SQLite 전용 문법은 각 `.sql` 파일 상단에 주석으로 명시
* **제약 사항**:
  * 백엔드 프레임워크 미사용 (API/화면 구현 없음)
  * View, 프로시저, 트리거 미사용

---

## 2. ERD 다이어그램 및 테이블 설계

![유기동물 입양 센터 ERD](./erd.png)

### 테이블 간 관계 설명

1. **`animal` (1) : `adoption` (N)** — `adoption.animal_id → animal.id`
   * 한 마리의 보호 동물은 여러 번의 입양 신청(예: 반려 후 재신청, 여러 희망자의 동시 신청 등)을 받을 수 있고, 각 입양 신청 기록은 반드시 하나의 보호 동물을 가리킵니다.
2. **`adopter` (1) : `adoption` (N)** — `adoption.adopter_id → adopter.id`
   * 한 명의 입양 희망자는 여러 마리의 동물에 대해 입양을 신청하거나 여러 마리를 입양할 수 있고, 각 입양 신청 기록은 반드시 한 명의 신청자를 가리킵니다.
   * *(결과적으로 `adoption` 테이블이 `animal`과 `adopter` 사이의 다대다(M:N) 관계를 두 개의 1:N 관계로 풀어내는 연결 테이블 역할을 합니다.)*
3. **`animal` (1) : `medical_record` (N)** — `medical_record.animal_id → animal.id`
   * 한 마리의 보호 동물은 예방접종, 건강검진, 중성화 수술 등 여러 건의 진료 기록을 가질 수 있고, 각 진료 기록은 반드시 하나의 보호 동물에 속합니다.

### 제약조건 요약
* **PK**: 4개 테이블 모두 `id` 기본 키 설정 (`INTEGER PRIMARY KEY AUTOINCREMENT`)
* **FK**: 총 3개 외래 키 구성 및 `PRAGMA foreign_keys = ON;`으로 실제 참조 무결성 차단 동작 활성화
* **`NOT NULL`**: `name`, `species`, `email`, `adoption_status`, `checkup_type` 등 필수 컬럼 적용
* **`UNIQUE`**: `adopter.email`, `adopter.phone` 중복 방지 적용
* **`CHECK`**: `age_months >= 0`, `cost >= 0`, `gender IN ('M', 'F')` 등 도메인 값 검증

---

## 3. 제출물 구성 및 미션 요구사항 체크리스트

| 구분 | 내용 | 파일 |
| :--- | :--- | :--- |
| **스키마 생성 SQL** | 4개 테이블 `CREATE TABLE` 및 PK/FK/제약조건 정의 (실행 순서 정리) | [01_schema.sql](../sql/01_schema.sql) |
| **샘플 데이터 SQL** | 부모 테이블부터 순서대로 입력 (`animal` 12행, `adopter` 10행, `adoption` 10행, `medical_record` 13행) | [02_seed_data.sql](../sql/02_seed_data.sql) |
| **핵심 쿼리 15개** | 기본 조회 4, 조인 4(`INNER` 2, `LEFT` 2), 집계 3(`COUNT`/`SUM`/`AVG`+`GROUP BY`), 서브쿼리 1, `UPDATE`/`DELETE` 2, `CREATE INDEX` 1 | [03_queries.sql](../sql/03_queries.sql) |
| **실행 결과 캡처** | 15개 쿼리 전체 SQL문 + 표 형태 실행 결과 텍스트 | [query_results.txt](../results/query_results.txt) |
| **ERD 다이어그램** | 4개 테이블 및 1:N 관계 시각화 이미지 (선택 항목) | [erd.png](./erd.png) |
| **보너스 과제** | ① JOIN vs 서브쿼리 비교, ② FK 에러 테스트, ③ 핵심 지표 3개 미니 리포트 | [04_bonus.sql](../sql/04_bonus.sql) / [bonus_results.txt](../results/bonus_results.txt) / [BONUS_REPORT.md](./BONUS_REPORT.md) |
| **DB 선정 배경** | 주요 RDBMS 비교 및 SQLite 선정 이유 | [CONCEPT.md](./CONCEPT.md) |

---

## 4. 실행 및 검증 방법

프로젝트 루트 디렉터리에서 아래 순서대로 실행하면 DB 생성부터 결과 캡처까지 재현할 수 있습니다.

```bash
# 1. 스키마 생성
sqlite3 animal_adoption.db < sql/01_schema.sql

# 2. 샘플 데이터 입력
sqlite3 animal_adoption.db < sql/02_seed_data.sql

# 3. 핵심 쿼리 15개 실행 및 결과 저장
sqlite3 -box -echo animal_adoption.db < sql/03_queries.sql > results/query_results.txt

# 4. 보너스 과제 실행 (의도적 FK 에러 포함이므로 stderr까지 함께 저장)
sqlite3 -box -echo animal_adoption.db < sql/04_bonus.sql > results/bonus_results.txt 2>&1
```
