import 'package:flutter/material.dart' show ColorScheme, Icons;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:denial_flutter_sdk/state.dart';
import 'package:denial_flutter_sdk/system_services.dart' show Haptic;

import '../theme/phone_scheme.dart';
import 'quick_settings_dialogs.dart' show PhoneSwitch, QsDialogClose;

// EvolutionX's screen record dialog (Evolution-X frameworks_base 5bde9ab48f67:
// screenrecord/ScreenRecordPermissionDialogDelegate +
// ScreenRecordPermissionContentManager + screen_share_dialog.xml +
// screen_record_options.xml): 30 dp primary icon, "Record your screen?"
// centred title, 72 dp target pill ("Record this screen"), Record audio row
// (audio source dropdown + switch; picking an item turns audio on), EvolutionX
// extras (Lower quality, Skip timer; HEVC is hidden when no hardware HEVC
// encoder exists, matching EvolutionX), warning text, Cancel bordered + Start
// filled buttons.

/// The dialog's card, for [showQuickSettingsDialog].
class ScreenRecordDialog extends ConsumerStatefulWidget {
  const ScreenRecordDialog({
    super.key,
    required this.close,
    required this.onStart,
  });

  final QsDialogClose close;
  final ValueChanged<ScreenRecordingOptions> onStart;

  @override
  ConsumerState<ScreenRecordDialog> createState() => _ScreenRecordDialogState();
}

