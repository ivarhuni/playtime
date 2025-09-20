import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:la/application/auto_dj/auto_dj_cubit.dart';
import 'package:la/presentation/auto_dj/widgets/dual_dj_widget.dart';
import 'package:la/presentation/core/widgets/organisms/import.dart';
import 'package:la/presentation/core/widgets/templates/import.dart';
import 'package:la/setup.dart';

class AutoDjPage extends StatelessWidget {
  const AutoDjPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AutoDjCubit>(
      create: (BuildContext context) {
        return getIt<AutoDjCubit>()..init();
      },
      child: const LaScaffold(
        appBar: LaAppBar(
          title: 'Auto DJ',
          showBack: false,
        ),
        child: DualDjWidget(),
      ),
    );
  }
}
