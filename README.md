# Week 04 · Bloc 입문 (Cubit → Bloc)

<!-- repo-banner -->
> 📦 이 저장소는 [**Flutter 12주 코드랩**](https://github.com/SangWook16074) 시리즈의 한 챕터입니다.
> 루트 저장소에서 git submodule로 묶여 있으며, 단독으로도 실행됩니다.
>
> ```bash
> flutter pub get && flutter run
> ```

지난 주차까지는 `setState`로 상태를 관리했다. 이번 주에는 화면(UI)과 상태 로직을
분리해 주는 상태 관리 패키지 **flutter_bloc**을 만난다. 가장 쉬운 **Cubit**부터
시작해서, 한 걸음 더 나아간 **Bloc**까지 단계적으로 익힌다.

## 🎯 목표

- `setState` 없이도 상태가 바뀌면 화면이 자동으로 갱신되는 흐름을 이해한다.
- **Cubit**: 메서드를 직접 불러서 상태를 바꾸는 가장 단순한 방식을 익힌다.
- **Bloc**: "무슨 일이 일어났는가"를 **Event**로 표현하고, **State**를 분리하는 방식을 익힌다.
- `BlocProvider` / `BlocBuilder` / `context.read` / `context.watch`의 역할을 구분한다.
- Cubit과 Bloc을 **언제 무엇으로** 골라야 하는지 감을 잡는다.

## 🧰 사전 준비

- Flutter SDK 설치 및 `flutter doctor` 통과 (week01 참고)
- 이 프로젝트에는 이미 패키지가 추가되어 있다:
  ```yaml
  dependencies:
    flutter_bloc: ^9.1.1
  ```
  직접 추가할 때는 프로젝트 폴더에서:
  ```bash
  flutter pub add flutter_bloc
  ```
- 상태 관리 개념이 처음이라면 상위 문서 [`../docs/architecture.md`](../docs/architecture.md)도 함께 읽어 두면 좋다.

## 🪜 단계별 따라가기

### ① Cubit이란? (`lib/counter_cubit.dart`)

Cubit은 "상태를 담아 두고, 메서드로 바꾸는 작은 상자"다.

```dart
class CounterCubit extends Cubit<int> {
  CounterCubit() : super(0); // 초기 상태 = 0

  void increment() => emit(state + 1); // emit으로 새 상태를 내보낸다
  void decrement() => emit(state - 1);
  void reset() => emit(0);
}
```

- `Cubit<int>` — 다루는 상태 타입을 꺾쇠 안에 적는다(여기선 정수).
- `super(0)` — 처음 상태값.
- `emit(새값)` — 상태를 바꾸고, 구독 중인 화면에 "갱신해!"라고 알린다.
- **Event가 없다.** 그냥 메서드를 부르면 끝. 이게 Cubit의 핵심 장점(단순함)이다.

> ✅ 체크포인트: `emit`을 부르지 않으면 `state`를 바꿔도 화면은 그대로다. 상태 변경은 반드시 `emit`을 통해야 한다.

### ② BlocProvider / BlocBuilder (`lib/main.dart`)

만든 Cubit을 화면에 연결하는 두 위젯을 본다.

```dart
// 1) BlocProvider: Cubit 인스턴스를 만들어 하위 위젯들에게 "제공"한다.
BlocProvider(
  create: (_) => CounterCubit(),
  child: const CounterView(),
);

// 2) BlocBuilder: 상태가 바뀔 때마다 builder가 다시 불려 화면을 새로 그린다.
BlocBuilder<CounterCubit, int>(
  builder: (context, count) => Text('$count'),
);

// 3) context.read: 인스턴스를 꺼내 메서드를 호출한다(버튼 콜백 등).
onPressed: () => context.read<CounterCubit>().increment(),
```

각 도구의 역할 정리:

| 도구 | 역할 | 언제 쓰나 |
| --- | --- | --- |
| `BlocProvider` | Cubit/Bloc을 만들어 하위 트리에 공급 | 화면 상단에서 한 번 |
| `BlocBuilder` | 상태가 바뀌면 그 부분만 다시 그림 | **값을 보여 줄 때** |
| `context.read<T>()` | 인스턴스를 한 번 꺼냄(다시 안 그림) | **메서드 호출(버튼 등)** |
| `context.watch<T>()` | 상태를 구독해 build를 다시 트리거 | build 안에서 값을 직접 읽을 때 |

> ⚠️ 흔한 오류: 버튼 `onPressed`에서 `context.watch`를 쓰면 안 된다. 콜백에서는 다시 그릴 필요가 없으니 `context.read`를 쓴다. 반대로 build 본문에서 값을 읽을 땐 `read`가 아니라 `watch`(또는 `BlocBuilder`)를 써야 화면이 갱신된다.

### ③ Bloc과 Event / State (`lib/toggle_bloc.dart`)

Bloc은 Cubit에서 한 단계 나아간다. 메서드를 직접 부르지 않고,
**"무슨 일이 일어났는가(Event)"**를 보내면 Bloc이 처리해서 **State**를 내보낸다.

```dart
// Event: 일어난 사건
sealed class ToggleEvent {}
class TogglePressed extends ToggleEvent {}

// State: 화면이 보여 줄 데이터
class ToggleState {
  final bool isOn;
  const ToggleState({required this.isOn});
}

// Bloc: Event를 받아 State를 emit
class ToggleBloc extends Bloc<ToggleEvent, ToggleState> {
  ToggleBloc() : super(const ToggleState(isOn: false)) {
    on<TogglePressed>((event, emit) {
      emit(ToggleState(isOn: !state.isOn));
    });
  }
}
```

화면에서는 메서드 호출 대신 **이벤트를 add** 한다:

```dart
context.read<ToggleBloc>().add(const TogglePressed());
```

> ✅ 체크포인트: Bloc의 흐름은 항상 **add(이벤트) → on<이벤트> 핸들러 → emit(상태) → 화면 갱신**이다. 이 한 줄을 외워 두자.

### ④ Cubit vs Bloc — 언제 무엇을?

| | **Cubit** | **Bloc** |
| --- | --- | --- |
| 상태 바꾸는 법 | 메서드 직접 호출 | Event를 `add` |
| Event 필요? | ❌ 없음 | ✅ 있음 |
| 코드 양 | 적음(간단) | 조금 많음 |
| 추적/로깅 | 어려움 | "어떤 이벤트로 바뀌었나"가 명확 |
| 추천 상황 | 단순한 값/토글/카운터 | 사건 종류가 많고 흐름을 추적해야 할 때 |

정리: **처음엔 Cubit으로 시작**하고, 화면 동작이 복잡해져서 "어떤 사건 때문에
상태가 이렇게 됐는지" 추적이 필요해지면 **Bloc으로 확장**하면 된다.

## ▶️ 실행

```bash
flutter pub get
flutter run
```

- 상단 탭으로 **Cubit 예제 / Bloc 예제**를 전환할 수 있다.
- 정적 분석(경고 점검)은 다음 명령으로 한다:
  ```bash
  flutter analyze
  ```
- 테스트(`flutter test`)는 이 코드랩에서는 **12주차부터** 다룬다. 지금은 직접 실행해 눈으로 확인하는 데 집중한다.

## 🚀 도전 과제

1. **카운터 한도 만들기**: `CounterCubit`에 `incrementBy(int amount)` 메서드를 추가하고, 값이 10을 넘지 못하도록 `emit` 전에 조건을 건다.
2. **Bloc에 새 이벤트 추가**: `ToggleBloc`에 `ToggleReset` 이벤트를 추가해 항상 OFF로 되돌리는 버튼을 만든다(`on<ToggleReset>` 핸들러 작성).
3. **BlocListener 맛보기**: 토글이 ON이 될 때 `SnackBar('켜졌어요!')`를 띄우도록 `BlocListener`(또는 `BlocConsumer`)를 화면에 추가해 본다.

---

다음 주(**week05 · 클린 아키텍처**)에서는 이렇게 분리한 상태 로직을 어디에 두어야
하는지, UI·도메인·데이터 계층으로 나누는 방법으로 이어진다. 전체 흐름은
[`../docs/architecture.md`](../docs/architecture.md)에서 확인할 수 있다.