class _ScreenRecordDialogState extends ConsumerState<ScreenRecordDialog> {
  late bool _audioEnabled;
  late ScreenRecordingAudioSource _audioSource;
  late bool _lowQuality;
  late bool _skipTimer;
  bool _audioMenuOpen = false;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(screenRecordingProvider).options;
    _audioEnabled = saved.audioEnabled;
    _audioSource = saved.audioSource;
    _lowQuality = saved.lowQuality;
    _skipTimer = saved.skipTimer;
  }

  String _audioLabel(ScreenRecordingAudioSource source) => switch (source) {
    ScreenRecordingAudioSource.internal => 'Device audio',
    ScreenRecordingAudioSource.mic => 'Microphone',
    ScreenRecordingAudioSource.both => 'Device audio and microphone',
  };

  void _toggleAudio() {
    Haptic.switchToggle.play();
    setState(() {
      _audioEnabled = !_audioEnabled;
      if (!_audioEnabled) _audioMenuOpen = false;
    });
  }

  void _pickAudioSource(ScreenRecordingAudioSource source) {
    Haptic.click.play();
    setState(() {
      _audioSource = source;
      // ScreenRecordPermissionContentManager$initRecordOptionsView$7:
      // selecting an audio source enables the audio switch.
      _audioEnabled = true;
      _audioMenuOpen = false;
    });
  }

  void _start() {
    Haptic.click.play();
    final options = ScreenRecordingOptions(
      audioEnabled: _audioEnabled,
      audioSource: _audioSource,
      lowQuality: _lowQuality,
      skipTimer: _skipTimer,
    );
    widget.onStart(options);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = phoneSchemeOf(context);
    return SingleChildScrollView(
      // screen_share_dialog.xml: dialog_side_padding 24, top 24, bottom 18.
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // screen_share_dialog_icon: 30 dp, materialColorPrimary.
          Center(
            child: Icon(
              Icons.radio_button_checked_rounded,
              size: 30,
              color: scheme.primary,
            ),
          ),
          // screenrecord_title_margin_top: 20 dp.
          const SizedBox(height: 20),
          // TextAppearance.Dialog.Title: 24 sp on 32, centred.
          Text(
            'Record your screen?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              height: 32 / 24,
              color: scheme.onSurface,
            ),
          ),
          // screenrecord_spinner_margin: 24 dp top & bottom, 72 dp height,
          // 28 dp corner radius, 20 dp horizontal padding.
          const SizedBox(height: 24),
          Container(
            height: 72,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(28),
            ),
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'Record this screen',
              style: TextStyle(
                fontSize: 16,
                height: 24 / 16,
                fontWeight: FontWeight.w500,
                color: scheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 24),
          // screen_record_options.xml: Record audio row.
          Row(
            children: <Widget>[
              Icon(
                Icons.mic_none_rounded,
                size: 24,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _audioMenuOpen = !_audioMenuOpen),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Record audio',
                                style: TextStyle(
                                  fontSize: 16,
                                  height: 22 / 16,
                                  color: scheme.onSurface,
                                ),
                              ),
                              Text(
                                _audioLabel(_audioSource),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 18 / 14,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          _audioMenuOpen
                              ? Icons.arrow_drop_up_rounded
                              : Icons.arrow_drop_down_rounded,
                          size: 24,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggleAudio,
                child: SizedBox(
                  height: 48,
                  child: Center(child: PhoneSwitch(value: _audioEnabled)),
                ),
              ),
            ],
          ),
          if (_audioMenuOpen) ...<Widget>[
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _AudioChoiceRow(
                    title: 'Device audio',
                    subtitle:
                        'Sound from your device, like music, calls, and ringtones',
                    selected: _audioSource == ScreenRecordingAudioSource.internal,
                    scheme: scheme,
                    onTap: () =>
                        _pickAudioSource(ScreenRecordingAudioSource.internal),
                  ),
                  _AudioChoiceRow(
                    title: 'Microphone',
                    selected: _audioSource == ScreenRecordingAudioSource.mic,
                    scheme: scheme,
                    onTap: () =>
                        _pickAudioSource(ScreenRecordingAudioSource.mic),
                  ),
                  _AudioChoiceRow(
                    title: 'Device audio and microphone',
                    selected: _audioSource == ScreenRecordingAudioSource.both,
                    scheme: scheme,
                    onTap: () =>
                        _pickAudioSource(ScreenRecordingAudioSource.both),
                  ),
                ],
              ),
            ),
          ],
          // EvolutionX: Lower quality.
          const SizedBox(height: 18),
          _OptionSwitchRow(
            icon: Icons.high_quality_outlined,
            title: 'Lower quality',
            summary: 'For smaller file size',
            value: _lowQuality,
            scheme: scheme,
            onToggle: () {
              Haptic.switchToggle.play();
              setState(() => _lowQuality = !_lowQuality);
            },
          ),
          // EvolutionX: Skip timer.
          const SizedBox(height: 18),
          _OptionSwitchRow(
            icon: Icons.timer_off_outlined,
            title: 'Skip timer',
            summary: 'Remove the 3 second wait',
            value: _skipTimer,
            scheme: scheme,
            onToggle: () {
              Haptic.switchToggle.play();
              setState(() => _skipTimer = !_skipTimer);
            },
          ),
          // screenrecord_options_padding_bottom: 16 dp.
          const SizedBox(height: 16),
          // text_warning: TextAppearance.Dialog.Body.Message (14 sp, 20 dp).
          Text(
            'When you’re recording your entire screen, anything shown on your '
            'screen is recorded. So be careful with things like passwords, '
            'payment details, messages, photos, and audio and video.',
            style: TextStyle(
              fontSize: 14,
              height: 20 / 14,
              color: scheme.onSurfaceVariant,
            ),
          ),
          // screenrecord_buttons_margin_top: 20 dp.
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              _DialogButton(
                label: 'Cancel',
                filled: false,
                scheme: scheme,
                onTap: widget.close.call,
              ),
              const SizedBox(width: 8),
              _DialogButton(
                label: 'Start',
                filled: true,
                scheme: scheme,
                onTap: _start,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OptionSwitchRow extends StatelessWidget {
  const _OptionSwitchRow({
    required this.icon,
    required this.title,
    required this.summary,
    required this.value,
    required this.scheme,
    required this.onToggle,
  });

  final IconData icon;
  final String title;
  final String summary;
  final bool value;
  final ColorScheme scheme;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onToggle,
    child: Row(
      children: <Widget>[
        Icon(icon, size: 24, color: scheme.onSurfaceVariant),
        const SizedBox(width: 18),
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    height: 22 / 16,
                    color: scheme.onSurface,
                  ),
                ),
                Text(
                  summary,
                  style: TextStyle(
                    fontSize: 14,
                    height: 18 / 14,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          height: 48,
          child: Center(child: PhoneSwitch(value: value)),
        ),
      ],
    ),
  );
}

class _AudioChoiceRow extends StatelessWidget {
  const _AudioChoiceRow({
    required this.title,
    this.subtitle,
    required this.selected,
    required this.scheme,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: selected
          ? scheme.secondaryContainer.withValues(alpha: 0.5)
          : null,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    height: 20 / 15,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    color: scheme.onSurface,
                  ),
                ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 12,
                      height: 16 / 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (selected)
            Icon(Icons.check_rounded, size: 20, color: scheme.primary),
        ],
      ),
    ),
  );
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.filled,
    required this.scheme,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final ColorScheme scheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: filled ? scheme.primary : null,
            border: filled ? null : Border.all(color: scheme.primary),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w500,
                  color: filled ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
