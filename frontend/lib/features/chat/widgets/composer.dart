import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/models/conversation.dart';
import '../../../core/services/attachment_service.dart';
import '../../../core/services/live_voice_service.dart';
import '../../../core/services/speech_service.dart';
import '../providers/chat_provider.dart';
import 'attachment_preview.dart';

class Composer extends StatefulWidget {
  const Composer({
    super.key,
    required this.speech,
    required this.attachments,
    required this.liveVoice,
  });
  final SpeechService speech;
  final AttachmentService attachments;
  final LiveVoiceService liveVoice;
  @override
  State<Composer> createState() => _ComposerState();
}

class _ComposerState extends State<Composer> {
  final _ctrl = TextEditingController();
  final List<Attachment> _pending = [];
  bool _listening = false;
  bool _isSending = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _toggleDictation() async {
    if (_listening) {
      await widget.speech.stopListening();
      if (!mounted) return;
      setState(() => _listening = false);
      return;
    }
    final ok = await widget.speech.initialize();
    if (!ok || !mounted) return;
    setState(() => _listening = true);
    await widget.speech.startListening(
      onResult: (text) {
        if (!mounted) return;
        _ctrl.text = text;
        _ctrl.selection = TextSelection.fromPosition(
          TextPosition(offset: text.length),
        );
      },
    );
  }

  Future<void> _send() async {
    final text = _ctrl.text;
    final atts = List<Attachment>.from(_pending);
    final chat = context.read<ChatProvider>();

    final hasTextOrAttachments = text.trim().isNotEmpty || atts.isNotEmpty;
    if (!hasTextOrAttachments || _isSending) return;

    setState(() => _isSending = true);

    try {
      if (chat.activeConversation == null) {
        await chat.createConversation();
        if (!mounted) return;
      }
      await chat.sendMessage(text, attachments: atts);
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }

    if (mounted && chat.error == null) {
      _ctrl.clear();
      _pending.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final strings = AppStrings.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_pending.isNotEmpty)
            SizedBox(
              height: 90,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _pending.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (ctx, i) => Stack(
                  children: [
                    AttachmentPreview(attachment: _pending[i]),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: GestureDetector(
                        onTap: () => setState(() => _pending.removeAt(i)),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Row(
            children: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.attach_file),
                onSelected: (v) async {
                  List<Attachment> picked;
                  if (v == 'image') {
                    picked = await widget.attachments.pickImages();
                  } else if (v == 'video') {
                    picked = await widget.attachments.pickVideos();
                  } else {
                    picked = await widget.attachments.pickFiles();
                  }
                  if (mounted && picked.isNotEmpty) {
                    setState(() => _pending.addAll(picked));
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'image', child: Text(strings.images)),
                  PopupMenuItem(value: 'video', child: Text(strings.videos)),
                  PopupMenuItem(value: 'file', child: Text(strings.files)),
                ],
              ),
              StreamBuilder<LiveVoiceState>(
                stream: widget.liveVoice.stateStream,
                initialData: widget.liveVoice.state,
                builder: (ctx, snap) {
                  final st = snap.data ?? LiveVoiceState.idle;
                  final active = st != LiveVoiceState.idle &&
                      st != LiveVoiceState.error;
                  return IconButton(
                    tooltip: '${strings.liveVoice} (${st.name})',
                    icon: Icon(active ? Icons.graphic_eq : Icons.record_voice_over),
                    color: active ? Colors.redAccent : null,
                    onPressed: () async {
                      if (active) {
                        await widget.liveVoice.stop();
                      } else {
                        await widget.liveVoice.start();
                      }
                      if (mounted) setState(() {});
                    },
                  );
                },
              ),
              IconButton(
                tooltip: strings.dictate,
                icon: Icon(_listening ? Icons.mic : Icons.mic_none),
                color: _listening ? Colors.redAccent : null,
                onPressed: _toggleDictation,
              ),
              Expanded(
                child: TextField(
                  controller: _ctrl,
                  minLines: 1,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: strings.messageHint,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              if (chat.isStreaming)
                FilledButton(
                  onPressed: chat.cancelStream,
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(14),
                  ),
                  child: Tooltip(
                    message: strings.stopGenerating,
                    child: const Icon(Icons.stop_rounded),
                  ),
                )
              else
                FilledButton(
                  onPressed: (_isSending || chat.isLoading) ? null : _send,
                  style: FilledButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(14),
                  ),
                  child: (_isSending || chat.isLoading)
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                ),
            ],
          ),
          if (chat.error?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                chat.error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12,
                  height: 1.2,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
