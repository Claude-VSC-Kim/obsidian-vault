---
created: 2026-11-27
tags: [emr, hl7, fhir, cda, healthcare, interoperability, hipaa]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# EMR 이종 DB 데이터 교환 — HL7 v2·FHIR R4·CDA & 의료 데이터 통합

- 상위 카테고리: [[backend]]
- 관련: [[통신 프로토콜 선택 가이드]], [[로봇 SDK·브리지 패턴]], [[DB 동기화·CDC·이벤트 브로커]]
- 조사 시점: 2026-11-27

## 1. HL7 v2 vs FHIR R4 vs CDA 비교

### 포맷·직렬화·용도 비교표

| 차원 | HL7 v2 | CDA (HL7 v3 기반) | FHIR R4 |
|------|--------|-------------------|---------|
| **패러다임** | 이벤트 기반, 포인트-투-포인트 메시징 | 모델 주도, 문서 지향 | 자원 지향, RESTful API 서비스 |
| **데이터 모델** | 암시적, 세그먼트 기반 (MSH, PID, PV1...) | 보편적 객체 모델 (RIM) | 모듈화, 세분화된 자원 (Patient, Observation...) |
| **직렬화** | ER7 (파이프 `\|` + carets `^` 구분 텍스트) | XML | JSON, XML, RDF(Turtle) — 공식 스펙 모두 지원 |
| **전송 프로토콜** | MLLP over TCP/IP | HTTP, SMTP 등 다양 | HTTPS (REST) |
| **교환 단위** | 메시지 (이벤트) | 문서 (Clinical Document) | 자원 (Resource) |
| **아키텍처** | 긴밀 결합, 상태 유지 연결 | 느슨한 결합 | 느슨한 결합, 무상태 (stateless) |
| **확장성** | 비공식 (Z-segments) | 공식적이지만 경직적 (RIM 제약) | 공식적 + 유연 (Profiles, Extensions) |
| **구현 난이도** | 중간 (전문 지식 필요) | 매우 높음 (RIM/XML 전문성) | 낮음 (표준 웹 기술) |
| **주요 용도** | 레거시 시스템 간 실시간 이벤트 (ADT, Lab, Orders) | 임상 문서 교환 (퇴원 요약, C-CDA) | 웹/모바일 앱, 현대적 시스템 통합, API |

