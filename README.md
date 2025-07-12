# ClearBeauty AI 🌟

Rails 8 + Hotwire + Tailwind CSS + SQLite로 구축된 AI 피부과/성형외과 상담 서비스입니다.

## 🚀 프로젝트 개요

**ClearBeauty AI**는 투명하고 객관적인 미용의료 상담을 제공하는 AI 서비스입니다. 과잉 시술 방지와 정직한 가격 정보 제공을 통해 현명한 미용의료 선택을 도와드립니다.

### 주요 특징

- 🤖 **AI 기반 상담**: GPT-4를 활용한 전문적인 미용의료 상담
- 💰 **투명한 가격 정보**: 숨겨진 비용 없는 명확한 가격 안내
- 🛡️ **과잉 시술 방지**: 객관적인 관점에서 필요한 시술만 추천
- 😌 **압박 없는 상담**: 판매 압박 없는 순수 정보 제공
- 📱 **모바일 최적화**: 반응형 디자인으로 모든 기기에서 이용 가능

## 🛠 기술 스택

### Backend
- **Ruby on Rails 8.0** - 최신 Rails 프레임워크
- **SQLite** - Rails 8의 향상된 SQLite 지원 활용
- **Solid Queue** - Rails 8 기본 job queue 시스템
- **Solid Cache** - Rails 8 기본 캐시 시스템
- **Solid Cable** - Rails 8 기본 WebSocket 시스템

### Frontend
- **Hotwire (Turbo 8 + Stimulus)** - 모던 웹 애플리케이션 프레임워크
- **Tailwind CSS** - 유틸리티 우선 CSS 프레임워크
- **Importmap** - ES6 모듈 지원
- **Propshaft** - Rails 8 기본 asset pipeline

### AI & Services
- **OpenAI API (GPT-4)** - AI 상담 엔진
- **Ruby OpenAI gem** - OpenAI API 통합

### Authentication
- **Rails 8 Authentication** - 내장 인증 시스템

## 🏗 주요 기능

### 1. 랜딩페이지
- 히어로 섹션과 서비스 소개
- 주요 기능 및 장점 설명
- 고객 페인포인트 해결 방안
- 사전예약 시스템

### 2. AI 상담 데모
- 실시간 채팅 인터페이스
- 빠른 질문 버튼 (쌍꺼풀, 보톡스/필러, 여드름 흉터)
- 세션당 5회 제한
- 타이핑 인디케이터 및 실시간 응답

### 3. 사전예약 시스템
- 이메일 기반 사전예약
- 개인정보처리방침 동의
- 마케팅 수신 동의 (선택)
- Turbo 8 기반 실시간 폼 처리

### 4. 관리자 대시보드
- 사전예약 통계 및 관리
- 채팅 사용 현황 분석
- CSV 데이터 다운로드
- 실시간 서비스 모니터링

## 🚀 설치 및 실행

### 필수 요구사항
- Ruby 3.3.0+
- Rails 8.0+
- SQLite 3.8+
- Node.js (Tailwind CSS 빌드용)

### 설치 과정

1. **저장소 클론**
   ```bash
   git clone <repository-url>
   cd clearbeauty-ai
   ```

2. **의존성 설치**
   ```bash
   bundle install
   ```

3. **데이터베이스 설정**
   ```bash
   bin/rails db:create
   bin/rails db:migrate
   bin/rails db:seed
   ```

4. **환경 변수 설정**
   ```bash
   cp .env.example .env
   # .env 파일에서 OPENAI_API_KEY 설정
   ```

5. **Tailwind CSS 빌드**
   ```bash
   bin/rails tailwindcss:build
   ```

6. **서버 실행**
   ```bash
   bin/dev
   ```

7. **브라우저에서 확인**
   - http://localhost:3000 - 메인 페이지
   - http://localhost:3000/demo - AI 상담 데모
   - http://localhost:3000/admin - 관리자 대시보드

## 👤 기본 계정 정보

