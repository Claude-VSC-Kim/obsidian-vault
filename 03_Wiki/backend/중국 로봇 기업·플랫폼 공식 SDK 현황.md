---
created: 2026-11-27
status: 승인
security: 일반
status_updated: 2026-11-27
tags: [robotics, sdk, china, 중국 로봇, 플랫폼, 공식 SDK]
---

# 중국 로봇 기업·플랫폼 공식 SDK 현황 (2026-11)

- 상위 카테고리: [[backend]]
- 관련: [[로봇 SDK·브리지 패턴]], [[통신 프로토콜 선택 가이드]], [[03_Wiki]]
- 조사 시점: 2026-11-27
- 조사 방법: 공개 웹 검색(2026-11, 회사 개발자 페이지·GitHub·공식 문서) — 각 절에 출처 링크

## 1. 조사 범위와 판단 기준
- 대상: 중국(선전·상하이·항저우 기반) 로봇 기업·플랫폼의 공식 SDK와 플랫폼
- 판단 기준: 공개 SDK 유무 / 주 언어(C++/Python/ROS2) / 통신 프로토콜 / 오픈소스 여부 / 서비스 대상(산업용·서비스용)
- 미확인 항목: 컬러풀·유비스·제로1·미르로봇·원씽(공식 브랜드 중 확인 가능한 중국 로봇 SDK 없음) → '미확인'으로 기록하고, 유사 오픈소스 플랫폼만 기록

## 2. 회사별 공식 SDK

### 2.1 하이포머 (Hiwonder, 선전) — 교육·취미 + 로봇 팔
출처: https://www.hiwonder.net/app-software , https://github.com/Hiwonder
- 자체 개발 소프트웨어: WonderApp(모바일), WonderCode(MicroPython), WonderROS(ROS1/2, 카메라 영상 전송·AI 비전·라이다 회피), WonderNex(고급 ROS 로봇 모바일 컨트롤: 무선 영상 스트리밍·AI 비전·추적·라인 추종·자율 수송·매핑·내비게이션)
- PC 생태계: 아두이노 IDE, 마이크로파이썬 에디터, WonderCode, MakeCode, ROS
- 오픈 소스: SO-ARM101·NexArm → LeRobot 생태계 통합; ROS 2 교육용 플랫폼(멘토피·TurboPi·JetRover·JetArm·미니오토·미니헥사)
- 주요 제품: xArm AI, MechDog, miniHexa, Tonybot, JetMax, AiArm, AiNova, Spiderbot, WonderDuck, WonderMK(CanMV K230 AI 모듈)

### 2.2 딥로보틱스 (DeepRobotics, 선전, 2017) — 4족·휴머노이드·산업
출처: https://developer.deeprobotics.cn/resources/ , https://github.com/DeepRoboticsLab/deep-robotics-sdk2
- 제품: DR02(세계 최초 산업용 올웨더 휴머노이드), X30(산업용 4족), Lite3(교육·연구용 오픈 4족), M20(휠·다리 혼용)
- SDK: Open SDK & Full API Access(학술·연구·프로토타입용), ROS 2 패키지 + 토폴/컴포넌트 예제, 제품별 배포·런타임 모드·상태머신 예시
- 오픈 소스 부품: 4족 릴레이, 전원 모듈, 통신 모듈, IMU, 관절 모터 등
- 플랫폼: 스마트 인스펙션 시스템(로봇 연결·태스크 스케줄링·원격 운영·데이터 관리)

### 2.3 선치지위안 (Shenqi Jiyuan, 상하이, ZTE 자회사) — AI 펫 로봇
출처: https://mia-cat.com/ko/pet-robot/imoochi-review/
- iMOOCHI 펫 로봇(5종, 12자유도 4족, 15개 언어, SDK 제공)
- 별도 로봇 제어 SDK 제공 확인 안 됨 → 중국 '로봇 SDK' 기업으로는 미확인

### 2.4 유닛트리 (Unitree, 항저우, 2016, SSE:688836) — 4족·휴머노이드·로봇 팔
출처: https://support.unitree.com/home/en/developer/ , https://unitree.com/mobile/opensource/
- 공식 SDK: unitree_sdk2(C++/Python), unitree_ros2, DDS(Cyclone DDS), WebRTC(앱 영상·음성), MQTT(OTA·장애 감지), HTTP
- EDU 이상: ROS 2 호환, DDS IDL 호환
- 오픈 소스: unitree_IL_lerobot(LeRobot 기반 모방학습 DP/ACT, G1·Z1·Dex3), unitree_ros(시뮬레이션), z1_sdk, z1_ros, z1_controller
- H1 SDK: DDS pub/sub + request/response, Basic Services / High-Level Motion / DDS App / SLAM Service

### 2.5 컬러풀 (Colorful), 유비스 (Ubits), 제로1 (Zero1), 미르로봇 (MirRobot), 원씽 (Origin Robotics)
- 컬러풀: 중국 로봇 기업 '컬러풀' 공식 SDK 검색 결과 없음. Colorful Auto(자율주행)·Colorful Languages(언어 학습) 계열로 추정 → 로봇 SDK 미확인
- 유비스: 중국 로봇 기업 'Ubits' 공식 SDK 미확인. 참고: 한국 UniUbi 로봇 dog(C++/Python, ROS 2 브리지), 중국 UBTECH(알파2 — Voice/Action/VAPP SDK)
- 제로1: 중국 로봇 기업 'Zero1' 공식 SDK 미확인(미국 ZERO1 예술·기술 네트워크, 싱가포르 Zero1 Pte Ltd, Zero1 Labs는 별개)
- 미르로봇: 중국 'MirRobot' 공식 SDK 미확인. 검색 결과: 독일 DFKI 커뮤니티 'MiR 로봇' ROS 드라이버(mir_robot, ROS humble), 스웨덴 MiR AMR
- 원씽: 중국 기업 'Origin Robotics' 공식 SDK 미확인. 유사 오픈 소스: Roboto Origin(상하이 RoboParty, D-Robotics RDK X5, ROS2+Isaac Lab), OriginBot(RDK X5, ROS2+TogetheROS), OriginMan(데스크톱 휴머노이드, ROS2 Humble)

