import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'counter_cubit.dart';
import 'toggle_bloc.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Week04 Bloc 입문',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

/// 두 예제(Cubit, Bloc)를 탭으로 나눠서 보여 주는 화면.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // DefaultTabController로 탭 두 개(Cubit / Bloc)를 구성한다.
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Week04 · Bloc 입문'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Cubit 예제'),
              Tab(text: 'Bloc 예제'),
            ],
          ),
        ),
        body: const TabBarView(children: [CounterTab(), ToggleTab()]),
      ),
    );
  }
}

/// ───────────────────────── Cubit 예제 화면 ─────────────────────────
class CounterTab extends StatelessWidget {
  const CounterTab({super.key});

  @override
  Widget build(BuildContext context) {
    // BlocProvider: Cubit(또는 Bloc) 인스턴스를 만들어서 이 위젯 하위 트리에 "제공"한다.
    // 하위 위젯들은 context.read / context.watch / BlocBuilder로 이 Cubit에 접근할 수 있다.
    return BlocProvider(
      create: (_) => CounterCubit(),
      child: const CounterView(),
    );
  }
}

class CounterView extends StatelessWidget {
  const CounterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('현재 카운터 값'),
          const SizedBox(height: 8),
          // BlocBuilder: 상태가 바뀔 때마다(builder가) 다시 호출되어 화면을 새로 그린다.
          // <CounterCubit, int>에서 int는 CounterCubit이 다루는 상태 타입이다.
          BlocBuilder<CounterCubit, int>(
            builder: (context, count) {
              // 여기서 count가 곧 현재 상태값(Cubit의 state)이다.
              return Text(
                '$count',
                style: Theme.of(context).textTheme.displayMedium,
              );
            },
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // context.read<CounterCubit>(): Cubit 인스턴스를 한 번 꺼내서 메서드를 호출한다.
              // read는 "다시 그릴 필요 없는" 콜백(버튼 onPressed 등)에서 쓴다.
              FilledButton(
                onPressed: () => context.read<CounterCubit>().decrement(),
                child: const Text('−1'),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: () => context.read<CounterCubit>().reset(),
                child: const Text('리셋'),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () => context.read<CounterCubit>().increment(),
                child: const Text('+1'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ───────────────────────── Bloc 예제 화면 ─────────────────────────
class ToggleTab extends StatelessWidget {
  const ToggleTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => ToggleBloc(), child: const ToggleView());
  }
}

class ToggleView extends StatelessWidget {
  const ToggleView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('전원 스위치 (Bloc)'),
          const SizedBox(height: 16),
          // Cubit과 동일하게 BlocBuilder로 상태를 구독한다.
          // 다만 상태 타입이 ToggleState라는 점이 다르다.
          BlocBuilder<ToggleBloc, ToggleState>(
            builder: (context, state) {
              return Column(
                children: [
                  Icon(
                    state.isOn ? Icons.lightbulb : Icons.lightbulb_outline,
                    size: 96,
                    color: state.isOn ? Colors.amber : Colors.grey,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.isOn ? '켜짐(ON)' : '꺼짐(OFF)',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 24),
                  Switch(
                    value: state.isOn,
                    // Cubit은 메서드를 직접 부르지만, Bloc은 add(이벤트)로 "사건"을 보낸다.
                    // 보낸 이벤트는 ToggleBloc의 on<TogglePressed> 핸들러가 처리한다.
                    onChanged: (_) =>
                        context.read<ToggleBloc>().add(const TogglePressed()),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () =>
                context.read<ToggleBloc>().add(const TogglePressed()),
            child: const Text('토글 버튼으로도 가능'),
          ),
        ],
      ),
    );
  }
}