### 관리자 계정
- 이메일: `admin@clearbeauty.ai`
- 비밀번호: `password123`

## 📁 프로젝트 구조

```
app/
├── controllers/
│   ├── application_controller.rb      # 기본 컨트롤러
│   ├── home_controller.rb            # 랜딩페이지
│   ├── early_accesses_controller.rb  # 사전예약
│   ├── demo_controller.rb            # AI 상담 데모
│   └── admin/
│       └── dashboard_controller.rb   # 관리자 대시보드
├── models/
│   ├── user.rb                       # 사용자 모델
│   ├── early_access.rb              # 사전예약 모델
│   └── chat_message.rb              # 채팅 메시지 모델
├── views/
│   ├── layouts/
│   │   └── application.html.erb     # 메인 레이아웃
│   ├── home/
│   │   └── index.html.erb           # 랜딩페이지
│   ├── demo/
│   │   ├── index.html.erb           # AI 상담 페이지
│   │   └── _*.html.erb              # 채팅 관련 파셜
│   ├── shared/
│   │   └── _*.html.erb              # 공통 파셜
│   └── admin/
│       └── dashboard/
│           └── index.html.erb       # 관리자 대시보드
├── javascript/
│   └── controllers/
│       ├── chat_controller.js       # 채팅 기능
│       └── form_controller.js       # 폼 처리
├── jobs/
│   └── openai_response_job.rb       # OpenAI API 호출
└── services/
    └── openai_service.rb            # OpenAI 서비스
```

## 🔧 Rails 8 새 기능 활용

### 1. Authentication
```ruby
# Rails 8 내장 인증 시스템 사용
class ApplicationController < ActionController::Base
  include Authentication
end
```

### 2. Solid Queue
```ruby
# Rails 8 기본 job queue 시스템
class OpenaiResponseJob < ApplicationJob
  queue_as :default
  
  def perform(session_id, user_message)
    # OpenAI API 호출 및 응답 처리
  end
end
```

### 3. Turbo 8 Features
```erb
<!-- Turbo 8 morphing과 streams 활용 -->
<%= turbo_stream_from "chat_#{@session_id}" %>
```

### 4. Normalizes (Rails 8)
```ruby
# 모델에서 데이터 정규화
class EarlyAccess < ApplicationRecord
  normalizes :email, with: ->(email) { email.strip.downcase }
end
```

## 🎨 디자인 시스템

### 색상 팔레트
- **Primary**: Teal (청록색) - 신뢰감과 깨끗함
- **Secondary**: Gray - 전문성과 안정감
- **Accent**: 그라데이션 - 모던하고 친근함

### 컴포넌트
- **버튼**: Primary, Secondary 스타일
- **카드**: 그림자와 호버 효과
- **폼**: 포커스 상태와 유효성 검사
- **채팅**: 사용자/AI 구분되는 버블

## 🔒 보안 및 개인정보

- CSRF 보호 활성화
- 개인정보처리방침 동의 필수
- 익명 채팅 시스템
- 세션 기반 사용 제한

## 📊 모니터링 및 분석

### 관리자 대시보드 메트릭
- 총 사전예약 수
- 마케팅 동의 비율
- 채팅 세션 수
- 평균 세션당 메시지 수
- 변환율 (채팅 → 사전예약)

## 🚀 배포

### Kamal 2 (Rails 8 기본 배포 도구)
```bash
# 배포 설정
bin/rails generate kamal:install

# 배포 실행
kamal deploy
```

### 환경 변수 설정
```bash
# .kamal/secrets
OPENAI_API_KEY=your_openai_api_key
RAILS_MASTER_KEY=your_rails_master_key
```

## 🤝 기여하기

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 라이선스

이 프로젝트는 MIT 라이선스 하에 배포됩니다.

## 📞 문의

- 프로젝트 링크: [GitHub Repository]
- 이슈 제보: [GitHub Issues]

---

**ClearBeauty AI** - 투명하고 정직한 미용의료 상담의 새로운 표준 ✨
