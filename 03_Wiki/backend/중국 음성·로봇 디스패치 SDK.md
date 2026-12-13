---
created: 2026-11-27
status: 승인
security: 일반
status_updated: 2026-11-27
tags: [robotics, voice, dispatch, ai speaker, 중국 음성]
---

# 중국 음성·로봇 디스패치 SDK (2026-11)

- 상위 카테고리: [[backend]]
- 관련: [[로봇 SDK·브리지 패턴]], [[중국 로봇 기업·플랫폼 공식 SDK 현황]]
- 조사 시점: 2026-11-27

## 1. 중국 AI 스피커·로봇 음성 플랫폼 요약
| 플랫폼 | 회사 | 성격 | 개발자 진입점 |
|---|---|---|---|
| AIUI | iFlytek(科大讯飞) | 음성 인식/합성/의미 이해, 40+ 언어, 200+ 스킬 | https://aiui.xfyun.cn/ |
| 小爱 | Xiaomi(소미) | 음성 서비스, 시각화 NLU 스킬 개발, IoT 연동 | https://developers.xiaoai.mi.com/ |
| DuerOS | Baidu(바이두) | 스마트 스피커/로봇 음성, 스마트홈·스킬 플랫폼 | https://dueros.baidu.com/didp/main/index |
| 智能语音 | Alibaba Cloud(알리바바 클라우드) | 음성 인식/합성(다단말기 SDK), 대화봇 | https://www.alibabacloud.com/zh/product/bot |
| Robot 오픈 플랫폼 | Tencent(텅쉰) | 로봇 오픈 플랫폼 | http://open.qq.com/bot |

## 2. 주요 플랫폼 상세
### 2.1 iFlytek AIUI
- AIUI 오픈 플랫폼: 음성 인식/합성/의미 이해, 다국어(일본·러시아·한국의 40+ 언어), 200+ 공식 스킬, 10+ 산업 의미, 15개 해외 다국어 능력
- 로봇 특화: 로봇 음성 상호작용 솔루션(센서·내비게이션·모바일 상호작용), 智能语音背包(하드웨어 변경 없이 5분 내 음성 출력), 다모달 인터랙션 보드, USB 사운드 카드
- 출처: https://aiui.xfyun.cn/ , https://www.iflybot.com.cn/ , https://www.xfyun.cn/solution/helperSolution

### 2.2 Xiaomi 小爱 오픈 플랫폼
- 음성 서비스 플랫폼: SDK·마이크 어레이, 독립 기기/블루투스 기기 앱 연동
- 技能开发平台: 시각화 NLU 모델링, 스킬 개발·테스트·배치(무료 템플릿)
- 지원: Windows/iOS/C++/Android/Linux
- 출처: https://developers.xiaoai.mi.com/

### 2.3 Baidu DuerOS
- DuerOS 오픈 플랫폼: 스마트 홈 오픈 플랫폼(클라우드-클라우드·Wi-Fi 직연결·블루투스 mesh), 스킬 오픈 플랫폼(시각화 스킬 개발)
- 로봇 솔루션: 음성·의미 인식 부정확, 서비스 루프 부족을 해결
- 출처: https://dueros.baidu.com/didp/main/index , https://dueros.baidu.com/open

### 2.4 Alibaba Cloud
- Intelligent Speech Interaction: 음성 인식/합성, 웨이크업, 다단말기 SDK
- Intelligent Robot: 챗봇 플랫폼(웹사이트·모바일·로봇 클라이언트)
- AliGenie 오픈 플랫폼: 음성 상호작용 능력 개방
- 출처: https://www.alibabacloud.com/zh/product/bot , https://www.alibabacloud.com/en/solutions/ai/data-intelligence , https://www.alibabacloud.com/blog/593814

### 2.5 Tencent
- Robot 오픈 플랫폼: open.qq.com/bot
- 출처: https://github.com/jonytian/Prometheus (공개 저장소 경유 확인)

## 3. 핵심 의사결정 요약
- 중국 내 서비스 로봇 앱/스피커 연동: iFlytek AIUI(음성 품질·다국어) 또는 Xiaomi 小爱(생태계·SDK)
- 스마트홈 연동: DuerOS(로봇 솔루션 풍부) 또는 AliGenie(음성 생태계)
- 산업용 고객: 클라우드 스피커 연동보다 클라우드 로봇 제어(MQTT/HTTP) 우선, 음성은 서비스 레이어만 연동
- 선택 기준: 다국어 지원(중국어·영어), 오프라인/프라이빗 배포 필요 여부, 기존 IoT 플랫폼과의 정합성
