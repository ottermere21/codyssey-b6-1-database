# Codyssey-B6-1: 정보를 깔끔하게 정리하는 디지털 서랍장 만들기

백엔드 프레임워크(Spring/Django/Express 등)와 고급 DB 기능(View, 프로시저, 트리거) 없이, **도메인 모델링(PK/FK/제약조건) → 샘플 데이터 입력(`INSERT`) → 요구사항 SQL 15개 해결**의 전체 흐름을 SQLite로 구현한 결과물입니다.

---

## 1. 개발 환경 및 제약 사항 준수

* **DB**: `SQLite` (로컬 CLI 실행, macOS 내장 `sqlite3 3.54.0`)
  * 타 RDBMS 비교 및 SQLite 선정 이유는 [CONCEPT.md](./CONCEPT.md) 참고
* **DB 고유 문법 주석 명시**: `PRAGMA foreign_keys = ON;`, `AUTOINCREMENT`, `CURRENT_TIMESTAMP`, `PRAGMA index_list`, `strftime()` 등 SQLite 전용 문법은 각 `.sql` 파일 상단/해당 라인에 주석으로 명시
* **제약 사항**:
  * 백엔드 프레임워크(Spring/Django/Express 등) 미사용
  * 뷰(View), 프로시저, 트리거 등 고급 기능 미사용
  * 과도한 정규화 대신 관계가 자연스럽고 쿼리가 잘 나오는 4개 테이블 구조 유지

---

## 2. 데이터 모델(스키마) 및 ERD

![유기동물 입양 센터 ERD](./erd.png)

### 테이블 간 관계 설명 (1:N)

1. **`animal` (1) : `adoption` (N)** — `adoption.animal_id → animal.id`
   * 한 마리의 보호 동물은 여러 번의 입양 신청(반려 후 재신청, 여러 희망자의 동시 신청 등)을 받을 수 있고, 각 입양 신청 기록은 반드시 하나의 보호 동물을 가리킵니다.
2. **`adopter` (1) : `adoption` (N)** — `adoption.adopter_id → adopter.id`
   * 한 명의 입양 희망자는 여러 마리의 동물에 대해 입양을 신청하거나 여러 마리를 입양할 수 있고, 각 입양 신청 기록은 반드시 한 명의 신청자를 가리킵니다.
   * *(결과적으로 `adoption` 테이블이 `animal`과 `adopter` 사이의 다대다(M:N) 관계를 두 개의 1:N 관계로 풀어내는 연결 테이블 역할을 합니다.)*
3. **`animal` (1) : `medical_record` (N)** — `medical_record.animal_id → animal.id`
   * 한 마리의 보호 동물은 예방접종, 건강검진, 중성화 수술 등 여러 건의 진료 기록을 가질 수 있고, 각 진료 기록은 반드시 하나의 보호 동물에 속합니다.

### 제약조건 적용 현황
* **PK**: 4개 테이블 모두 `id` 기본 키 설정 (`INTEGER PRIMARY KEY AUTOINCREMENT`)
* **FK**: 총 3개 외래 키 구성 및 `PRAGMA foreign_keys = ON;`으로 실제 참조 무결성 차단 동작 활성화
* **`NOT NULL`**: `name`, `species`, `email`, `adoption_status`, `checkup_type` 등 필수 컬럼 적용
* **`UNIQUE`**: `adopter.email`, `adopter.phone` 중복 방지 적용
* **`CHECK`**: `age_months >= 0`, `cost >= 0`, `gender IN ('M', 'F')`, `status IN ('WAITING', 'RESERVED', 'ADOPTED')` 등 도메인 값 검증

---

## 3. 제출물 구성 및 미션 요구사항 체크리스트

