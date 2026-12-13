---
created: 2026-11-27
tags: [database, cdc, kafka, nats, rabbitmq, sync, edge-computing]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# DB 동기화·CDC·이벤트 브로커 — 멀티 DB 아키텍처 & 엣지 컴퓨팅

- 상위 카테고리: [[middleware]]
- 관련: [[모바일 데이터·오프라인·푸시 알림]], [[통신 프로토콜 선택 가이드]], [[EMR 이종 DB 데이터 교환]]
- 조사 시점: 2026-11-27

## 1. 멀티 DB 아키텍처: 역할 분담 기준

| 계층 | 기술 | 역할 | 저장 대상 |
|------|------|------|-----------|
| 엣지(로컬) | SQLite/Room | **Source of truth for the local app** — 모든 읽기/쓰기의 1차 대상 | 사용자 세션 데이터, 오프라인 작업 큐(outbox), 설정, 최근 조회 캐시, 동기화 커서/메타데이터 |
| 서버 | PostgreSQL/MongoDB | **System of record** — 최종 권위(source of authority) | 모든 영속 데이터, 감사 로그, 비즈니스 규칙 적용 후 상태, 다중 클라이언트 공유 데이터 |
| 캐시 | Redis | **읽기 최적화 레이어** — 서버 DB 앞단에서 반복 읽기를 흡수 | 자주 조회되는 참조 데이터, 세션 토큰, rate limit 카운터, 실시간 알림 큐, CDC 기반 invalidation 대상 키 |

### 판단 기준

