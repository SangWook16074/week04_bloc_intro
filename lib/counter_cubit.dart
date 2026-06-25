import 'package:flutter_bloc/flutter_bloc.dart';

/// [CounterCubit]은 가장 단순한 형태의 상태 관리 도구인 "Cubit"이다.
///
/// 핵심 개념
/// - Cubit<상태타입>을 상속한다. 여기서는 상태가 정수(int) 하나뿐이라 `Cubit<int>`.
/// - 생성자에서 `super(초기값)`으로 처음 상태를 정한다.
/// - 상태를 바꿀 때는 `emit(새상태)`를 호출한다. emit이 불리면 화면(BlocBuilder)이 다시 그려진다.
/// - Cubit은 Bloc과 달리 "Event"가 없다. 그냥 메서드를 직접 호출해서 상태를 바꾼다.
class CounterCubit extends Cubit<int> {
  // 초기 상태(카운터 값)는 0으로 시작한다.
  CounterCubit() : super(0);

  // state는 현재 상태값이다. emit으로 새 값을 내보내면 구독 중인 위젯이 갱신된다.
  void increment() => emit(state + 1);

  void decrement() => emit(state - 1);

  // 0으로 되돌린다.
  void reset() => emit(0);
}