| 제출 항목 | 구현 내용 | 파일 |
| :--- | :--- | :--- |
| **스키마 생성 SQL (1개)** | 4개 테이블 `CREATE TABLE` 및 PK/FK/제약조건 (역순 초기화 포함) | [01_schema.sql](../sql/01_schema.sql) |
| **샘플 데이터 SQL (1개)** | 부모 테이블부터 순서대로 입력 (`animal` 12행, `adopter` 10행, `adoption` 10행, `medical_record` 13행) | [02_seed_data.sql](../sql/02_seed_data.sql) |
| **핵심 쿼리 15개 (1개)** | 각 쿼리별 1줄 설명 주석 포함 (상세 구성은 아래 표 참고) | [03_queries.sql](../sql/03_queries.sql) |
| **실행 결과 캡처 (폴더)** | 15개 쿼리 및 보너스 쿼리 전체 SQL + 표 형태 결과 텍스트 | [query_results.txt](../results/query_results.txt) / [bonus_results.txt](../results/bonus_results.txt) |
| **ERD 다이어그램 (선택)** | 4개 테이블 및 1:N 관계 시각화 이미지 | [erd.png](./erd.png) |
| **보너스 과제 (선택)** | ① `LEFT JOIN` vs `NOT EXISTS` 비교, ② FK 에러 유발·해결, ③ 핵심 지표 3개 | [04_bonus.sql](../sql/04_bonus.sql) / [BONUS_REPORT.md](./BONUS_REPORT.md) |

### 핵심 SQL 쿼리 15개 상세 목록 ([03_queries.sql](../sql/03_queries.sql))

