import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/theme/app_gradients.dart';
import '../../../domain/entity/user_entity.dart';
import '../../bloc/chat/chat_cubit.dart';
import '../../bloc/navigation/navigation_cubit.dart';

class ChatConversationScreen extends StatefulWidget {
  final UserEntity user;

  const ChatConversationScreen({super.key, required this.user});

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  final TextEditingController _messageController = TextEditingController();
  final AudioRecorder _audioRecorder = AudioRecorder();
  final ImagePicker _picker = ImagePicker();
  
  bool _canSend = false;
  bool _isRecording = false;
  int _recordDuration = 0;
  Timer? _recordTimer;

  @override
  void dispose() {
    _messageController.dispose();
    _recordTimer?.cancel();
    _audioRecorder.dispose();
    super.dispose();
  }

  void _onSendPressed() {
    final text = _messageController.text;
    if (text.trim().isEmpty) return;

    context.read<ChatCubit>().sendMessage(widget.user.id, text);
    _messageController.clear();
    setState(() {
      _canSend = false;
    });
  }

  Future<void> _startRecording() async {
    try {
      final hasPermission = await _audioRecorder.hasPermission();
      if (!hasPermission) {
        _showPermissionDeniedDialog(
          title: 'Microphone Access Required',
          message: 'FTFL Birds needs microphone access to record voice notes. Please grant access in settings.',
        );
        return;
      }

      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

      setState(() {
        _isRecording = true;
        _recordDuration = 0;
      });

      _recordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _recordDuration++;
        });
      });

      await _audioRecorder.start(const RecordConfig(), path: path);
    } catch (e) {
      debugPrint("Mic start recording error: $e");
    }
  }

  Future<void> _stopRecording({required bool send}) async {
    try {
      _recordTimer?.cancel();
      final chatCubit = context.read<ChatCubit>();
      final path = await _audioRecorder.stop();

      setState(() {
        _isRecording = false;
      });

      if (send && path != null) {
        chatCubit.sendVoiceMessage(
          widget.user.id,
          path,
          _recordDuration > 0 ? _recordDuration : 1,
        );
      }
    } catch (e) {
      debugPrint("Mic stop recording error: $e");
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        if (mounted) {
          context.read<ChatCubit>().sendImageMessage(widget.user.id, image.path);
        }
      }
    } catch (e) {
      _showPermissionDeniedDialog(
        title: 'Gallery Access Required',
        message: 'FTFL Birds needs gallery access to pick photos. Please grant access in settings.',
      );
    }
  }

  Future<void> _pickVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        if (mounted) {
          context.read<ChatCubit>().sendVideoMessage(widget.user.id, video.path);
        }
      }
    } catch (e) {
      _showPermissionDeniedDialog(
        title: 'Gallery Access Required',
        message: 'FTFL Birds needs gallery access to pick videos. Please grant access in settings.',
      );
    }
  }

  void _showPermissionDeniedDialog({required String title, required String message}) {
    if (mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFFFBF6F0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
          title: Text(title, style: AppTextStyles.h2.copyWith(fontSize: 16.0)),
          content: Text(
            message,
            style: AppTextStyles.body.copyWith(fontSize: 13.0, height: 1.45),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'OK',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.brandPrimary,
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  void _showAttachmentSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (bContext) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFFFBF6F0),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
          ),
          padding: EdgeInsets.only(
            top: 14.0,
            left: 18.0,
            right: 18.0,
            bottom: MediaQuery.of(context).padding.bottom + 14.0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36.0,
                height: 4.0,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2.0)),
              ),
              const SizedBox(height: 16.0),
              Text('Send Attachment', style: AppTextStyles.h2.copyWith(fontSize: 16.0)),
              const SizedBox(height: 16.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildAttachOption(
                    icon: Icons.image_outlined,
                    label: 'Photo',
                    onTap: () {
                      Navigator.pop(bContext);
                      _pickImage();
                    },
                  ),
                  _buildAttachOption(
                    icon: Icons.videocam_outlined,
                    label: 'Video Intro',
                    onTap: () {
                      Navigator.pop(bContext);
                      _pickVideo();
                    },
                  ),
                  _buildAttachOption(
                    icon: Icons.mic_none_outlined,
                    label: 'Voice Note',
                    onTap: () {
                      Navigator.pop(bContext);
                      _startRecording();
                    },
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildAttachOption({required IconData icon, required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 54.0,
            height: 54.0,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.brandPrimary, size: 24.0),
          ),
          const SizedBox(height: 6.0),
          Text(label, style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: SafeArea(
        child: Column(
          children: [
            // Chat Header
            _buildHeader(context),

            // Relationship Progress Section
            _buildRelationshipProgress(),

            // Chat tabs (Gifts, Compliments, Invites)
            _buildChatTabs(),

            // Message Area
            Expanded(
              child: BlocBuilder<ChatCubit, ChatState>(
                builder: (context, state) {
                  final messages = state.chatHistory[widget.user.id] ?? [];
                  final isTyping = state.typingStatus[widget.user.id] ?? false;

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    itemCount: messages.length + (isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == messages.length && isTyping) {
                        return _buildTypingIndicator();
                      }

                      final msg = messages[index];
                      if (msg.isSystem) {
                        return _buildSystemBubble(msg.text);
                      }
                      if (msg.isGift) {
                        return _buildGiftCard(msg);
                      }
                      if (msg.isImage) {
                        return _buildImageBubble(msg);
                      }
                      if (msg.isVideo) {
                        return _buildVideoBubble(msg);
                      }
                      if (msg.isVoice) {
                        return _buildVoiceBubble(msg);
                      }
                      return _buildMessageBubble(msg);
                    },
                  );
                },
              ),
            ),

            // Bottom Input bar
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      color: AppColors.bgPage,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.read<NavigationCubit>().goBack(),
            child: Icon(Icons.arrow_back, color: AppColors.textPrimary, size: 24.0),
          ),
          const SizedBox(width: 8.0),
          ClipOval(
            child: CachedNetworkImage(
              imageUrl: widget.user.photoThumb,
              width: 38.0,
              height: 38.0,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      widget.user.firstName,
                      style: AppTextStyles.bodyBold.copyWith(fontSize: 15.0),
                    ),
                    const SizedBox(width: 6.0),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A1A1A),
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                      child: Text(
                        'PLATINUM',
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 8.5,
                          color: const Color(0xFFF0C14B),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    )
                  ],
                ),
                Row(
                  children: [
                    Container(
                      width: 6.0,
                      height: 6.0,
                      decoration: const BoxDecoration(
                        color: AppColors.accentGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4.0),
                    Text(
                      'Online',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.accentGreen,
                        fontSize: 11.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Row(
            children: [
              _buildHeaderIcon(Icons.phone),
              const SizedBox(width: 8.0),
              _buildHeaderIcon(Icons.videocam),
              const SizedBox(width: 8.0),
              _buildHeaderIcon(Icons.more_vert),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildHeaderIcon(IconData icon) {
    return Container(
      width: 36.0,
      height: 36.0,
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: Icon(icon, color: AppColors.textPrimary, size: 16.0),
    );
  }

  Widget _buildRelationshipProgress() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Relationship progress',
                style: AppTextStyles.caption.copyWith(fontSize: 11.0, fontWeight: FontWeight.w700),
              ),
              Text(
                'LEVEL 5',
                style: AppTextStyles.bodyBold.copyWith(fontSize: 11.0, color: AppColors.brandPrimary),
              ),
            ],
          ),
          const SizedBox(height: 6.0),
          Container(
            height: 7.0,
            decoration: BoxDecoration(
              color: const Color(0xFFF3D9E0),
              borderRadius: BorderRadius.circular(4.0),
            ),
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.65,
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppGradients.brandGradient,
                  borderRadius: BorderRadius.circular(4.0),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8.0),
          Row(
            children: [
              const Text('🏅', style: TextStyle(fontSize: 12.0)),
              const SizedBox(width: 5.0),
              Text(
                'Milestone reached: Premium Badge unlocked',
                style: AppTextStyles.caption.copyWith(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandPrimary,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildChatTabs() {
    return Container(
      height: 48.0,
      padding: const EdgeInsets.only(bottom: 12.0),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        children: [
          _buildChatTab('🎁 Gifts 12', true),
          const SizedBox(width: 8.0),
          _buildChatTab('💬 Compliments', false),
          const SizedBox(width: 8.0),
          _buildChatTab('🎟️ Date Invites', false),
        ],
      ),
    );
  }

  Widget _buildChatTab(String text, bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: isActive ? AppColors.brandPrimary : Colors.white,
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Center(
        child: Text(
          text,
          style: AppTextStyles.caption.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildSystemBubble(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F2FB),
        borderRadius: BorderRadius.circular(14.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🛡️', style: TextStyle(fontSize: 16.0)),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.body.copyWith(fontSize: 12.0, color: const Color(0xFF5A7385), height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGiftCard(ChatMessage msg) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.72,
        margin: const EdgeInsets.only(bottom: 16.0),
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.0),
          boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 8.0)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38.0,
                  height: 38.0,
                  decoration: const BoxDecoration(color: Color(0xFFFDEEF1), borderRadius: BorderRadius.all(Radius.circular(10.0))),
                  alignment: Alignment.center,
                  child: Text(msg.giftEmoji ?? '🎁', style: const TextStyle(fontSize: 18.0)),
                ),
                const SizedBox(width: 10.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Rose', style: AppTextStyles.bodyBold.copyWith(fontSize: 13.0)),
                      Text('🪙 ${msg.giftCoins} coins', style: AppTextStyles.caption.copyWith(color: AppColors.accentGold, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Text('SENT', style: AppTextStyles.caption.copyWith(color: Colors.grey.shade400, fontWeight: FontWeight.bold)),
              ],
            ),
            if (msg.giftCaption != null) ...[
              const SizedBox(height: 6.0),
              Text(msg.giftCaption!, style: AppTextStyles.caption.copyWith(fontStyle: FontStyle.italic, color: Colors.grey)),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildImageBubble(ChatMessage msg) {
    final isMe = msg.isMe;
    final bool isLocal = msg.imageUrl != null && !msg.imageUrl!.startsWith('http');

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            width: 200.0,
            height: 200.0,
            margin: const EdgeInsets.only(bottom: 4.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: AppColors.divider),
            ),
            clipBehavior: Clip.antiAlias,
            child: isLocal
                ? Image.file(
                    File(msg.imageUrl!),
                    fit: BoxFit.cover,
                  )
                : CachedNetworkImage(
                    imageUrl: msg.imageUrl ?? 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=1000&auto=format&fit=crop&q=80',
                    fit: BoxFit.cover,
                  ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '1:04 PM',
                  style: AppTextStyles.caption.copyWith(fontSize: 10.0, color: Colors.grey.shade400),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4.0),
                  const Icon(Icons.done_all, color: AppColors.brandPrimary, size: 12.0),
                ]
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildVideoBubble(ChatMessage msg) {
    final isMe = msg.isMe;
    final bool isLocal = msg.videoUrl != null && !msg.videoUrl!.startsWith('http');

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            width: 200.0,
            height: 130.0,
            margin: const EdgeInsets.only(bottom: 4.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.0),
              border: Border.all(color: AppColors.divider),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              alignment: Alignment.center,
              children: [
                isLocal
                    ? Container(
                        color: Colors.grey.shade800,
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.video_file, color: Colors.white60, size: 36.0),
                            const SizedBox(height: 6.0),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Text(
                                msg.videoUrl!.split('/').last,
                                style: const TextStyle(color: Colors.white70, fontSize: 10.0),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      )
                    : CachedNetworkImage(
                        imageUrl: msg.videoUrl ?? 'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?w=1000&auto=format&fit=crop&q=80',
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                      ),
                Container(color: Colors.black26),
                Container(
                  width: 36.0,
                  height: 36.0,
                  decoration: const BoxDecoration(color: Colors.white70, shape: BoxShape.circle),
                  child: const Icon(Icons.play_arrow, color: AppColors.brandPrimary, size: 18.0),
                ),
                Positioned(
                  left: 6.0,
                  bottom: 6.0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 2.0),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6.0)),
                    child: const Text(
                      'Video · 0:14',
                      style: TextStyle(color: Colors.white, fontSize: 9.0, fontWeight: FontWeight.bold),
                    ),
                  ),
                )
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '1:04 PM',
                  style: AppTextStyles.caption.copyWith(fontSize: 10.0, color: Colors.grey.shade400),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4.0),
                  const Icon(Icons.done_all, color: AppColors.brandPrimary, size: 12.0),
                ]
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildVoiceBubble(ChatMessage msg) {
    final isMe = msg.isMe;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            margin: const EdgeInsets.only(bottom: 4.0),
            decoration: BoxDecoration(
              gradient: isMe ? AppGradients.brandGradient : null,
              color: isMe ? null : Colors.white,
              borderRadius: BorderRadius.circular(16.0),
              boxShadow: isMe ? null : const [BoxShadow(color: Color(0x05000000), blurRadius: 4.0)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.play_arrow,
                  color: isMe ? Colors.white : AppColors.brandPrimary,
                  size: 18.0,
                ),
                const SizedBox(width: 6.0),
                Row(
                  children: List.generate(
                    10,
                    (index) {
                      final double height = 4.0 + (index % 3 + 1) * 3.0;
                      return Container(
                        width: 2.0,
                        height: height,
                        margin: const EdgeInsets.symmetric(horizontal: 0.8),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.white70 : Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(1.0),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8.0),
                Text(
                  '0:${msg.voiceDuration?.toString().padLeft(2, '0') ?? "09"}',
                  style: TextStyle(
                    color: isMe ? Colors.white : AppColors.textPrimary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                )
              ],
            ),
          ),
          if (msg.voiceUrl != null && !msg.voiceUrl!.startsWith('http'))
            Padding(
              padding: const EdgeInsets.only(left: 12.0, right: 12.0, bottom: 4.0),
              child: Text(
                'Recorded mic note: ${msg.voiceUrl!.split('/').last}',
                style: const TextStyle(fontSize: 8.5, color: Colors.grey),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '1:04 PM',
                  style: AppTextStyles.caption.copyWith(fontSize: 10.0, color: Colors.grey.shade400),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4.0),
                  const Icon(Icons.done_all, color: AppColors.brandPrimary, size: 12.0),
                ]
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    final isMe = msg.isMe;
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 11.0),
            margin: const EdgeInsets.only(bottom: 4.0),
            decoration: BoxDecoration(
              gradient: isMe ? AppGradients.brandGradient : null,
              color: isMe ? null : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18.0),
                topRight: const Radius.circular(18.0),
                bottomLeft: isMe ? const Radius.circular(18.0) : const Radius.circular(4.0),
                bottomRight: isMe ? const Radius.circular(4.0) : const Radius.circular(18.0),
              ),
              boxShadow: isMe ? null : const [BoxShadow(color: Color(0x05000000), blurRadius: 4.0)],
            ),
            child: Text(
              msg.text,
              style: AppTextStyles.body.copyWith(
                fontSize: 13.5,
                color: isMe ? Colors.white : AppColors.textPrimary,
                height: 1.4,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '1:04 PM',
                  style: AppTextStyles.caption.copyWith(fontSize: 10.0, color: Colors.grey.shade400),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4.0),
                  const Icon(Icons.done_all, color: AppColors.brandPrimary, size: 12.0),
                ]
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Row(
          children: [
            ClipOval(
              child: CachedNetworkImage(imageUrl: widget.user.photoThumb, width: 20, height: 20, fit: BoxFit.cover),
            ),
            const SizedBox(width: 8.0),
            Text(
              'Typing...',
              style: AppTextStyles.body.copyWith(fontSize: 12.5, color: AppColors.brandPrimary, fontStyle: FontStyle.italic, fontWeight: FontWeight.bold),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      color: AppColors.bgPage,
      padding: EdgeInsets.only(
        left: 16.0,
        right: 16.0,
        top: 10.0,
        bottom: MediaQuery.of(context).padding.bottom + 10.0,
      ),
      child: _isRecording ? _buildRecordingBar() : _buildNormalBar(),
    );
  }

  Widget _buildNormalBar() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => _showAttachmentSheet(context),
          child: _buildBarIcon(Icons.add),
        ),
        const SizedBox(width: 8.0),
        GestureDetector(
          onTap: _pickImage,
          child: _buildBarIcon(Icons.image_outlined),
        ),
        const SizedBox(width: 8.0),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 3.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 4.0)],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    style: AppTextStyles.body.copyWith(fontSize: 13.5),
                    onChanged: (val) {
                      setState(() {
                        _canSend = val.trim().isNotEmpty;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Message ${widget.user.firstName}…',
                      hintStyle: TextStyle(color: Colors.grey.shade400),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _startRecording,
                  child: const Icon(Icons.mic, color: Color(0xFF999999), size: 20.0),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8.0),
        GestureDetector(
          onTap: _canSend ? _onSendPressed : null,
          child: Container(
            width: 42.0,
            height: 42.0,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: _canSend ? AppGradients.brandGradient : null,
              color: _canSend ? null : const Color(0xFFE8B3C0),
            ),
            child: const Icon(Icons.send, color: Colors.white, size: 16.0),
          ),
        )
      ],
    );
  }

  Widget _buildRecordingBar() {
    return Row(
      children: [
        // Trash/Cancel Button
        GestureDetector(
          onTap: () => _stopRecording(send: false),
          child: Container(
            width: 40.0,
            height: 40.0,
            decoration: const BoxDecoration(color: Color(0xFFFDEEF1), shape: BoxShape.circle),
            child: const Icon(Icons.delete_outline, color: AppColors.brandPrimary, size: 18.0),
          ),
        ),
        const SizedBox(width: 12.0),
        
        // Timer/Waveform Area
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 4.0)],
            ),
            child: Row(
              children: [
                // Pulsing Red dot
                const _PulsingRedDot(),
                const SizedBox(width: 8.0),
                Text(
                  'Recording voice note…',
                  style: AppTextStyles.body.copyWith(fontSize: 12.5, color: Colors.grey.shade600),
                ),
                const Spacer(),
                Text(
                  '0:${_recordDuration.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brandPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12.0),

        // Stop & Send Checkmark Button
        GestureDetector(
          onTap: () => _stopRecording(send: true),
          child: Container(
            width: 42.0,
            height: 42.0,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppGradients.brandGradient,
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 18.0),
          ),
        )
      ],
    );
  }

  Widget _buildBarIcon(IconData icon) {
    return Container(
      width: 40.0,
      height: 40.0,
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: Icon(icon, color: AppColors.textPrimary, size: 18.0),
    );
  }
}

class _PulsingRedDot extends StatefulWidget {
  const _PulsingRedDot();

  @override
  State<_PulsingRedDot> createState() => _PulsingRedDotState();
}

class _PulsingRedDotState extends State<_PulsingRedDot> with SingleTickerProviderStateMixin {
  late AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.3, end: 1.0).animate(_anim),
      child: Container(
        width: 8.0,
        height: 8.0,
        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
      ),
    );
  }
}
