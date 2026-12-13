---
created: 2026-11-27
tags: [robotics, ros2, sdk, ble, mqtt, grpc, bridge]
status: 승인
security: 일반
status_updated: 2026-12-07
---

# 로봇 SDK·브리지 패턴 — ROS 2·제조사 SDK·모바일 연동

- 상위 카테고리: [[backend]]
- 관련: [[통신 프로토콜 선택 가이드]], [[EMR 이종 DB 데이터 교환]], [[DB 동기화·CDC·이벤트 브로커]]
- 조사 시점: 2026-11-27

## 1. ROS 2 현황 (2025~2026)

### 릴리스 라인업

| Distro | 출시 | EOL | LTS | Tier 1 플랫폼 | 비고 |
|--------|------|-----|-----|---------------|------|
| **Jazzy Jalisco** | 2024-05-23 | 2029-05 | ✅ | Ubuntu 24.04 (amd64/arm64), Windows 10 | 현재 프로덕션 표준, 패키지 커버리지最广 |
| **Kilted Kaiju** | 2025-05-23 | 2026-11/12 | ❌ | Ubuntu 24.04, Windows 10 | Zenoh가 처음 Tier 1 RMW로 채택된 릴리스 |
| **Lyrical Luth** | 2026-05-22 | 2031-05 | ✅ | Ubuntu 26.04, Windows 11 | 최신 LTS |

