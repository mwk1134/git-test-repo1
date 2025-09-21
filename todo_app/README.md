# 할 일 목록 앱 (Todo App)

플러터로 개발된 간단한 할 일 목록 관리 앱입니다.

## 주요 기능

- ✅ 할 일 추가
- ✅ 할 일 완료/미완료 토글
- ✅ 할 일 삭제
- ✅ 데이터 로컬 저장 (SharedPreferences)
- ✅ 깔끔한 Material Design UI

## 실행 방법

1. Flutter SDK가 설치되어 있는지 확인하세요
2. 프로젝트 디렉토리로 이동합니다:
   ```bash
   cd D:\20.cargomarket\flutter_prac\todo_app
   ```
3. 의존성을 설치합니다:
   ```bash
   flutter pub get
   ```
4. 앱을 실행합니다:
   ```bash
   flutter run
   ```

## 사용된 패키지

- `shared_preferences`: 로컬 데이터 저장
- `cupertino_icons`: 아이콘

## 앱 구조

- `main.dart`: 메인 앱 파일
- `TodoItem`: 할 일 데이터 모델
- `TodoListPage`: 메인 화면 위젯

## 스크린샷

앱은 다음과 같은 기능을 제공합니다:
- 상단에 할 일 추가 입력 필드
- 할 일 목록 (체크박스, 제목, 생성일, 삭제 버튼)
- 완료된 할 일은 취소선으로 표시
- 빈 상태일 때 안내 메시지 표시