출처: [CSBJ 2025](https://pmc.ncbi.nlm.nih.gov/articles/PMC13438035/) · [FHIR R4 Comparison-v2](https://hl7.org/fhir/R4/comparison-v2.html) · [FHIR R4 Comparison-cda](https://hl7.org/fhir/R4/comparison-cda.html)

### IHE 프로파일과의 관계

IHE(Integrating the Healthcare Enterprise)는 자체 데이터 포맷을 만들지 않고, 기존 표준(HL7 v2, FHIR, DICOM)을 **특정 워크플로에 어떻게 적용할지** 정의하는 Integration Profiles를 제공합니다.

- **XDS.b / XCA**: CDA 문서 기반의 병원 간 문서 공유(레지스트리 + 저장소 아키텍처)
- **MHD (Mobile Access to Health Documents)**: FHIR R4 기반의 모바일 문서 접근 — 2026년 10월 개정판에서 FHIR R4 지원을 명시
- **ITI TF Appendix Z**: FHIR 구현 가이드(XDS CXi → FHIR Identifier 매핑 등)
- **ATNA (Audit Trail and Node Authentication)**: 모든 IHE 프로필의 보안 기반 — 노드 인증, 사용자 인증, 감사 로그, TLS 암호화
- **SWF (Scheduled Workflow)**: 영상 워크플로 — HL7 v2(주문/결과) + DICOM(이미지) 조합

출처: [IHE ITI Domain](https://profiles.ihe.net/ITI/) · [IHE ATNA Profile](https://profiles.ihe.net/ITI/TF/Volume1/ch-9.html)

### FHIR가 v2/CDA를 대체하는가? 공존하는가?

**결론: 공존 + 점진적 전환.**

- **[사실]** 2026년 Firely "State of FHIR" 보고서: R4가 여전히 메인 표준(36%)이지만 비율 하락 중, R5가 8%로 상승. 81%의 국가가 FHIR를 최소 일부 국가 용도로 사용. ([Firely report](https://fire.ly/2026-state-of-fhir-report/))
- **[사실]** 미국 ONC HTI-1 및 CMS-0057-F 연방 규제 모두 FHIR R4 기반. R5는 아직 규제에 미반영. ([mindbowser](https://www.mindbowser.com/fhir-r4-vs-r5/))
- **[사실]** HL7 v2는 2026년에도 미국 병원의 ~85% 실시간 임상 메시지에서 사용(Mirth Support 추정). ([mirth.support](https://mirth.support/hl7-integration-guide))
- **[사실]** FHIR 스펙 자체가 "v2 메시징 패러다임을 FHIR Message로 재현"하는 섹션을 포함 — 완전 대체가 아닌 보완.
- **[사실]** 학술 논문(CSBJ 2025): "CDA는 인증된 문서 교환, FHIR는 세분화·모듈화·실시간 접근 — 상호보완적". ([science.org](https://www.science.org/doi/10.34133/csbj.0168))

**한국 맥락:**
- **[사실]** 2025년 1월 1일부터 한국 EMR 2주기 인증제 시행 — 상호운용성 기준 강화, 진료정보교류·건강정보고속도로 연계 필수. ([보건복지부](https://www.mohw.go.kr/board.es?mid=a10503000000&bid=0027&act=view&list_no=1484146))
- **[사실]** 한국보건의료정보원: FHIR 기반 'KR Core' 한국형 핵심교류데이터 전송표준 시범사업 착수. ([KHIS](https://www.khis.kr/board.es?mid=a10315000000&bid=0038&list_no=2595&act=view))

## 2. HL7/FHIR 메시지 직렬화 방식

### FHIR 공식 직렬화 포맷

FHIR R4 스펙 §2.6 "Resource Formats" (Normative):
- **JSON** (`application/fhir+json`) — RFC 8259 기반, UTF-8
- **XML** (`application/fhir+xml`) — 네임스페이스 기반
- **RDF/Turtle** (`application/fhir+turtle`)
- **ND-JSON** (Newline Delimited JSON) — Bulk Data API용

서버는 CapabilityStatement에서 지원 포맷을 선언해야 하며, 상호운용성을 위해 XML과 JSON 둘 다를 SHOULD 지원.

출처: [FHIR R4 Formats](https://hl7.org/fhir/R4/formats.html) · [FHIR R4 JSON Representation](https://www.hl7.org/fhir/R4/json.html)

### HL7 v2 직렬화

- 파이프(`|`) 필드 구분, 캐럿(`^`) 컴포넌트 구분, 틸드(`~`) 반복 구분, 백슬래시(`\`) 이스케이프, 앰퍼샌드(`&`) 서브컴포넌트 구분
- 세그먼트: MSH(헤더), EVN(이벤트), PID(환자), PV1(방문), OBX(검사), ORC/OBR(주문) 등
- 버전은 MSH-12에 기록(예: 2.5.1)
- 전송: MLLP (Minimal Lower Layer Protocol) — TCP/IP 위 프레임 프로토콜(0x0B 시작, 0x1C+CR 종료). MLLP는 HL7 공식 표준이 아니라 커뮤니티 관행으로 정착된 프로토콜.

출처: [clinicaldatastandards.com](https://clinicaldatastandards.com/standards/hl7v2) · [Azure Logic Apps HL7/MLLP 커넥터](https://learn.microsoft.com/en-us/azure/logic-apps/connectors/integrate-healthcare-systems)

### gRPC/Protobuf 변환 패턴

FHIR 자원을 protobuf로 변환하는 패턴은 공식 표준이 아닌 **커뮤니티/벤더 구현** 수준:

| 프로젝트 | 설명 | 라이선스 |
|----------|------|----------|
| **Google Cloud Healthcare API** | 내부적으로 FHIR 자원을 protobuf로 직렬화(gRPC API 제공) | Proprietary |
| **rahulsom/fhir-protobuf** | 비공식 FHIR Protobuf Parser — FHIR JSON ↔ Proto JSON 양방향 변환 | Open Source |
| **HAPI <> Proto Converter (GSoC 2021)** | HAPI struct ↔ FHIR proto 코드 생성 기반 변환, 성능 벤치마크 포함 | Open Source |

**성능 참고 (GSoC 2021 HAPI↔Proto):**
- JSON 경로: Hapi→Proto 100회 887ms, Proto→Hapi 100회 1584ms
- Codegen 경로: Hapi→Proto 100회 823ms, Proto→Hapi 100회 328ms(약 2배 빠름)

출처: [Google Cloud Healthcare Reference Patterns](https://cloud.google.com/healthcare-api/docs/reference-patterns) · [rahulsom/fhir-protobuf](https://github.com/rahulsom/fhir-protobuf) · [HAPI<>Proto GSoC 2021](https://gist.github.com/epicadk/80c3c172074868aac2076f5d4c1cfb85)

### 포맷별 장단점 비교

| 포맷 | 크기 | 파싱 속도 | 도구 생태계 | 비고 |
|------|------|-----------|-------------|------|
| **HL7 v2 (ER7 텍스트)** | 작음 (평문) | 빠름 (단순 문자열 분할) | 제한적 (전용 파서: HAPI, NHAPI) | 인간 가독성 있음, 위치 기반 필드 |
| **FHIR JSON** | 중간 | 빠름 (표준 JSON 파서) | 매우 풍부 (모든 언어) | 가장 널리 사용 |
| **FHIR XML** | 큼 (태그 오버헤드) | 느림 (JSON 대비 ~3-5배) | 중간 (XML 도구) | 레거시 호환, XPath 지원 |
| **Protobuf (바이너리)** | 가장 작음 (~50-70% 축소) | 가장 빠름 | 제한적 (코드 생성 필요) | 네트워크/DB 최적, 인간 비가독 |
| **ND-JSON** | JSON과 유사 | 빠름 | BigData (Spark 등) | Bulk Data API 기본 포맷 |

**벤치마크 데이터:**
- NDJSON vs AVRO vs Parquet: 1레코드당 NDJSON 10.3 bytes, AVRO 0.7 bytes, Parquet 1.2 bytes. 읽기 속도: NDJSON 1.2µs, AVRO 0.2µs, Parquet 0.3µs. ([PMC7153160](https://pmc.ncbi.nlm.nih.gov/articles/PMC7153160/))
- CBOR이 JSON 대비 파싱 1.18~1.32배 빠름, 파일 크기 감소. ([fhir-cbor GitHub](https://github.com/tobias-schwerdtfeger/fhir-cbor))
- i2b2-FHIR 벤치마크: 전통적 star-schema 대비 FHIR JSON 경로가 ~20배 느림(JSON 생성/파싱 오버헤드). ([PMC5961782](https://pmc.ncbi.nlm.nih.gov/articles/PMC5961782/))

## 3. 의료 데이터 통합 시나리오: EMR ↔ 모바일 앱 ↔ 로봇/기기

### 표준 패턴

```
┌─────────────┐    HL7 v2 / FHIR     ┌──────────────────┐    FHIR REST API    ┌─────────────┐
│   EMR/EHR   │ ◄──────────────────► │  Integration     │ ◄────────────────► │  Mobile App │
│ (Epic 등)   │    MLLP / HTTPS      │  Engine/Middleware│    SMART on FHIR   │  (SMART app)│
└─────────────┘                       └────────┬─────────┘                    └─────────────┘
                                               │
                                    FHIR / Custom API
                                               │
                                               ▼
                                      ┌──────────────────┐
                                      │  Robot Fleet     │
                                      │  Manager (Bridge)│
                                      └────────┬─────────┘
                                               │
                                          MQTT / gRPC
                                               │
                                               ▼
                                      ┌──────────────────┐
                                      │  Hospital Robots │
                                      │ (배송/순찰/청소)  │
                                      └──────────────────┘
```

### 실제 사례 및 근거

- **[사실]** Service Robot Co.: 병원 로봇-EHR 통합 가이드. 퇴원 알림 → 청소 로봇 자동 배차, STAT 검사 물품 → 배송 로봇 자동 출동. HL7/FHIR 표준으로 EHR 신호를 로봇 군집 관리자로 변환. ([servicerobotco.com](https://servicerobotco.com/blog/integrating-robots-with-your-hospitals-ehr-system))
- **[사실]** Exaptec(호주): FHIR 기반 대시보드에서 로봇 군집 + 임상 데이터 실시간 모니터링. AU Core 표준으로 PAS(Patient Administration System) 조회 → 환자 위치 확인 → 텔레프레센스 로봇 유도. ([exaptec.com.au](https://exaptec.com.au/blog/healthcare-robotics-interoperability-australia-navigating-national-standards-and-system-integration))
- **[사실]** JSTER 논문(2026): 병원 로봇의 "디지털 섬(Digital Island)" 문제 — HL7/FHIR 표준 상호운용성 부재로 HIS와 깊이 통합되지 못함. ([JSTER](https://dergipark.org.tr/tr/download/article-file/5597716))
- **[사실]** Statera-Library(GitHub): 로봇은 상세 환자 기록이 아닌 **작업 특명(dest, task status)** 만 필요. 미들웨어가 승인된 임상 워크플로 이벤트를 물류 요청으로 변환하면서 인증·인가·데이터 최소화 정책을 적용. ([Statera-Library](https://github.com/Statera-Library/03_Vol_01_Mobile_Manipulator_Foundations_and_System_Architecture/blob/main/Chapter_08_Hospital_Applications/Chapter_08_Hospital_Applications_EN.md))
- **[사실]** HumanoidHub: Texas Health Resources — 시프트당 30+ 자율 배송. EHR/EMR 통합(HL7 FHIR, Epic/Cerner 호환), HIPAA/GDPR 준수. ([humanoidhub.ai](https://www.humanoidhub.ai/solutions/healthcare))

### DICOM for Imaging (영상 워크플로)

- DICOM: 이미지 픽셀 데이터 + 메타데이터 저장/전송 표준
- HL7 v2: RIS↔HIS↔PACS 간 주문(ORM)/결과(ORU) 메시징
- FHIR: ImagingStudy 자원으로 DICOM 스터디를 FHIR API에서 탐색 가능
- DICOMweb: HTTP REST 기반 DICOM 접근(WADO-RS, STOW-RS, QIDO-RS)
- IHE SWF/RWF 프로필: HL7 v2 + DICOM 조합으로 영상 워크플로 정의

출처: [DICOM→FHIR Pipeline](https://pmc.ncbi.nlm.nih.gov/articles/PMC12133321/) · [Omnipacs Guide](https://omnipacs.com/medical-imaging-interoperability-standards-explained/)

### FHIRcast — 실시간 컨텍스트 동기화

- WebSub 기반 pub/sub 프로토콜, WebSocket/Webhook으로 FHIR 자원 컨텍스트 실시간 동기화
- EHR에서 환자 차트 열기 → PACS 뷰어, 딕테이션 앱, 로봇 디스패치系统等이 Patient-open 이벤트 수신
- Medplum, Rad AI Reporting 등에서 프로덕션 사용
- Cast(2026 Project Week): FHIRcast를 확장하여 DICOMCast, NAVICast 등 도메인 특화 변형 지원

출처: [FHIRcast 공식](https://fhircast.org/) · [HL7 FHIRcast Specification](https://hl7.org/fhir/uv/fhircast/2022May/index.html) · [Medplum FHIRcast docs](https://www.medplum.com/docs/fhircast)

## 4. 데이터 매핑·트랜스폼 레이어

### Mirth Connect (Open Source Health Integration Engine)

**중요: 2025년 3월 라이선스 변경**

| 항목 | 내용 |
|------|------|
| 인수 역사 | Quality Systems Inc. → Mirth Corporation 인수(2013) → NextGen Healthcare 리브랜딩(2018) |
| 마지막 오픈소스 릴리스 | **4.5.2** (2024년 9월 23일, MPL 2.0) |
| 상업화 시점 | **2025년 3월 19일**, 4.6부터 단일 상업 라이선스 |
| 4.5.2 이후 업데이트 | NextGen에서 더 이상 제공 안 함 |
| 2026년 CVE | ICSMA-26-253-01 — 4.7.1 이하 전체 영향, NextGen은 상업 고객에게만 패치 |

**오픈소스 포크 (2025~2026):**

| 프로젝트 | 유지자 | 라이선스 | 최신 릴리스 (2026.11 기준) | 비고 |
|----------|--------|----------|---------------------------|------|
| **Open Integration Engine (OIE)** | Eclipse Foundation | MPL 2.0 | 4.7.0 (2026.10.21) | Java 17+, Mirth 채널 호환 |
| **BridgeLink** | Innovar Healthcare | MPL 2.0 | 26.9.0 (2026.10.01) | 연.월 번호 체계, 벤더 지원 계약 가능 |

출처: [NextGen 공식 블로그](https://www.nextgen.com/blog/industry-news/a-new-era-for-mirth-connect-by-nextgen-healthcare) · [Blackburn Labs OIE 마이그레이션](https://blackburnlabs.com/guides-tips/mirth-connect-to-open-integration-engine-migration/) · [Nirmitee 분석](https://nirmitee.io/blog/mirth-connect-commercial-transition-migrationstrategies-for-open-source-users/)

### InterSystems HealthShare / Health Connect

- **HealthShare**: InterSystems의 통합 의료 데이터 플랫폼(LHR - Longitudinal Health Record)
- **Health Connect**: 통합 엔진(Mirth의 경쟁 제품)
- 2025.1 GA(Extended Maintenance), 2025.3 GA(Continuous Delivery), 2026.1/2026.3 문서 공개
- 내장 SDA(Standard Data Architecture) 정준 형식을 통해 HL7↔CDA↔FHIR 변환
- FHIR R4 + STU3 동시 지원, HL7 v2, X12, CDA 멀티 포맷
- Bulk FHIR Ingestion(2025.1+), FHIR Server, DTL Editor
- 클라우드 옵션: Health Connect Cloud(managed service)

출처: [InterSystems HealthShare 문서](https://docs.intersystems.com/healthshare.html) · [InterSystems 커뮤니티](https://community.intersystems.com/tags/health-connect?filter=announcements&sort=votes&range=all)

### Google Cloud Healthcare API ("Googler" 관련)

> **"Googler"이라는 독립적 헬스케어 통합 엔진 제품은 존재하지 않음.** [사실] 검색 결과에서 해당 이름의 도구는 발견되지 않음.

Google Cloud의 헬스케어 데이터 인프라:
- **Cloud Healthcare API**: FHIR Store, HL7v2 Store, DICOM Store, De-identification API
- **Healthcare Data Engine (HDE)**: HL7v2→FHIR 자동 매핑(90%+ 커버리지), BigQuery 연동
  - ⚠️ HDE Experiment/Preview 기능은 **2025년 9월 30일부로 중단** 예정/완료
- **Annotations API**: 2023.5 비활성화, 2025.5.30 종료
- **Natural Language API**: 2025.5.27 비활성화, 2026.5.27 종료
- InterSystems Health Connect와 파트너십(2025): HDE Ecosystem에서 InterSystems가 통합/변환 계층 담당

출처: [Google Cloud Healthcare API](https://cloud.google.com/healthcare-api) · [Feature deprecations](https://cloud.google.com/healthcare-api/docs/deprecations/) · [InterSystems-Google Partnership Whitepaper](https://www.intersystems.com/google-intersystems-partnership-ai-innovation-healthcare-whitepaper.pdf)

### 자체 ETL 구축 (Kafka Streams, dbt 등)

**권장 아키텍처 패턴 (업계 베스트 프랙티스):**

```
[EMR HL7v2] → [Mirth/OIE (프로토콜 변환)] → [Kafka (이벤트 백본)] → [Kafka Streams (실시간 로직)]
                                                          ↓
                                                   [FHIR Server (저장)]
                                                          ↓
                                                   [dbt (비즈니스 로직/모델링)] → [Warehouse/Lakehouse]
```

- **Mirth/OIE**: 엣지에서 HL7v2 파싱·검증·FHIR 변환
- **Kafka**: 이벤트 분배, 영속 로그, 컨슈머 그룹 기반 팬아웃(수백만 msg/sec)
- **Kafka Streams**: exactly-once 세맨틱으로 실시간 임상 로직(비상치 경고 등)
- **dbt**: FHIR-aligned 테이블 모델링, SCD-2 히스토리, 데이터 품질 테스트
- **FHIR Subscriptions vs Kafka**: 저량(수백 events/sec)은 FHIR Subscriptions, 고량(수만+ events/sec)은 Kafka

출처: [Nirmitee Healthcare Integration with Kafka](https://nirmitee.io/blog/healthcare-integration-architecture-with-mirth-and-kafka/) · [Dataa.dev Real-Time Healthcare Data Pipelines](https://www.dataa.dev/2025/09/07/real-time-healthcare-data-pipelines-kafka-fhir-for-clinical-decision-support/)

### HL7 v2 ↔ FHIR 변환 도구

| 도구 | 언어 | 라이선스 | 특징 |
|------|------|----------|------|
| **HAPI FHIR** | Java | Apache 2.0 | FHIR 클라이언트/서버 프레임워크, 파서, 검증기. v2↔FHIR 변환기는 내장 안 됨(상업 SmileCDR에서 제공) |
| **LinuxForHealth hl7v2-fhir-converter** | Java | Apache 2.0 | YAML 템플릿 기반 선언적 변환, HAPI 기반 파싱 |
| **Microsoft FHIR-Converter** | C#/.NET | MIT | ADT, ORM, ORU 등 주요 메시지 지원, Azure Health Data Services 사용 |
| **CDC prime-fhir-converter** | Kotlin/Java | Open Source | CDC ReportStream용, FHIR Bundle ↔ HL7v2 함수적 손실 없는 변환 |
| **Medplum Bot (HL7→FHIR)** | TypeScript | Apache 2.0 | Medplum 내장, HTTPS 엔드포인트로 HL7v2 수신 → FHIR 객체 생성 |
| **InterSystems Health Connect** | ObjectScript | Commercial | SDA 정준 형식 via, 드래그앤드롭 HL7 스키마 편집 |
| **Apache Camel FHIR Component** | Java | Apache 2.0 | HAPI v2 + FHIR 통합, 예제 변환 포함 |

출처: [HAPI FHIR GitHub](https://github.com/hapifhir/hapi-fhir) · [LinuxForHealth converter](https://github.com/LinuxForHealth/hl7v2-fhir-converter) · [Medplum HL7 to FHIR docs](https://www.medplum.com/docs/bots/hl7-into-fhir)

### Medplum (참고)

- 오픈소스(Apache 2.0) FHIR 네이티브 개발 플랫폼
- FHIR R4 서버(Postgres 백엔드), OAuth2/OpenID/SMART on FHIR 인증
- HL7v2 파싱, C-CDA import/export, FHIRcast, GraphQL
- HIPAA/SOC2 Type II/ONC/HITRUST e1 인증
- 2025 로드맵: ONC Base EHR 인증, HITRUST 풀 인증 추진
- R5 지원은 아직 개발 중(2025 기준)

출처: [Medplum 공식](https://www.medplum.com/) · [Medplum 2025 Roadmap](https://www.medplum.com/blog/2025-roadmap)

## 5. 보안·컴플라이언스

### HIPAA (미국) 핵심 요구사항

| 요구사항 | CFR 조항 | 성격 | 내용 |
|----------|----------|------|------|
| 접근 제어 | §164.312(a)(1) | Required | 고유 사용자 ID, 역할 기반 접근 |
| 암호화/복호화 | §164.312(a)(2)(iv) | Addressable | ePHI 암호화 메커니즘 구현 |
| 감사 제어 | §164.312(b) | Required | 하드웨어/소프트웨어/절차적 활동 기록·검토 |
| 무결성 | §164.312(c)(1) | Addressable | ePHI 부적절한 변경 감지 |
| 인증 | §164.312(d) | Required | 사용자/엔티티 신원 확인 |
| 전송 보안 | §164.312(e)(1) | Required | 전자 네트워크 전송 시 무단 접근 방지 |
| 전송 암호화 | §164.312(e)(2)(ii) | Addressable | 적절한 경우 ePHI 암호화 |
| 최소 필요 | §164.502(b) | Required | PHI를 의도된 목적에 필요한 최소한으로 제한 |
| 활동 검토 | §164.308(a)(1)(ii)(D) | Required | 감사 로그, 접근 보고서 정기 검토 |

**실무 기준:** TLS 1.2+(NIST SP 800-52r2 권장, TLS 1.0/1.1 비활성화), AES-256 at rest, OAuth 2.0 + scoped tokens, Tamper-evident audit logs.

출처: [45 CFR Part 164](https://www.ecfr.gov/current/title-45/subtitle-A/subchapter-C/part-164) · [HHS HIPAA Security Rule Summary](https://www.hhs.gov/hipaa/for-professionals/security/laws-regulations/index.html)

### 한국 개인정보보호법·의료법 맥락

| 항목 | 법적 근거 | 내용 |
|------|-----------|------|
| 전자의무기록 보존 | 의료법 제22조 제2항, 시행규칙 제15조 | 진료기록부: **10년**, 방사선 사진: **5년**(1회 연장 가능), 간호기록부: **5년** |
| 민감정보 처리 | 의료법 시행령 제42조의2, 개인정보보호법 제23조 | 건강정보 = 민감정보, 별도 동의 또는 법령 근거 필요 |
| 고유식별정보 | 개인정보보호법 제24조 | 주민등록번호 처리는 법률에서 요구/허용하는 경우에만 |
| 정보누설 금지 | 의료법 제19조 제1항 | 의료인은 진료기록 열람·보관 업무 중 알게 된 정보 누설 금지 |
| 기록열람 | 의료법 제21조 | 환자의 열람·사본 교부 권리 |
| 진료기록 송부 | 의료법 제21조의2 | 전원 시 연속성 진료를 위한 기록 전송 |
| 파기 의무 | 개인정보보호법 제21조 | 법정 보존기간 경과 후 복구 불가하도록 파기 |
| EMR 인증제 | 보건복지부 위탁, 한국보건의료정보원 수행 | 2025.1.1부터 2주기(상호운용성 20개 지표) |

출처: [한국보건의료정보원 개인정보 처리방침](https://www.khis.kr/board.es?mid=a10604000000&bid=0021&tag=&act=view&list_no=1495) · [보건복지부 EMR 2주기 인증제 보도자료](https://www.mohw.go.kr/board.es?mid=a10503000000&bid=0027&act=view&list_no=1484146)

### SMART on FHIR 인증 모델

- **OAuth 2.0 Authorization Code Grant** 기반
- **PKCE (RFC 7636) 필수**: SMART v2.0부터 모든 앱 SHALL support, S256 method only
- **Scope 모델**: `patient/*.rs`, `user/*.*`, `system/*.*`, `openid`, `fhirUser`, `launch`, `launch/patient`
- **Launch Context**: EHR 내부 launch(현재 환자 컨텍스트 전달) vs Standalone launch
- **aud 파라미터**: 리소스 서버 URL 지정 → 토큰 유출 방지
- **state 파라미터**: CSRF 방지, ≥122 bits entropy
- **발견**: `/.well-known/smart-configuration` 엔드포인트

출처: [SMART App Launch v2.2.0](https://hl7.org/fhir/smart-app-launch/app-launch.html) · [Azure Health Data Services SMART on FHIR](https://learn.microsoft.com/en-us/azure/healthcare-apis/fhir/smart-on-fhir)

### IHE ATNA — 감사 로그 표준

- 노드 인증 + 사용자 인증 + 이벤트 로깅(감사) + 통신 암호화
- Syslog(TLS/UDP)로 감사 기록 전송
- TLS 1.2 Floor(BCP195)
- FHIR 기반 BALP(Basic Audit Log Patterns) v1.1.4: AuditEvent 패턴 정의, ATNA 전송
- DICOM PS 3.15: 영상 도메인 감사 메시지 포맷

출처: [IHE ATNA Profile](https://profiles.ihe.net/ITI/TF/Volume1/ch-9.html) · [IHE BALP](https://profiles.ihe.net/ITI/BALP/volume-1.html)

### 의료 데이터 특수성 요약

| 특성 | 내용 |
|------|------|
| **보관 기간** | 한국: 진료기록 10년, 영상 5년, 간호 5년. 미국: 주별 상이(일반 5-10년) |
| **열람 권한** | 환자 본인 + 치료에 관여한 의료인 + 법적 절차. 로봇/앱은 최소 권한 원칙 |
| **동의 관리** | 민감정보(건강)는 별도 동의 필수. 건강정보고속도로 = 환자 동의 기반 전송 |
| **데이터 마스킹** | 연구/비생산 환경: 가명화(De-identification) 필수. HIPAA Safe Harbor / Expert Determination |
| **로봇 접근** | 작업 특명(dest, task status)만 제공, 상세 임상 기록 비노출. 미들웨어에서 데이터 최소화 |
| **감사 추적** | 모든 읽기/쓰기/로그인 이벤트 기록. FHIR AuditEvent 또는 IHE ATNA |

## 6. 의사결정 체크리스트 (내부 프로젝트용)

| 결정 항목 | 추천 | 근거 |
|-----------|------|------|
| 신규 API 표준 | **FHIR R4** (KR Core 준수) | 한국 EMR 2주기 인증제, KR Core 시범사업 |
| 레거시 EMR 인터페이스 | **HL7 v2 (MLLP)** 유지 | 2026년에도 ~85% 실시간 메시지 점유율 |
| 통합 엔진 | **OIE (Eclipse)** 또는 **BridgeLink** | Mirth 4.6+ 상업화, 오픈소스 포크 활성 |
| 실시간 스트리밍 | **Kafka** (일일 5만+ 메시지 시) | Mirth 단독 한계 초과 시 |
| 모바일 앱 인증 | **SMART on FHIR + PKCE** | 공식 표준, 모든 EHR 지원 추세 |
| 로봇 브리지 | **FHIR REST API → 미들웨어 → MQTT/gRPC** | 데이터 최소화, 작업 특명만 노출 |
| 영상 | **DICOM/DICOMweb + FHIR ImagingStudy** | IHE SWF 표준 패턴 |
| 감사 로그 | **FHIR AuditEvent + IHE ATNA** | HIPAA §164.312(b), 한국 의료법 제19조 |
| 전송 암호화 | **TLS 1.2+ (1.3 권장)** | HIPAA Addressable→실무 Required, NIST SP 800-52r2 |
| 직렬화 (신규) | **FHIR JSON** | 도구 생태계, 파싱 속도, 크기의 균형 |
| 직렬화 (고성능 내부) | **Protobuf** (선택) | 네트워크/DB 최적, 코드 생성 비용 감수 |

## 부록: 사실 vs 추측 구분

| 항목 | 성격 |
|------|------|
| HL7 v2/CDA/FHIR 포맷·직렬화 차이 | **사실** (HL7 공식 스펙, CSBJ 2025 논문) |
| FHIR R4가 메인 표준(36%), R5 8% | **사실** (Firely State of FHIR 2026) |
| HL7 v2 ~85% 점유율 | **추측** (Mirth Support 추정, 공식 통계 아님) |
| 한국 EMR 2주기 인증제 2025.1.1 시행 | **사실** (보건복지부 보도자료) |
| KR Core 시범사업 | **사실** (한국보건의료정보원 공지) |
| Mirth Connect 2025.3.19 상업화 | **사실** (NextGen 공식 블로그) |
| OIE 4.7.0 / BridgeLink 26.9.0 릴리스 | **사실** (각 GitHub/공식 사이트) |
| "Googler"라는 독립 도구 존재 여부 | **사실** (존재하지 않음 — 검색 결과 없음) |
| Google Cloud HDE 2025.9.30 중단 | **사실** (공식 deprecation notice) |
| HIPAA CFR 조항 | **사실** (eCFR 공식) |
| 한국 의료법 보존 기간(10년/5년) | **사실** (의료법 시행규칙) |
| SMART on FHIR PKCE 필수 | **사실** (HL7 SMART App Launch v2.2.0) |
| 로봇-EMR 통합 "디지털 섬" 문제 | **사실** (JSTER 2026 논문) |
| FHIR→Protobuf 변환이 공식 표준 아님 | **사실** (커뮤니티/벤더 구현 수준) |

*작성일: 2026-11-27 | 작성: BBata (위너브라더스그룹)*