출처: [ROS 2 Release Schedule](https://docs.ros.org/en/jazzy/The-ROS2-Project/Release-Schedule.html) · [REP-2000](https://www.ros.org/reps/rep-2000.html) · [Lyrical Releases](https://docs.ros.org/en/lyrical/Releases.html)

### DDS 기반 통신 구조

- ROS 2는 마스터 노드가 없고, **DDS(Data Distribution Service)** 기반 pub/sub로 분산 discovery 수행.
- Tier 1 RMW: `rmw_fastrtps_cpp` (eProsima Fast-DDS), `rmw_cyclonedds_cpp` (Eclipse Cyclone DDS), `rmw_connextdds` (RTI Connext).
- Kilted부터 **`rmw_zenoh_cpp` (Eclipse Zenoh)** 가 Tier 1이 되었으나, 여전히 기본(default) RMW는 아님. 다음 default 후보.
- Unitree Go2/B2의 DDS IDL은 ROS 2와 호환되며, EDU 버전은 DDS 또는 ROS 2 인터페이스로 호출 가능.

출처: [Kilted Release Notes](https://docs.ros.org/en/kilted/Releases/Release-Kilted-Kaiju.html) · [Unitree Architecture](https://support.unitree.com/home/en/developer/Architecture%20Description)

### 모바일 앱 연동 경로

| 경로 | 설명 | 비고 |
|------|------|------|
| **rosbridge_suite** | WebSocket + JSON 브리지. 웹/모바일/클라우드에서 ROS topic/service/action 접근 | 전통적 방식. 성능 대비 foxglove_bridge 권장 |
| **foxglove_bridge** | C++ 구현 고성능 WebSocket 브리지. ROS 2 `.msg`/`.idl`, 파라미터, 그래프 인트로스펙션 지원 | Foxglove 공식 추천. 포트 8765 |
| **Foxglove SDK / Studio** | 비-ROS 스택도 직접 연결 가능. remote access gateway 제공 | 클라우드 관제에 유리 |
| **micro-ROS** | MCU에서 ROS 2 node 실행. eProsima Micro XRCE-DDS middleware. UART/CAN/SPI/TCP/UDP transport | ESP32, STM32 등에 적합 |

출처: [Foxglove rosbridge docs](https://foxglove.dev/robotics/rosbridge) · [Foxglove blog](https://foxglove.dev/blog/using-rosbridge-with-ros2) · [micro-ROS docs](https://docs.vulcanexus.org/en/latest/rst/microros_documentation/index.html)

**의사결정:** 새 프로젝트 기준 distro는 **Jazzy Jalisco**(Ubuntu 24.04)가 가장 안전. Lyrical은 최신이지만 패키지 생태계가 아직 채워지는 중. Kilted는 EOL 임박이라 신규 작업 비권장. 모바일 앱 연동은 rosbridge 대신 **foxglove_bridge** 권장(공식 문서에서도 성능/안정성 이유로 권장).

## 2. MoveIt 2

- **ROS 2 전용** 조작(manipulation) 플랫폼. 마니퓰레이터 모션 플래닝, 그립 생성, 3D 인식, 키네틱스, 제어, 내비게이션 통합.
- 현재 버전: Rolling 2.15, Lyrical 2.15 LTS(최신 안정판), Kilted 2.14.
- 유지보수: PickNik Robotics 주도 (Qualcomm 자회사).
- Figure 02/03에는 MoveIt 2를 실행할 수 없음(Figure proprietary Helix stack, 공개 URDF/SDK 없음).

출처: [MoveIt 2 공식](https://moveit.picknik.ai/main/index.html) · [GitHub](https://github.com/moveit/moveit2)

## 3. 제조사별 로봇 플랫폼 SDK (2025~2026)

| 제조사/모델 | 공개 SDK | 언어 | 주요 프로토콜 | 비고 |
|------------|---------|------|-------------|------|
| **Unitree Go2 / B2 / H1** | unitree_sdk2, unitree_ros2 | C++, Python | DDS (Cyclone DDS), WebRTC, MQTT, HTTP | EDU 이상 ROS 2 호환. 앱은 WebRTC로 영상/음성/제어 명령 전달. OTA/장애 감지는 MQTT |
| **Boston Dynamics Spot** | spot-sdk | Python (gRPC 클라이언트) | gRPC over HTTPS, Protocol Buffers | 다른 언어는 protobuf 정의 기반으로 자체 클라이언트 구현 가능 |
| **DJI 드론** | MSDK, PSDK, OSDK, Cloud API | Android/iOS (MSDK), C/C++ (PSDK/OSDK) | Wi-Fi/USB (MSDK), X-Port/SkyPort (PSDK), MQTT/HTTPS/WebSocket/WebRTC (Cloud API) | Cloud API v1.20까지 업데이트. Dock 4, Matrice 5TD 등 신규 지원 |
| **DJI RoboMaster EP/S1** | RoboMaster-SDK | Python | IP socket 기반 바이너리 프로토콜, Wi-Fi/USB | 제3자 ROS 2 드라이버(jeguzzi/robomaster_ros) 존재 |
| **AgiBot X1/X2/A2** | AimDK_X2, AimDK A2, Link-U OS | Python, C++ | ROS 2, gRPC, HTTP, MQTT, Zenoh | X1은 full-stack 오픈소스(CAD, firmware, middleware GitHub 공개) |
| **Figure 02/03** | 없음 | — | proprietary Helix VLA | 공개 ROS/SDK 없음. OpenAI API 통합만 존재 |
| **Apptronik Apollo** | 없음 | — | proprietary Artemis + Gemini Robotics | 공개 API/SDK/문서 없음 (2026-10 기준) |

출처: [Unitree Developer](https://support.unitree.com/home/en/developer/Architecture%20Description) · [Boston Dynamics Dev](https://dev.bostondynamics.com/) · [DJI Developer](https://developer.dji.com/doc/cloud-api-tutorial/en/) · [AgiBot X2](https://x2-aimdk.agibot.com/en/latest/) · [biorobot.ai](https://biorobot.ai/en/blog/ros2-support-guide-humanoid-robots)

**의사결정:** 제조사 선택 시 SDK 개방성을 먼저 확인. Unitree, AgiBot, Boston Dynamics(Spot)는 공개 SDK 확보. DJI는 드론/RoboMaster 공개 SDK 존재. Figure, Apptronik은 공개 SDK 없음.


- 관련(중국 로봇 SDK): [[중국 로봇 기업·플랫폼 공식 SDK 현황]], [[중국 로봇 SDK 기술 스택·특징]], [[중국 오픈소스 로봇 SDK]]
## 4. 로봇-모바일 앱 통신 패턴

### BLE (GATT)

- **범위**: 실내 약 10~30m (환경 의존)
- **속도 한계**: BLE 5 기준 이론상 최대 ~2Mbps, 실제 실사용 대역폭 보통 125kbps~1Mbps 수준. GATT notification/write 단위 전송.
- **지연**: connection interval에 따라 다름. 짧은 interval(예: 7.5ms)이면 수십 ms대 가능하나 전력 소비 증가.
- **용도**: 저전력 텔레메트리, 간단한 제어 명령, 페어링/프로비저닝. 비디오 스트리밍 부적합.

출처: [smashingrobotics](https://www.smashingrobotics.com/bluetooth-vs-wi-fi-for-robot-control/) · [Silabs BLE throughput](https://docs.silabs.com/bluetooth/11.1.2/bluetooth-fundamentals-system-performance/throughput)

### Wi-Fi + WebSocket/MQTT

- **Wi-Fi**: ESP32 모듈 기준 최대 150Mbps(802.11n), ac/ax 칩은 더 높음. TCP/IP 기반이라 HTTP, WebSocket, MQTT, UDP 모두 가능.
- **WebSocket**: 브라우저/모바일 네이티브 지원. rosbridge, foxglove_bridge가 이 위에 구축.
- **MQTT**: publish/subscribe, broker fan-out, LWT(offline detection) 지원. 다수 로봇 ↔ 서버 텔레메트리+명령에 적합.
- **지연 측정 사례**(30m indoor): BLE 30~60ms, Classic BT 75~100ms, Wi-Fi station 20~50ms, Wi-Fi AP mode 10~25ms. ([arxiv 2510.11421](https://arxiv.org/html/2510.11421))

### 클라우드 경유 (gRPC over HTTPS 등)

- Boston Dynamics Spot: 모든 통신이 **secure HTTPS + gRPC**. 로컬 네트워크가 아니어도 인증만 되면 원격 제어 가능.
- DJI Cloud API: MQTT/HTTPS/WebSocket/WebRTC를 통해 클라우드 서버와 드론 연결.
- Unitree: 앱↔클라우드는 HTTP binding, 클라우드↔로봇은 MQTT, 실시간 데이터는 WebRTC.

### 로컬 직결 vs 클라우드 브릿지 trade-off

| 측면 | 로컬 직결 (LAN/Wi-Fi) | 클라우드 브릿지 |
|------|----------------------|-----------------|
| 지연 | 낮음 (10~50ms) | 높음 (네트워크 왕복 + 처리) |
| 대역폭 | LAN 대역폭 전부 사용 가능 | 인터넷 회선 제한 |
| 확장성 | 단일 사이트 중심 | 다수 로봇/원격 관제에 유리 |
| 보안 | 네트워크 격리 필요 | TLS/인증 필수 |
| 장애 모드 | LAN 끊기면 중단 | 인터넷 끊기면 중단, 로컬 fallback 설계 필요 |

> 위 trade-off 분석은 수집된 소스들의 기술적 사실을 종합한 **해석**이며, 단일 공식 문서에서 명시적으로 비교한 내용은 아님.

## 5. 실시간 제어 루프 vs 비실시간 텔레메트리 분리

### 일반적 패턴

- **실시간 제어 명령**: 로컬 직결 채널에 올림.
  - Unitree Go2: DDS(Cyclone DDS) 또는 WebRTC data channel로 제어 명령 전달. 로컬 네트워크에서 로봇 내장 컴퓨터로 직접.
  - Spot: gRPC over HTTPS로 명령 전송.
  - DJI RoboMaster: IP socket 기반 바이너리 프로토콜로 Wi-Fi/USB 직결.
- **비실시간 텔레메트리/비전**: 클라우드 또는 별도 채널로 경유.
  - Unitree: 영상/음성/라이다 포인트클라우드는 WebRTC, 장애/OTA는 MQTT via cloud.
  - DJI: Cloud API로 상태 정보/미디어 라이브러리를 클라우드 서버 동기화.
  - Spot: 센서/health 정보는 gRPC streaming으로 클라이언트에 전달.

### 왜 이렇게 분리하는가

1. **지연 민감도**: 100Hz+ 제어 루프는 수십 ms 이내 왕복 필요. 인터넷 경유 시 jitter/latency 변동이 안전성에 영향.
2. **대역폭**: 카메라/라이다 스트림은 Mbps급. 제어 명령은 Bps~KBps급. 같은 채널에 올리면 제어 신호가 congest.
3. **신뢰성**: 로컬 LAN이 끊어져도 클라우드 텔레메트리는 계속 기록 가능. 반대로 인터넷이 끊어져도 로컬 제어는 유지.
4. **보안**: 제어 채널과 모니터링 채널을 분리하면 공격 표면 관리가 쉬움.

> 위 "왜" 부분은 각 제조사 아키텍처 문서를 종합한 **기술적 해석**임.

## 6. 오픈소스 로봇 SDK/프레임워크 동향 (2025~2026)

| 프로젝트 | 최신 상태 | 비고 |
|----------|----------|------|
| **micro-ROS** | ROS 2 공식 embedded toolkit. eProsima Micro XRCE-DDS 기본 middleware. UART/CAN/SPI/TCP/UDP transport | MCU(ESP32, STM32 등)에서 ROS 2 node 실행 |
| **Foxglove** | foxglove_bridge(ROS 2 WebSocket 브리지), Foxglove Studio, Foxglove SDK. remote access gateway | rosbridge보다 성능/안정성 우위라고 공식 권장 |
| **Nav2** | ROS 2 지상 내비게이션 프레임워크. bt_navigator(BehaviorTree.CPP 기반), controller_server, planner, costmap, collision_monitor | Open Navigation(Steve Macenski) 유지 |
| **BehaviorTree.CPP** | v4.11.0 릴리스(2025-11-08). Nav2, MoveIt 등에서 사용. ROS 2 생태계에서 가장 널리 쓰이는 deliberation 라이브러리 | ROS-agnostic core + ROS 2 integration |
| **ROS 2 Jazzy** | 2024-05-23 출시, 2029-05까지 지원. 현재 프로덕션 표준 | Ubuntu 24.04 |
| **ROS 2 Kilted** | 2025-05-23 출시, 2026-11/12 EOL. Zenoh Tier 1 최초 채택 | Ubuntu 24.04 |
| **ROS 2 Lyrical** | 2026-05-22 출시, 2031-05까지 지원. 최신 LTS | Ubuntu 26.04 |

출처: [micro-ROS](https://www.eprosima.com/middleware/add-ons/micro-xrce-dds) · [Foxglove docs](https://docs.foxglove.dev/docs/visualization/connecting/live) · [BehaviorTree.CPP releases](https://github.com/BehaviorTree/BehaviorTree.CPP/releases) · [ROS 2 Kilted announcement](https://www.openrobotics.org/blog/2025/5/23/ros-2-kilted-kaiju-released)

## 핵심 의사결정 요약

1. **새 프로젝트 기준 distro**: Jazzy Jalisco(Ubuntu 24.04)가 가장 안전. Lyrical은 최신이지만 패키지 생태계가 아직 채워지는 중. Kilted는 EOL 임박이라 신규 작업 비권장.
2. **모바일 앱 연동**: rosbridge 대신 **foxglove_bridge** 권장(공식 문서에서도 성능/안정성 이유로 권장). MCU 레벨은 micro-ROS.
3. **마니퓰레이터 계획**: MoveIt 2(ROS 2 전용). Figure/Apptronik 등 closed humanoids에는 적용 불가.
4. **제조사 선택 시 SDK 개방성**: Unitree, AgiBot, Boston Dynamics(Spot)는 공개 SDK 확보. DJI는 드론/RoboMaster 공개 SDK 존재. Figure, Apptronik은 공개 SDK 없음.
5. **통신 아키텍처**: 제어 명령은 로컬 직결(DDS/gRPC/socket), 텔레메트리/비전은 클라우드(MQTT/HTTPS/WebRTC)로 분리하는 것이 업계 일반 패턴.
6. **중간웨어 방향**: DDS(Fast-DDS/Cyclone)가 기본, Zenoh가 Kilted부터 Tier 1로 등장. 장기적으로 Zenoh 비중 증가 가능성.

*작성일: 2026-11-27 | 작성: BBata (위너브라더스그룹)*