- **[사실]** Android 공식 offline-first 가이드라인: "모든 화면은 로컬 DB에서 먼저 읽고, 쓰기는 로컬에 먼저 반영한 뒤 WorkManager가 네트워크 연결 시 동기화한다." ([Android docs](https://developer.android.com/topic/architecture/data-layer/offline-first))
- **[사실]** PowerSync 공식 문서: "클라이언트는 in-app SQLite를 source of truth로 사용하며, 모든 mutation이 upload queue에 기록된다. 서버는 single authority이고, 클라이언트는 서버가 ack한 후에만 checkpoint를 advance한다." ([PowerSync docs](https://docs.powersync.com/resources/architecture-guides/offline-first-architecture))
- **[추측/권장]** Redis 캐시는 "복제본"이 아니라 "읽기 가속기". 쓰기 경로는 항상 서버 DB → CDC 이벤트 → Redis invalidation/update 순서. write-through는 read-your-writes가 필요한 금융/재고 데이터에만 제한적. ([Redis blog](https://redis.io/blog/cache-consistency-strategies.md))

### 데이터 배치 원칙

- **엣지에 둘 것**: 사용자가 오프라인 중에도 수정해야 하는 데이터(작업 지시, 검사 체크리스트, 로컬 설정), outbox, sync cursor
- **서버에만 둘 것**: 인증/인가, 결제, 감사 로그, 다른 클라이언트와 즉시 공유되어야 하는 데이터
- **Redis에 둘 것**: TTL이 짧은 참조 데이터(상품 마스터, 지역 코드), 실시간 presence, webhook 처리 중 상태

## 2. CDC (Change Data Capture)

### PostgreSQL Logical Replication / wal2json

- `wal_level = logical` 설정으로 WAL을 논리적 변경사항으로 디코딩
- **Replication slot**이 LSN(Log Sequence Number)을 persistent pointer로 추적 — Debezium outage 동안에도 필요한 WAL을 보장 보존
- **Output plugin**: `pgoutput`(PostgreSQL 내장, PG 10+ 플러그인 불필요), `wal2json`(JSON 출력), `decoderbufs`(Debezium 전용 Protobuf)
- UPDATE/DELETE의 old row 버전은 `REPLICA IDENTITY` 설정에 의존
- **운영 주의점**: `max_slot_wal_keep_size` 기본값 -1(무제한)이면 슬롯이 뒤처지면 디스크가 가득 차서 DB 전체가 멈출 수 있음 → 반드시 유한값으로 설정. 슬롯 상태 모니터링: `pg_replication_slots` 뷰의 `wal_status`.

출처: [PostgreSQL Logical Replication](https://www.postgresql.org/docs/current/logical-replication.html) · [Logical Decoding](https://www.postgresql.org/docs/current/logicaldecoding-explanation.html) · [Debezium PG plugins](https://debezium.io/documentation/reference/stable/postgres-plugins.html)

### Debezium

- Kafka Connect framework 위에 배포되는 **source connector** 집합
- 초기 실행 시 **consistent snapshot** 수행 → 이후 binlog/WAL/oplog tailing으로 연속 스트리밍
- 각 테이블 변경을 개별 Kafka topic에 기록(key = primary key)
- **Schema history**를 별도 Kafka topic에 저장하여 재시작 시 offset에서 올바른 스키마로 디코딩
- SMT(Single Message Transform)로 라우팅, 필터링, event flattening 가능
- **Exactly-once delivery**: Kafka Connect 3.3+의 KIP-618 지원

출처: [Debezium Architecture](https://debezium.io/documentation/reference/stable/architecture.html) · [EOS config](https://debezium.io/documentation/reference/stable/configuration/eos.html)

### MongoDB Change Streams

- oplog를 aggregation framework로 노출 — 폴링 없이 실시간 구독
- **majority-committed** 변경사항만 알림 (replica set majority persist 확인 후)
- **Resume token**으로 재연결 시 중단 위치부터 이어서 수신
- Sharded cluster에서는 global logical clock으로 cross-shard total ordering 보장
- **제한사항**: replica set 또는 sharded cluster + WiredTiger 필수(standalone 불가), time series collection 미지원, 응답 문서 16MB BSON limit, collection drop/rename 시 cursor 닫힘

출처: [MongoDB Change Streams](https://www.mongodb.com/docs/manual/changestreams/) · [Production Recommendations](https://www.mongodb.com/docs/manual/administration/change-streams-production-recommendations/)

### MySQL Binlog

- binlog가 commit 순서로 모든 연산을 기록(DDL 포함)
- CDC 리더는 **가짜 리플리카**로 등록되어 binlog dump 요청
- `binlog_format=ROW` 필수, `binlog_row_image=FULL` 권장, GTID 권장(failover 시 position 추적)
- 각 CDC 리더에 unique `server_id` 필수(충돌 시 에러 1236)
- binlog retention(`binlog_expire_logs_seconds`)이 최대 다운타임보다 길어야 재시작 가능

출처: [Debezium MySQL Connector](https://debezium.io/documentation/reference/stable/connectors/mysql.html)

### Debezium + Kafka 표준 패턴

```
┌─────────────┐     ┌──────────────────┐     ┌─────────────────────────────────┐
│ PostgreSQL  │────▶│ Debezium Source  │────▶│ Kafka Topics                    │
│ (WAL,       │ WAL │ Connector        │     │ db.orders.orders                │
│  pgoutput)  │     │ (Kafka Connect)  │     │ db.customers.customers          │
└─────────────┘     └──────────────────┘     │ db.inventory.items              │
                                             │ schema-changes                  │
┌─────────────┐     ┌──────────────────┐     └──────────────┬──────────────────┘
│ MySQL       │────▶│ Debezium Source  │────▶               │
│ (binlog ROW)│     │ Connector        │     ┌──────────────▼──────────────────┐
└─────────────┘     └──────────────────┘     │ Consumers                       │
                                             │ • Sink → Elasticsearch          │
┌─────────────┐     ┌──────────────────┐     │ • Sink → Redis (cache invalid.) │
│ MongoDB     │────▶│ Debezium Source  │────▶│ • Stream Processing             │
│ (ChgStreams)│     │ Connector        │     │ • Custom App (Kafka client)     │
└─────────────┘     └──────────────────┘     └─────────────────────────────────┘
```

출처: [Debezium Architecture](https://debezium.io/documentation/reference/stable/architecture.html) · [Kafka Connect User Guide](https://kafka.apache.org/39/kafka-connect/user-guide/)

## 3. 이벤트 기반 동기화 브로커 비교 (2025~2026)

| 기준 | Kafka 4.x | NATS JetStream | RabbitMQ |
|------|-----------|----------------|----------|
| **Throughput (produce)** | 500K~1M+ msg/s (batching) | 200K~400K msg/s (persistent) | 50K~100K msg/s |
| **Latency (p99)** | 15~50ms (batching overhead) | 1~5ms (persistent), <1ms (core) | 5~20ms |
| **Delivery guarantee** | At-least-once, Exactly-once (transactions/KIP-618) | At-least-once (default), Exactly-once publish (Nats-Msg-Id dedup) | At-least-once (publisher confirm + consumer ack) |
| **Ordering** | Per-partition | Per-stream/subject | Per-queue |
| **Replay** | Offset-based seek | Sequence-based seek | No (dead-letter 제외) |
| **Retention** | Time/size-based (days~weeks) | Limits/Interest/WorkQueue policy per stream | Until consumed (durable queue optional) |
| **운영 복잡도** | 높음 (JVM, broker cluster, partition 관리) | 낮음 (단일 Go binary, <50MB RAM, leaf node) | 중간 (Erlang VM, queue type) |
| **엣지 적합성** | 부적합 (헤비웨이트) | **최적** (leaf node outbound-only, hub-and-spoke) | 중간 (federation/shovel) |
| **Protocol** | Custom binary TCP | NATS protocol + MQTT + WebSocket | AMQP 0-9-1, AMQP 1.0, MQTT, STOMP |

출처: [acemq.com compare](https://acemq.com/compare/nats-vs-kafka/) · [onidel.com benchmarks](https://onidel.com/blog/nats-jetstream-rabbitmq-kafka-2025-benchmarks)

### Kafka 4.0 변화 (2025.3 GA)

- **ZooKeeper 완전 제거**, KRaft mode only
- KIP-848: 새 consumer group protocol GA — "stop-the-world" rebalance 해소
- KIP-932: Queues for Kafka (Early Access) — share group으로 queue-like semantics
- Broker/Connect/Tools: Java 17 필수, Client: Java 11

출처: [Kafka 4.0 Release Announcement](https://kafka.apache.org/blog/2025/03/18/apache-kafka-4.0.0-release-announcement/)

### NATS JetStream 상세

- Core NATS: at-most-once, no persistence, 극저지연 pub/sub + request-reply
- JetStream: server 내장 persistence layer — Streams(주제별 메시지 저장) + Consumers(stateful, replayable)
- **Exactly-once publish**: `Nats-Msg-Id` header + server-side dedup window
- **Consumer double-ack**: ack lost-in-transit 방지
- Retention policy: Limits(기본) / Interest / WorkQueue
- **Leaf node**: outbound connection으로 hub에 dial-out → egress-only 엣지 사이트 대응

출처: [NATS JetStream Concepts](https://docs.nats.io/concepts/jetstream) · [Leaf Nodes](https://docs.nats.io/learn/topologies/leaf-nodes)

### 로봇/엣지 시나리오에서 NATS가 선택되는 이유

**[사실] 구조적 이유:**
1. **Leaf node가 outbound-only**: 엣지 사이트가 inbound port를 열지 않아도 됨(방화벽/NAT 통과)
2. **단일 Go binary, <50MB RAM**: 로봇/게이트웨이 레벨 하드웨어에서 Kafka JVM 클러스터 구동이 비현실적
3. **Local autonomy during disconnection**: leaf node가 hub와 단절된 동안에도 local clients에 NATS 서비스 지속 제공
4. **Subject hierarchy + wildcards**: `robot.{id}.telemetry.*` 같은 동적 네임스페이스가 자연스러움
5. **Queue groups**: Core NATS에서 built-in work queue semantics(JetStream 없이도)

**[추측] 실무 판단:**
- 로봇 플릿 규모가 수십 대 이하 + 메시지가 telemetry/command 중심이라면 NATS JetStream이 운영 비용 대비 성능이 압도적
- 이벤트 로그를 "제품"으로 삼아야 할 때(감사, replay, 다수 consumer group)만 Kafka로
- RabbitMQ는 AMQP 호환성이 필요하거나 complex routing(exchange/binding)이 요구될 때

## 4. 컨플릭트 리졸루션: 판단 기준과 라이브러리 세부사항

### 상황별 선택 매트릭스

| 상황 | 권장 방식 | 이유 | 피할 것 |
|------|-----------|------|---------|
| 단일 사용자, 1~2대 기기, 필드 독립 편집 | **Field-level LWW** (서버 타임스탬프 또는 Lamport clock) | 구현 단순, 데이터 손실 최소화, base version 불필요 | Whole-record LWW(미편집 필드까지 덮어씀) |
| 단일 사용자, append-heavy(로그, 측정값) | **Append-only + dedup by client-generated UUID** | 병합 자체가 불필요, idempotent upsert로 충분 | CRDT(overkill) |
| 다중 사용자, 동일 문서 동시 편집(텍스트/구조) | **CRDT (Yjs 또는 Automerge)** | merge가 commutative/associative/idempotent → 어떤 순서로 적용해도 수렴 | LWW(텍스트 편집 시 치명적) |
| 다중 사용자, form-like entity(주문, 검사표) | **Server-authoritative reconciliation** (PowerSync 패턴) | 비즈니스 규칙이 서버에 있으므로 서버가 최종 판단 | Client-side CRDT(비즈니스 invariant 위반 가능) |
| 고위험 데이터(결제, 의료) | **Manual conflict UI**(양쪽 버전 저장 → 사용자 선택) | 자동 병합 시 데이터 손실 허용 불가 | 자동 LWW |
| Vector clock이 필요한 경우 | **다수 독립 writer가 causal ordering을 실제로 구분해야 할 때만** | vector clock은 *검출*이지 *해결*이 아님. bookkeeping이 device count만큼 성장 | 단일 사용자 2기기 시스템(base_event_id로 대체 가능) |

### 핵심 판단 원칙

- **[사실]** Vector clocks는 conflict *detection*을 제공하지만 resolution은 여전히 별도 정책이 필요함. "If neither vector dominates the other, the edits were truly concurrent" — 그 다음에 무엇을 할지는 domain 결정.
- **[사실]** LWW의 근본적 한계: "imposes a total order on operations that were not totally ordered, and then destroys everything that is not the maximum." Field-level LWW는 "most concurrent activity in a single-user session touches different fields"라는 전제 하에 clean merge를 가능하게 함.
- **[추측/권장]** 모바일 엣지에서 현실적 디폴트:
  1. **디텍션**: 서버-assigned revision number(optimistic concurrency, HTTP 409) 또는 Lamport clock + device ID tiebreaker
  2. **기본 리졸루션**: Field-level merge(base version 기준 3-way merge), 동일 필드 충돌 시 field-level LWW
  3. **Clock 신뢰 문제 해결**: Device wall-clock 절대 사용하지 않음. 서버 타임스탬프 또는 monotonic counter + device ID tiebreaker
     - 실증 사례: "a device with a clock set two hours fast was consistently winning conflicts it shouldn't have" → wall-clock + per-device monotonic counter 조합으로 해결. ([whollysoftware.com](https://whollysoftware.com/blog/local-first-data-sync-conflict-resolution))

### CRDT 라이브러리 비교 (2025~2026)

| 기준 | Yjs 13.x | Automerge 3.x (2025.7 release) | cr-sqlite |
|------|----------|-------------------------------|-----------|
| **Data model** | Shared types (YMap, YArray, YText, YXML) | Rich JSON documents (nested maps/lists/text) | SQLite tables with CRDT columns |
| **Sync protocol** | State vectors + update diff (lib0 encoding) | Bloom-filter-based sync (v2) / columnar (v3) | CRR (Convergent Replicated Relations) |
| **Performance (50K ops trace)** | ~1,074ms, 10.1MB RAM, 227KB disk | v2: ~1,816ms, 44.5MB; v3: further 10x reduction | Minimal over base SQLite |
| **History** | GC by default (disable 가능) | Full history always retained (time-travel, branching) | Op log |
| **Language** | JS-native + Rust port (y-crdt) | Rust core + WASM + JS/Swift/Kotlin FFI | C core + bindings |
| **Best fit** | Web editors, real-time text, lightweight state | JSON-shaped data, native multi-platform, history needed | Already-on-SQLite relational apps |
| **Overhead vs raw data** | ~1.1-1.5x | ~1.5-2.5x (v2), reduced in v3 | Minimal |

- **[사실]** Automerge 3.0 (2025.7): columnar compression format을 in-memory에도 적용 → 2.0 대비 memory 10x+ 감소. Document size 40-60% 감소.
- **[사실]** Yjs가 Notion, Tiptap, BlockNote 등 대규모 production에서 사용 중. 260K editing operations를 ~1,074ms 처리.

**[추측/권장]** 모바일 엣지 동기화에서 CRDT를 쓸 경우:
- 관계형 데이터(SQLite 테이블 구조)라면: cr-sqlite 또는 PowerSync(CRDT update sync 지원) — 기존 스키마 유지
- 문서/텍스트 협업이라면: Yjs(성능, 생태계 우위)
- JSON 구조 + native mobile(iOS/Android) + history 필요: Automerge 3.x(Rust core, FFI)
- CRDT가 overkill인 경우: 단일 사용자 앱, append-only 로그, form-like entity → field-level LWW + server reconciliation로 충분

## 5. 엣지 컴퓨팅 시나리오: 로컬 DB 우선 → 서버 동기화

### 코어 패턴

#### Outbox Pattern

- **핵심 불변식**: 로컬 데이터 테이블과 outbox 테이블에 **단일 트랜잭션**으로 함께 기록
- 효과: "변경사항이 화면에 보이는 순간 outbox에도 존재" — process kill, battery dead, app crash에도 생존
- Outbox entry 구조: `id(UUID)`, `idempotency_key(deterministic)`, `operation`, `table_name`, `record_id`, `payload`, `attempt_count`, `status`
- Drain: background worker가 FIFO 순서로 서버에 전송, ack 시 삭제

#### Idempotency Key

- **Client-generated, deterministic**: `"insert:tasks:<uuid>"` 또는 entity UUID 자체
- Server side: 이미 처리된 key면 **success 반환**(error 아님)
- 재전송 시 dedup: `INSERT OR IGNORE` 또는 server-side dedup table
- **주의**: per-delivery ID(Kafka offset, consume 시 생성 UUID)를 dedup key로 쓰면 redelivery가 "새것"으로 인식됨
- 최선: 효과를 **convergent state**(upsert)로 표현하면 idempotency가 free

#### Sync Cursor / Checkpoint

- **Timestamp cursor 금지**(clock skew, same-timestamp boundary skip)
- **Monotonically increasing server sequence**(DB sequence, LSN, log offset) 사용
- 또는 **opaque token**: 서버가 내부적으로 cursor type 인코딩, 클라이언트는 string만 취급
- Compound cursor: `(updated_at, entity_id)` — same-timestamp boundary 문제 해결
- Cursor는 incoming delta batch와 **같은 트랜잭션**에 commit(partial sync 방지)
- Commit-ordered position 사용(PostgreSQL LSN 또는 xmin + snapshot check) — "normal timestamps and serial IDs are both assigned before commit, so a long transaction can commit with a value older than the cursor"
- Tombstone retention window(예: 30일) 이후 stale client는 full resync fallback

#### Delta Sync (Incremental)

- Production에서는 **반드시 incremental** — full sync는 initial bootstrap 또는 corruption recovery에만
- 서버 endpoint: `GET /changes?since=<cursor>&limit=N` → `{changes: [...], next_cursor, hasMore}`
- **Tombstone 필수**: 삭제된 행도 전송(`_deleted: true` 또는 `isDeleted + deletedAt`)

### 매니지드 솔루션 2025~2026 현황

| 솔루션 | 방향 | 클라이언트 저장소 | Conflict Resolution | Offline Write | 2025~2026 상태 |
|--------|------|-------------------|--------------------|--------------|---------------| 
| **PowerSync** | Bidirectional | Real local SQLite (native/WASM) | Developer-implemented, default: delete-wins + per-field LWW | Yes (upload queue, blocking FIFO) | 가장 성숙, mobile-first. Open Edition(self-host) + Cloud. Postgres/MongoDB/MySQL/SQL Server 지원 |
| **ElectricSQL** | Read-path only (server→client) | In-memory map 또는 PGlite(로컬 Postgres) | N/A (write sync 없음) | No (by design) | 2024 rebuild("electric-next"), 2025.3 1.0 GA. 2025.8 v1.1: new storage engine, 100x faster writes. Durable Streams(2025.12)으로 AI agent 방향으로 확장 중 |
| **Supabase Realtime** | Broadcast / Postgres Changes | 없음 (client-side state 관리) | N/A | No | Postgres Changes: logical replication 기반, per-subscriber RLS auth. **~3,000 concurrent subscribers 초과 시 Broadcast 권장**. Single-thread processing bottleneck |
| **Zero (Rocicorp)** | Bidirectional | IndexedDB cache | Server-authoritative LWW (1.0에서 customizable 아님) | Yes (queued, optimistic) | 2026.6 1.0 release. Web-first reactive UI |
| **Triplit** | Bidirectional | Embedded database | Built-in CRDT merge | Yes (outbox) | 2025.10 co-founder가 Supabase 합류, community-maintained 전환 |

출처: [dev.to comparison](https://dev.to/jasondevlab/electricsql-vs-powersync-vs-zero-vs-triplit-every-one-of-these-sync-engines-has-already-reinvented-3342) · [PowerSync blog](https://powersync.com/blog/offline-first-apps-made-simple-supabase-powersync) · [ElectricSQL 1.1](https://electric.ax/blog/2025/08/13/electricsql-v1.1-released) · [Supabase Realtime limits](https://supabase.com/docs/guides/realtime/limits)

### PowerSync 상세 (엣지 동기화에 가장 관련 높음)

- **Sync Streams**: SQL query로 각 클라이언트의 데이터 subset 정의(JWT user_id 등 파라미터화)
- **Buckets**: append-only row operation history — streaming 중 source DB 쿼리하지 않음
- **Upload Queue**: blocking FIFO, developer의 `uploadData()` 함수가 write endpoint로 전송
- **Consistency model**: causal+ consistency — 클라이언트는 upload queue가 비어있을 때만 checkpoint advance
- **Conflict handling**:
  - Default: delete-wins + per-field LWW(server receive order 기준)
  - Custom: `write_conflicts` 테이블에 양쪽 버전 저장 → sync back → client UI에서 사용자 결정
  - `trackPrevious` 옵션으로 delta 계산 가능
- **Partial sync**: 권한 변경 시 데이터 add/remove 자동 처리(join table 변경 감지)

출처: [PowerSync Conflicts](https://docs.powersync.com/handling-writes/handling-update-conflicts) · [PowerSync Consistency](https://docs.powersync.com/architecture/consistency.md)

### ElectricSQL 상세

- **Shapes**: table + WHERE clause + columns projection으로 partial replica 정의
- Postgres logical replication stream tailing → shape log에 append → HTTP long polling으로 client 전달
- CDN-cacheable HTTP API — 수백만 concurrent subscriber fan-out
- v1.1 (2025.8): shape log + offset index 파일 구조, reader/writer decoupling, 100x write throughput
- **Write path 비포함**: 클라이언트 쓰기는 개발자 자신의 API로 처리
- 전략적 방향: "Durable Streams"로 AI agent event pipe으로 확장 중

출처: [ElectricSQL Shapes](https://electric.ax/docs/sync/guides/shapes) · [ElectricSQL 1.1 Release](https://electric.ax/blog/2025/08/13/electricsql-v1.1-released)

### Supabase Realtime 제한사항

- Postgres Changes: **single thread** processing(ordering 유지), per-subscriber RLS authorization
- Throughput이 subscriber 수에 비례(write rate가 아닌)
- **~3,000 concurrent subscribers 초과 시 Broadcast 사용 권장**
- Payload limit: 1,024 KB(모든 plan)
- Delete event filtering: `replica identity = full` 필요
- Free: 200 connections, Pro: 500, Team/Enterprise: 10,000

출처: [Supabase Realtime Postgres Changes](https://supabase.com/docs/guides/realtime/postgres-changes) · [Limits](https://supabase.com/docs/guides/realtime/limits)

### 종합 추천 (로봇/엣지 시나리오 기준)

| 조건 | 추천 |
|------|------|
| Mobile/로봇 앱 + bidirectional + offline write 필수 | **PowerSync**(가장 성숙, SQLite native, conflict customization) |
| Postgres-centric + read-heavy dashboard/notification | **ElectricSQL**(read-path, CDN scale, 저비용) |
| 브로커 선택(서버↔엣지 messaging) | **NATS JetStream**(leaf node, low footprint, at-least-once + dedup) |
| 서버 사이드 CDC 파이프라인 | **Debezium + Kafka**(multi-DB, replay, 다수 consumer) 또는 **Debezium Server → NATS**(Kafka 과잉 시) |
| Redis 캐시 invalidation | CDC 이벤트 기반(Debezium → consumer → Redis DEL) + TTL backstop |

## 부록: 사실 vs 추측 구분

| 항목 | 성격 |
|------|------|
| PostgreSQL logical replication, replication slot, output plugin | **사실** (PostgreSQL 공식 문서) |
| Debezium architecture, exactly-once (KIP-618) | **사실** (Debezium 공식 문서) |
| MongoDB Change Streams majority-committed, resume token | **사실** (MongoDB 공식 문서) |
| Kafka 4.0 ZooKeeper 제거, KRaft only | **사실** (Apache Kafka 공식 발표) |
| NATS JetStream leaf node outbound-only | **사실** (NATS 공식 문서) |
| 브로커 throughput/latency 구체 수치 | **추측/경험적** (서드파티 벤치마크, 환경 의존) |
| "NATS가 로봇/엣지에 최적" 실무 판단 | **추측** (구조적 사실 기반 해석) |
| PowerSync/ElectricSQL/Zero/Triplit 상태 | **사실** (각 공식 블로그/문서 확인) |
| Supabase ~3,000 subscriber 한계 | **사실** (공식 limits 문서) |

*작성일: 2026-11-27 | 작성: BBata (위너브라더스그룹)*
