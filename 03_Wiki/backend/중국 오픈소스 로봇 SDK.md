---
created: 2026-11-27
status: 승인
security: 일반
status_updated: 2026-11-27
tags: [robotics, sdk, china, opensource, ROS2]
---

# 중국 오픈소스 로봇 SDK (2026-11)

- 상위 카테고리: [[backend]]
- 관련: [[로봇 SDK·브리지 패턴]], [[중국 로봇 기업·플랫폼 공식 SDK 현황]]
- 조사 시점: 2026-11-27

## 1. 개요
- 중국 기반 로봇 오픈소스 프로젝트: ROS/ros2를 네이티브로 사용하거나, ROS2 위에 자체 OS를 얹은 형태(D-Robotics TogetheROS, OriginBot 등)
- ROS 2의 글로벌 스택(Navigation2·MoveIt)은 중국 플랫폼과 호환되는 통로로 작동

## 2. 주요 프로젝트
| 프로젝트 | 성격 | 구성 | 출처 |
|---|---|---|---|
| ROS/ros2 | 글로벌 오픈소스 미들웨어 | ROS2 Foxy/Humble/Jazzy, 국내 미러 소스 | https://docs.ros.org/ |
| D-Robotics TogetheROS.Bot | 중국 로봇 제조사 자체 OS | ROS2 Foxy/Humble/Jazzy 호환, RDK 보드, Boxs 알고리즘 | https://developer.d-robotics.cc/tros_doc/en/tros |
| OriginBot | 오픈 소스 지능 로봇 키트 | ROS2 + TogetheROS, RDK X5, SLAM/내비게이션 | https://www.originbot.org/en/ |
| OriginMan | 데스크톱 휴머노이드 키트 | ROS2 Humble, RDK X5, 20 DOF, 휴대폰 앱 제어 | https://originman.guyuehome.com/ |
| Roboto Origin | 풀스택 오픈 소스 휴머노이드 | D-Robotics RDK X5, ROS2 Humble, Isaac Lab | https://github.com/guyuehome/originbot |
| AgiBot | 휴머노이드 | full-stack 오픈소스(CAD·펌웨어·미들웨어), AimDK | https://x2-aimdk.agibot.com/en/latest/ |
| Leju Robotics | 휴머노이드 | 독자 SDK+API, 오픈 플랫폼, 오픈 소스 | https://dyairstar.com/leju-robotics/ |
| Unitree | 4족·휴머노이드 | open source adaptation + unitree_IL_lerobot·unitree_ros | https://unitree.com/mobile/opensource/ |
| DeepRobotics | 4족·휴머노이드 | Open SDK, 부품 공개 | https://github.com/DeepRoboticsLab/deep-robotics-sdk2 |
| Ardupilot/Pixhawk | 글로벌 오픈소스 무인기 | 중국·글로벌 공동 생태계 | https://ardupilot.org/ , https://px4.io/ |

## 3. 오픈소스 SDK의 특징
- 중국 기업은 자체 하드웨어 보드(RDK X5/X3 등)를 전제로 ROS2 위에 '로봇 OS'를 제공하는 구조
- 글로벌 ROS2 패키지(Navigation2·MoveIt)는 중국 플랫폼에서도 구동되는 공통 통로
- 중국은 공식 ROS2 소스 미러를 운영해 다운로드 속도 개선

## 4. 핵심 의사결정 요약
- 빠른 프로토타입: D-Robotics TogetheROS + RDK 보드(사전 패키지+예제 풍부)
- 연구·학습: RoboParty Roboto Origin(ROS2+Isaac Lab 완전 공개)
- 산업용: 딥로보틱스·아그로봇(AgiBot) 공식 SDK + ROS2
- 무인정찰·드론: Ardupilot/Pixhawk(글로벌) — 중국 로봇 SDK와는 별개 카테고리
