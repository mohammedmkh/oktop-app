import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/entries/domain/entities/channel_setting.dart';
import 'package:oktop_app/features/entries/presentation/cubit/channels_cubit.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

/// Hide the payment channels the vendor does not use, so they do not appear when recording.
class ChannelsView extends StatelessWidget {
  const ChannelsView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(t.channelsTitle)),
      body: BlocBuilder<ChannelsCubit, List<ChannelSetting>?>(
        builder: (context, channels) {
          if (channels == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            children: [
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(t.channelsHint)),
              for (final c in channels)
                SwitchListTile(
                  title: Text(c.label),
                  value: !c.hidden,
                  onChanged: (shown) async {
                    await context.read<ChannelsCubit>().setHidden(c.id, !shown);
                    if (context.mounted) context.read<SyncCubit>().syncSoon();
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