### 2.6 그 외 선전·상하이·항저우 기반 중국 로봇 기업 (공개 자료 기준)
- Leju Robotics(선전, 2016): 독자 SDK+API, 오픈 플랫폼, 오픈 소스
- AgiBot: full-stack 오픈소스(CAD·펌웨어·미들웨어 GitHub 공개), AimDK SDK, Go1/Go2/Go3
- LimX Dynamics(선전): 휴머노이드
- EngineAI(선전): 휴머노이드
- X Square Robot(선전): Great Wall/WALL 파운데이션 모델, Quanta X1/X2
- UBTECH(선전): Walker S1/S3, Alpha2 로봇 SDK(Voice/Action/VAPP)
- Qingbao Robot(상하이): 휴머노이드 바디 + SDK
- Fourier(상하이): GRx 시리즈, N1 SDK, FSA 액추에이터(LGPL 오픈소스), F.A.R.T.S.(텔레옵)

## 3. 중국 로봇 SDK의 특징 (요약)
### 3.1 IoT·산업 자동화에 중점
- 프로토콜: MQTT(엄격)·HTTP/REST·WebRTC·DDS·RTSP(비디오)·Modbus RTU/TCP·OPC UA(산업용)
- 엣지 클라우드: 5G 엣지 클라우드, LPWA(Zigbee/LoRa), CAN/RS485/이더넷, GPIO
- 로컬 IoT 플랫폼: OneNET(알리바바), China Mobile 등
### 3.2 중국 현지화·규제
- Zigbee·LoRa 등 무선 표준은 중국 규정(3C 인증) 준수 필요
- 국내 IoT 플랫폼과 연동 설계
### 3.3 사내 제어 vs 클라우드 제어
- 사내(산업용): PLC/SCADA 연동(Modbus/OPC UA), 필드버스, 5G 엣지, OTA
- 클라우드·서비스용: 모바일 앱(WebRTC/REST), 데이터 분석, OTA

## 4. 오픈소스 로봇 SDK(중국 기반)
- ROS/ros2: 글로벌 오픈소스. 중국은 RDK 보드+ROS2, 국내 미러 소스 운영
- D-Robotics: TogetheROS.Bot(tros.b, ROS2 Foxy/Humble/Jazzy 호환), Boxs 알고리즘 레포, RDK X5/X3
- RoboParty: Roboto Origin(RDK X5, ROS2 Humble, Isaac Lab)
- AgiBot: AimDK, full-stack open source
- Leju: open platform + SDK
- Unitree: open source adaptation + SDK(unitree_IL_lerobot, unitree_ros)
- DeepRobotics: open SDK, 부품 공개
- Ardupilot/Pixhawk: 글로벌 오픈소스(무인기) — 중국·글로벌 공동 생태계

## 5. 음성·로봇 디스패치 SDK (중국 AI 스피커·로봇 연동)
- 상세는 [[중국 음성·로봇 디스패치 SDK]] 참조

## 6. 핵심 의사결정 요약
| 시나리오 | 추천 기술 스택 | 근거 |
|---|---|---|
| 산업용 사내 제어 | MQTT + Modbus/OPC UA + 5G 엣지 + PLC 연동 | 현장 장비·PLC 표준 연동 |
| 서비스 로봇(앱·클라우드) | WebRTC/REST + 모바일 SDK + OTA | 실시간 영상·음성 + 원격 관리 |
| 교육·취미·연구 | ROS 2 + 오픈 SDK, LeRobot 연계 | 유닛트리·하이포머·딥로보틱스 오픈 생태계 |
| 음성 디스패치 | iFlytek AIUI / Xiaomi 小爱 / DuerOS | 중국 AI 스피커 표준 토크 |

## 7. 출처 링크
- 하이포머: https://www.hiwonder.net/app-software , https://github.com/Hiwonder
- 딥로보틱스: https://developer.deeprobotics.cn/resources/ , https://github.com/DeepRoboticsLab/deep-robotics-sdk2
- 선치지위안: https://mia-cat.com/ko/pet-robot/imoochi-review/
- 유닛트리: https://support.unitree.com/home/en/developer/ , https://unitree.com/mobile/opensource/
- D-Robotics: https://developer.d-robotics.cc/tros_doc/en/tros , https://github.com/D-Robotics
- RoboParty/Origin: https://www.originbot.org/en/ , https://originman.guyuehome.com/
- AgiBot: https://x2-aimdk.agibot.com/en/latest/
- Leju: https://dyairstar.com/leju-robotics/
- Fourier: https://github.com/FFTAI
- iFlytek: https://aiui.xfyun.cn/ , https://www.iflybot.com.cn/ , https://www.xfyun.cn/solution/helperSolution
- Xiaomi: https://developers.xiaoai.mi.com/
- DuerOS: https://dueros.baidu.com/didp/main/index , https://dueros.baidu.com/open
- Alibaba Cloud: https://www.alibabacloud.com/zh/product/bot , https://www.alibabacloud.com/en/solutions/ai/data-intelligence
- Tencent: http://open.qq.com/bot