| # | 범주 | 쿼리 설명 | SQL | 실행 결과 |
| :-: | :--- | :--- | :---: | :---: |
| 1 | 기본 조회 | 입양 대기 중인 강아지를 어린 나이순으로 조회 (`WHERE`, `ORDER BY`) | [L10-L17](../sql/03_queries.sql#L10-L17) | [결과 1](../results/query_results.txt#L10-L23) |
| 2 | 기본 조회 | 입양 대기 중인 동물 중 최근 구조 상위 5마리 조회 (`LIMIT`) | [L19-L26](../sql/03_queries.sql#L19-L26) | [결과 2](../results/query_results.txt#L25-L41) |
| 3 | 기본 조회 | 반려동물 양육 경험이 있는 입양 희망자 이름순 조회 | [L28-L34](../sql/03_queries.sql#L28-L34) | [결과 3](../results/query_results.txt#L43-L59) |
| 4 | 기본 조회 | 진료비 50,000원 이상 고액 진료 기록 비용순 조회 | [L36-L42](../sql/03_queries.sql#L36-L42) | [결과 4](../results/query_results.txt#L61-L77) |
| 5 | 조인 (`INNER`) | 입양 신청/완료된 동물과 신청자·책임비·상태 3중 조인 조회 | [L44-L57](../sql/03_queries.sql#L44-L57) | [결과 5](../results/query_results.txt#L79-L106) |
| 6 | 조인 (`INNER`) | 진료 기록이 있는 동물의 이름·종류·진료 항목·비용 조회 | [L59-L70](../sql/03_queries.sql#L59-L70) | [결과 6](../results/query_results.txt#L108-L136) |
| 7 | 조인 (`LEFT`) | 모든 보호 동물의 입양 신청 현황 조회 (미신청 동물 포함) | [L72-L83](../sql/03_queries.sql#L72-L83) | [결과 7](../results/query_results.txt#L138-L166) |
| 8 | 조인 (`LEFT`) | 모든 보호 동물의 진료 횟수와 총 진료비 조회 (미진료 포함) | [L85-L96](../sql/03_queries.sql#L85-L96) | [결과 8](../results/query_results.txt#L168-L195) |
| 9 | 집계 (`GROUP BY`) | 동물 종류(`species`)별 보호 마릿수(`COUNT`)와 평균 나이(`AVG`) | [L98-L106](../sql/03_queries.sql#L98-L106) | [결과 9](../results/query_results.txt#L197-L212) |
| 10 | 집계 (`GROUP BY`) | 수의사별 진료 건수(`COUNT`), 총 진료비(`SUM`), 평균 진료비(`AVG`) | [L108-L117](../sql/03_queries.sql#L108-L117) | [결과 10](../results/query_results.txt#L214-L230) |
| 11 | 집계 (`GROUP BY`) | 입양 상태(`adoption_status`)별 신청 건수(`COUNT`)와 책임비 합계(`SUM`) | [L119-L127](../sql/03_queries.sql#L119-L127) | [결과 11](../results/query_results.txt#L232-L248) |
| 12 | 서브쿼리 | 아직 입양 신청을 한 번도 못 받은 보호 동물 조회 (`NOT IN`) | [L129-L138](../sql/03_queries.sql#L129-L138) | [결과 12](../results/query_results.txt#L250-L266) |
| 13 | 수정 (`UPDATE`) | 입양 승인(`APPROVED`)된 치즈의 입양 완료(`COMPLETED`/`ADOPTED`) 처리 | [L140-L157](../sql/03_queries.sql#L140-L157) | [결과 13](../results/query_results.txt#L268-L290) |
| 14 | 삭제 (`DELETE`) | 반려(`REJECTED`)된 입양 신청 기록 삭제 및 잔여 목록 확인 | [L159-L168](../sql/03_queries.sql#L159-L168) | [결과 14](../results/query_results.txt#L292-L313) |
| 15 | 인덱스 (`CREATE INDEX`) | `adoption(animal_id)` 인덱스 생성 및 적용 이유 1줄 명시 | [L170-L176](../sql/03_queries.sql#L170-L176) | [결과 15](../results/query_results.txt#L315-L326) |

---

## 4. 과제 목표 핵심 정리

### 1) 데이터베이스가 엑셀과 다른 점과 테이블을 나누는 이유
| 비교 항목 | 엑셀 (스프레드시트) | 관계형 데이터베이스 (DB) |
| :--- | :--- | :--- |
| **데이터 규칙 & 무결성** | 자유롭게 값을 입력할 수 있어 오타나 존재하지 않는 ID 입력을 막기 어려움 | `NOT NULL`, `UNIQUE`, `CHECK`, `FK` 제약조건으로 잘못된 데이터 입력 자체를 차단 |
| **테이블 구조 & 중복** | 보통 한 시트에 데이터를 몰아 적어 같은 사람·상품 정보가 행마다 중복됨 | `adopter`와 `adoption`처럼 역할별로 테이블을 분리해 사람 정보는 `UNIQUE`로 1번만 저장 |
| **수정 일관성** | 연락처 등이 바뀌면 중복된 여러 행을 일일이 찾아 고쳐야 함 | 부모 테이블(`adopter`)에서 한 곳만 수정하면 `FK`로 연결된 모든 신청 이력에 일관되게 반영 |
| **관계 표현** | 시트 간 연결이 느슨해 수식(`VLOOKUP` 등)이 깨지기 쉬움 | `PK`/`FK`로 `1:N` 관계를 명시적으로 연결하고 `JOIN`으로 안전하게 결합 조회 |

### 2) PK/FK의 역할과 1:N 관계 연결 방식
* **`PK` (기본 키)**: 테이블 내 각 행을 유일하게 식별하는 고유 번호입니다(`NOT NULL` + `UNIQUE`). 예: `animal.id`, `adopter.id`.
* **`FK` (외래 키)**: 다른 테이블의 `PK`를 참조해 테이블 간 관계를 맺고, 부모 테이블에 없는 값이 들어오는 것을 막습니다(`PRAGMA foreign_keys = ON;`).
* **1:N 관계 연결**: 부모(`1`)의 `id`를 자식(`N`)이 FK로 가집니다. 예: 한 마리의 동물(`animal.id`)이 여러 진료 기록(`medical_record.animal_id`)이나 여러 입양 신청(`adoption.animal_id`)과 연결됩니다.

### 3) `SELECT` / `INSERT` / `UPDATE` / `DELETE`의 사용 시점
* **`SELECT`**: 저장된 데이터를 조건(`WHERE`)·정렬(`ORDER BY`)·개수 제한(`LIMIT`)에 맞춰 조회할 때 사용합니다.
  ```sql
  SELECT name, breed, age_months FROM animal
  WHERE status = 'WAITING' ORDER BY age_months ASC;
  ```
* **`INSERT`**: 새로운 동물 구조 등록, 입양 희망자 가입, 신청서 접수 등 새 행을 추가할 때 사용합니다. (FK 무결성 때문에 반드시 **부모 테이블 → 자식 테이블** 순서로 입력)
  ```sql
  INSERT INTO animal (name, species, breed, age_months, gender, rescued_at)
  VALUES ('밤비', '강아지', '시바견', 12, 'M', '2026-05-15');
  ```
* **`UPDATE`**: 입양 승인(`APPROVED`) 후 상태와 완료일(`adopted_at`)을 `COMPLETED` / `ADOPTED`로 바꾸는 등 기존 행의 값을 변경할 때 사용합니다.
  ```sql
  UPDATE adoption
  SET adoption_status = 'COMPLETED', adopted_at = '2026-05-10'
  WHERE animal_id = 4 AND adoption_status = 'APPROVED';
  ```
* **`DELETE`**: 반려(`REJECTED`)된 입양 신청 기록을 정리하는 등 더 이상 유지하지 않을 행을 삭제할 때 사용합니다. (자식이 참조 중인 부모 행은 FK 제약에 의해 삭제가 차단됨)
  ```sql
  DELETE FROM adoption
  WHERE adoption_status = 'REJECTED';
  ```


### 4) `JOIN`과 `GROUP BY`로 연결된 데이터를 한 번에 뽑는 방법

![INNER JOIN과 LEFT JOIN 비교](./join_example.png)

* **`JOIN` (테이블 가로 결합)**: FK로 나뉜 테이블을 하나로 이어 붙여 조회합니다.
  * `INNER JOIN`: 양쪽에 모두 매칭되는 데이터만 조회 (예: 입양 신청된 동물 + 신청자 이름 함께 보기)
  * `LEFT JOIN`: 왼쪽 테이블을 모두 유지하며 조회 (예: 아직 입양 신청이나 진료 기록이 0건인 `하늘` 같은 동물까지 빠짐없이 확인)
* **`GROUP BY` (그룹별 요약 집계)**: 특정 컬럼(`species`, `vet_name`, `adoption_status`)을 기준으로 행을 묶은 뒤 `COUNT`, `SUM`, `AVG`로 건수·합계·평균을 한 번의 쿼리로 계산합니다.

![GROUP BY 동작 원리](./group_by_example.png)

### 5) 실무에서 흔한 요구(검색 / 정렬 / 집계 / 랭킹) 해결 패턴
* **검색·필터링**: `WHERE` 조건을 조합해 원하는 대상만 추출
  ```sql
  SELECT name, breed, age_months FROM animal
  WHERE status = 'WAITING' AND species = '강아지';
  ```
* **정렬·랭킹(TOP N)**: `ORDER BY`와 `LIMIT`으로 최신순·상위 목록 도출
  ```sql
  SELECT name, rescued_at FROM animal
  WHERE status = 'WAITING'
  ORDER BY rescued_at DESC LIMIT 5;
  ```
* **그룹별 집계**: `GROUP BY`와 `COUNT`·`SUM`·`AVG`로 통계 계산
  ```sql
  SELECT vet_name, COUNT(*) AS cnt, SUM(cost) AS total_cost
  FROM medical_record
  GROUP BY vet_name;
  ```
* **미처리 대상 찾기**: `LEFT JOIN ... IS NULL` 또는 `NOT IN` 서브쿼리로 신청 이력이 없는 동물 탐색
  ```sql
  SELECT id, name FROM animal
  WHERE id NOT IN (SELECT DISTINCT animal_id FROM adoption);
  ```

### 6) NOT IN , NOT EXISTS
* ** `NOT IN` **: 안쪽 쿼리가 먼저 값 목록을 다 뽑아두고, 내 id가 그 목록에 없는지 비교
  ```sql
  -- 1) 먼저 (1, 2, 4, 5, 7, 8, 10) 목록을 만들고
  -- 2) a.id가 여기에 없는 동물만 남김
  WHERE a.id NOT IN (SELECT DISTINCT animal_id FROM adoption)
  ```
* ** `NOT EXISTS` **: 바깥쪽 animal을 1마리씩 꺼내서, 안쪽 쿼리에 넣어 "이 동물 신청 기록이 1건이라도 있나?"를 매번 검사
  ```sql
  -- 각 동물마다 "너 입양 기록 있니?"라고 물어보는 방식
  SELECT a.name 
  FROM animal a
  WHERE NOT EXISTS (
      SELECT 1 
      FROM adoption ad 
      WHERE ad.animal_id = a.id
  );
  ```

### 7) 인덱스가 필요한 이유와 적용하기 좋은 컬럼
* **필요성**: 데이터가 수십만 건으로 늘어나면 조건에 맞는 행을 찾기 위해 테이블 전체를 처음부터 끝까지 읽는 **Full Table Scan**이 발생해 느려집니다. 인덱스는 책의 찾아보기(색인)처럼 별도의 정렬된 구조를 만들어 탐색 속도를 높입니다. (단, `INSERT`/`UPDATE`/`DELETE` 시 인덱스도 함께 갱신해야 하므로 꼭 필요한 컬럼에만 생성)
* **적용하기 좋은 컬럼**: `WHERE` 조건이나 `JOIN` 연결에 자주 쓰이고 값의 중복도가 낮은(카디널리티가 높은) 컬럼이 적합합니다. 반대로 `animal.gender` (`'M'`, `'F'` 2가지뿐)처럼 값의 종류가 너무 적은 컬럼은 인덱스를 걸어도 효과가 적습니다.
* **구체적 예시 (`idx_adoption_animal_id`)**:
  ```sql
  CREATE INDEX idx_adoption_animal_id ON adoption(animal_id);

  -- 특정 동물(animal_id = 5)의 입양 신청 이력 조회 또는 animal 테이블과 JOIN 시 활용
  SELECT * FROM adoption WHERE animal_id = 5;
  ```
  * **인덱스 없을 때**: `adoption` 테이블의 1행부터 마지막 행까지 전부 확인하며 `animal_id = 5`를 찾음
  * **인덱스 있을 때**: 정렬된 인덱스(`idx_adoption_animal_id`)에서 `5`의 위치를 바로 찾아 해당 행만 즉시 읽어옴

---

## 5. 실행 및 검증 방법

프로젝트 루트 디렉터리에서 실행하면 DB 생성부터 결과 캡처까지 재현할 수 있습니다.

* **`-box`**: 쿼리 실행 결과를 `5|보리|말티즈` 같은 기본 텍스트 대신 선(`╭───┬───╮`)으로 그려진 표(박스) 형태로 깔끔하게 출력
* **`-echo`**: 결과만 출력하지 않고 방금 실행한 SQL 문장(주석 포함)도 결과 바로 위에 그대로 같이 출력

### 한 번에 실행하기 (다른 맥북에서 바로 복사·실행)

macOS에는 `sqlite3`가 기본 내장되어 있으므로, 저장소를 클론한 뒤 프로젝트 루트에서 아래 명령어를 그대로 복사해 실행하면 DB 초기화부터 결과 생성·행 수 확인까지 한 번에 재현됩니다.

```bash
mkdir -p results && rm -f animal_adoption.db && \
sqlite3 animal_adoption.db < sql/01_schema.sql && \
sqlite3 animal_adoption.db < sql/02_seed_data.sql && \
sqlite3 -box -echo animal_adoption.db < sql/03_queries.sql > results/query_results.txt && \
sqlite3 -box -echo animal_adoption.db < sql/04_bonus.sql > results/bonus_results.txt 2>&1; \
sqlite3 -box animal_adoption.db "SELECT 'animal' AS tbl, COUNT(*) AS cnt FROM animal UNION ALL SELECT 'adopter', COUNT(*) FROM adopter UNION ALL SELECT 'adoption', COUNT(*) FROM adoption UNION ALL SELECT 'medical_record', COUNT(*) FROM medical_record;"
```

### 단계별 수동 실행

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

