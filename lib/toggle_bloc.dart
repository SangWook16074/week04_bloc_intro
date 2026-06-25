import 'package:flutter_bloc/flutter_bloc.dart';

/// ───────────────────────── Event(이벤트) ─────────────────────────
/// Bloc은 Cubit과 달리 "무슨 일이 일어났는가"를 Event로 표현한다.
/// 화면에서 메서드를 직접 부르는 대신 `add(이벤트)`로 이벤트를 보낸다.
///
/// sealed class를 쓰면 가능한 이벤트 종류를 한곳에 모아 둘 수 있어
/// 입문자가 "이 Bloc은 어떤 이벤트를 받는가"를 한눈에 파악하기 좋다.
sealed class ToggleEvent {
  const ToggleEvent();
}

/// 토글 버튼이 눌렸다는 사실을 나타내는 이벤트.
class TogglePressed extends ToggleEvent {
  const TogglePressed();
}

/// ───────────────────────── State(상태) ─────────────────────────
/// 상태는 화면이 보여 줄 데이터다. 여기서는 켜짐/꺼짐 여부 하나(isOn).
class ToggleState {
  final bool isOn;

  const ToggleState({required this.isOn});
}

/// ───────────────────────── Bloc ─────────────────────────
/// [ToggleBloc]은 Event를 받아서 State를 내보내는 상태 관리 도구다.
///
/// 핵심 개념
/// - Bloc<이벤트타입, 상태타입>을 상속한다.
/// - 생성자에서 `super(초기상태)`로 첫 상태를 정한다.
/// - `on<이벤트>(핸들러)`로 "이 이벤트가 오면 이렇게 처리하라"를 등록한다.
/// - 핸들러 안에서 `emit(새상태)`로 상태를 바꾼다.
class ToggleBloc extends Bloc<ToggleEvent, ToggleState> {
  ToggleBloc() : super(const ToggleState(isOn: false)) {
    // TogglePressed 이벤트가 들어오면 isOn 값을 뒤집어서 새 상태를 emit 한다.
    on<TogglePressed>((event, emit) {
      emit(ToggleState(isOn: !state.isOn));
    });
  }
}
