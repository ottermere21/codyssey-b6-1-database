-- =========================================================
-- 유기동물 입양 센터 데이터베이스 스키마 (SQLite)
-- =========================================================
-- [DB 고유 문법 명시]
-- 1. PRAGMA foreign_keys = ON;: SQLite는 기본으로 외래 키 제약이 꺼져 있으므로 활성화합니다.
-- 2. INTEGER PRIMARY KEY AUTOINCREMENT: SQLite의 자동 증가 기본 키 문법입니다.
-- 3. CURRENT_TIMESTAMP: SQLite에서 현재 UTC 시각을 기본값으로 넣기 위해 사용합니다.

PRAGMA foreign_keys = ON;

-- 기존 테이블이 있을 경우 참조 역순으로 초기화 : 자식부터 초기화
-- 기본값이 NO ACTION임
-- SQLite에는 DROP TABLE animal CASCADE; 같은 문법 존재X -> 지금처럼 역순으로 DROP
-- CREATE할 때, ON DELETE CASCADE는 가능
DROP TABLE IF EXISTS medical_record;
DROP TABLE IF EXISTS adoption;
DROP TABLE IF EXISTS adopter;
DROP TABLE IF EXISTS animal;

-- PK에 NOT NULL X?
-- PK는 NOT NULL + UNIQUE 자동 포함

-- 1. 보호 중인 유기동물 테이블
CREATE TABLE animal (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,                                                -- 동물 고유 번호 (PK, 자동 증가)
    name        TEXT    NOT NULL,                                                                 -- 동물 이름 (필수)
    species     TEXT    NOT NULL,                                                                 -- 동물 종류 (예: 강아지, 고양이, 토끼)
    breed       TEXT    NOT NULL,                                                                 -- 품종 (예: 말티즈, 코리안숏헤어)
    age_months  INTEGER NOT NULL CHECK (age_months >= 0),                                         -- 나이(개월 수, 0 이상만 허용)
    gender      TEXT    NOT NULL CHECK (gender IN ('M', 'F')),                                    -- 성별 ('M': 수컷, 'F': 암컷)
    neutered    INTEGER NOT NULL DEFAULT 0 CHECK (neutered IN (0, 1)),                            -- 중성화 여부 (0: 미완료, 1: 완료, 기본값 0)
    status      TEXT    NOT NULL DEFAULT 'WAITING' CHECK (status IN ('WAITING', 'RESERVED', 'ADOPTED')), -- 보호 상태 (대기/예약/입양완료, 기본값 WAITING)
    rescued_at  DATE    NOT NULL                                                                  -- 구조일 (YYYY-MM-DD)
);

-- 2. 입양 희망자(보호자) 테이블
-- 한 사람이 여러번 입양할 수 있지않나? 
-- 이 테이블은 한 사람에 대한 정보 기록. 신청 이력인 adoption 테이블에서 여러번 가능
CREATE TABLE adopter (
    id                  INTEGER  PRIMARY KEY AUTOINCREMENT,                                       -- 입양 희망자 고유 번호 (PK, 자동 증가)
    name                TEXT     NOT NULL,                                                        -- 신청자 이름 (필수)
    email               TEXT     NOT NULL UNIQUE,                                                 -- 이메일 (필수, 중복 불가)
    phone               TEXT     NOT NULL UNIQUE,                                                 -- 연락처 (필수, 중복 불가)
    housing_type        TEXT     NOT NULL,                                                        -- 주거 형태 (예: 아파트, 빌라, 단독주택, 오피스텔)
    has_pet_experience  INTEGER  NOT NULL DEFAULT 0 CHECK (has_pet_experience IN (0, 1)),         -- 반려동물 양육 경험 여부 (0: 없음, 1: 있음, 기본값 0)
    created_at          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP                                 -- 가입/등록 일시 (기본값: 현재 UTC 시각)
);

-- FK가 1개 일 때는 컬럼 뒤에 바로 REFERENCES animal(id) 이런 식 가능
-- 2개 이상이면 지금처럼 밑에 따로 붙여야 함

-- 3. 입양 신청 및 완료 기록 테이블 (animal 1:N adoption, adopter 1:N adoption)
CREATE TABLE adoption (
    id               INTEGER PRIMARY KEY AUTOINCREMENT,                                           -- 입양 신청 고유 번호 (PK, 자동 증가)
    animal_id        INTEGER NOT NULL,                                                            -- 신청 대상 동물 ID (animal.id 참조 FK)
    adopter_id       INTEGER NOT NULL,                                                            -- 입양 신청자 ID (adopter.id 참조 FK)
    adoption_status  TEXT    NOT NULL DEFAULT 'PENDING' CHECK (adoption_status IN ('PENDING', 'APPROVED', 'REJECTED', 'COMPLETED')), -- 신청 진행 상태 (대기/승인/반려/완료)
    adoption_fee     INTEGER NOT NULL DEFAULT 0 CHECK (adoption_fee >= 0),                        -- 입양 책임비(원, 0 이상만 허용)
    applied_at       DATE    NOT NULL,                                                            -- 입양 신청일 (YYYY-MM-DD)
    adopted_at       DATE,                                                                        -- 입양 완료일 (미완료 시 NULL 허용)
    FOREIGN KEY (animal_id)  REFERENCES animal(id),                                               -- animal 테이블과 1:N 관계 연결
    FOREIGN KEY (adopter_id) REFERENCES adopter(id)                                               -- adopter 테이블과 1:N 관계 연결
);

-- 4. 예방접종 및 진료 기록 테이블 (animal 1:N medical_record)
CREATE TABLE medical_record (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,                                              -- 진료 기록 고유 번호 (PK, 자동 증가)
    animal_id     INTEGER NOT NULL,                                                               -- 진료받은 동물 ID (animal.id 참조 FK)
    checkup_type  TEXT    NOT NULL,                                                               -- 진료/접종 항목 (예: 종합백신 1차, 중성화 수술)
    cost          INTEGER NOT NULL DEFAULT 0 CHECK (cost >= 0),                                   -- 진료비(원, 0 이상만 허용)
    vet_name      TEXT    NOT NULL,                                                               -- 담당 수의사 이름
    treated_at    DATE    NOT NULL,                                                               -- 진료일 (YYYY-MM-DD)
    FOREIGN KEY (animal_id) REFERENCES animal(id)                                                 -- animal 테이블과 1:N 관계 연결
);
