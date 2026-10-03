import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/entries/domain/entities/channel_setting.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';

/// The payment channels, with the vendor's choice to hide or show each; `null` until the first read.
class ChannelsCubit extends Cubit<List<ChannelSetting>?> {
  final WatchChannelsUseCase watchChannelsUseCase;
  final SetChannelHiddenUseCase setChannelHiddenUseCase;

  ChannelsCubit(
      {required this.watchChannelsUseCase,
      required this.setChannelHiddenUseCase})
      : super(null) {
    _subscription = watchChannelsUseCase().listen(emit);
  }

  late final StreamSubscription<List<ChannelSetting>> _subscription;

  Future<void> setHidden(String channelId, bool hidden) =>
      setChannelHiddenUseCase(channelId, hidden);

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
