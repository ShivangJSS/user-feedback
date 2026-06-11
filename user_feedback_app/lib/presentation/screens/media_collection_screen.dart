import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/feedback/feedback_bloc.dart';
import '../../core/di/injection.dart';
import '../../core/theme/app_theme.dart';
import '../../data/services/storage_service.dart';
import '../widgets/custom_widgets.dart';
import 'thank_you_screen.dart';

/// Screen 4: Media Collection Screen.
///
/// Lets the user attach images/videos as supporting evidence for the bug
/// report. Files are copied into scoped app storage via [StorageService].
class MediaCollectionScreen extends StatefulWidget {
  const MediaCollectionScreen({super.key});

  @override
  State<MediaCollectionScreen> createState() => _MediaCollectionScreenState();
}

class _MediaCollectionScreenState extends State<MediaCollectionScreen> {
  final StorageService _storageService = getIt<StorageService>();
  bool _isPicking = false;

  Future<void> _pickFromGallery() async {
    setState(() => _isPicking = true);
    try {
      await _storageService.requestMediaPermissions();
      final path = await _storageService.pickImageFromGallery();
      if (path != null && mounted) {
        context.read<FeedbackBloc>().add(FeedbackMediaAdded(path));
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  Future<void> _captureImage() async {
    setState(() => _isPicking = true);
    try {
      await _storageService.requestMediaPermissions();
      final path = await _storageService.captureImageFromCamera();
      if (path != null && mounted) {
        context.read<FeedbackBloc>().add(FeedbackMediaAdded(path));
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  Future<void> _captureVideo() async {
    setState(() => _isPicking = true);
    try {
      await _storageService.requestMediaPermissions();
      final path = await _storageService.captureVideoFromCamera();
      if (path != null && mounted) {
        context.read<FeedbackBloc>().add(FeedbackMediaAdded(path));
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  void _onSubmit() {
    context.read<FeedbackBloc>().add(const FeedbackSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Media')),
      body: AnimatedScreenWrapper(
        child: BlocConsumer<FeedbackBloc, FeedbackState>(
          listener: (context, state) {
            if (state is FeedbackSubmissionSuccess) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const ThankYouScreen()),
                (route) => route.isFirst,
              );
            } else if (state is FeedbackSubmissionFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            final mediaPaths = switch (state) {
              FeedbackInProgress(:final draft) => draft.mediaPaths,
              FeedbackSubmitting(:final draft) => draft.mediaPaths,
              FeedbackSubmissionFailure(:final draft) => draft.mediaPaths,
              _ => const <String>[],
            };
            final isSubmitting = state is FeedbackSubmitting;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const StepProgressIndicator(currentStep: 2, totalSteps: 3),
                  const SizedBox(height: 24),
                  Text(
                    'Add supporting media',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Optional: attach screenshots or a short video to help '
                    'illustrate the issue.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isPicking ? null : _pickFromGallery,
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Gallery'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _isPicking ? null : _captureImage,
                          icon: const Icon(Icons.camera_alt_outlined),
                          label: const Text('Photo'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _isPicking ? null : _captureVideo,
                    icon: const Icon(Icons.videocam_outlined),
                    label: const Text('Record video'),
                  ),
                  const SizedBox(height: 24),
                  if (mediaPaths.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.image_not_supported_outlined,
                              color: Colors.grey.shade400, size: 36),
                          const SizedBox(height: 8),
                          Text(
                            'No media attached yet',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: mediaPaths.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemBuilder: (context, index) {
                        final path = mediaPaths[index];
                        final isVideo = path.endsWith('.mp4') ||
                            path.endsWith('.mov');
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: isVideo
                                  ? Container(
                                      color: Colors.black87,
                                      child: const Icon(
                                        Icons.videocam,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Image.file(
                                      File(path),
                                      fit: BoxFit.cover,
                                    ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () => context
                                    .read<FeedbackBloc>()
                                    .add(FeedbackMediaRemoved(path)),
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close,
                                      color: Colors.white, size: 16),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  const SizedBox(height: 32),
                  PrimaryButton(
                    label: 'Submit feedback',
                    icon: Icons.check_circle_outline,
                    isLoading: isSubmitting,
                    onPressed: _onSubmit,
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Media is optional — you can submit without it.',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppTheme.textSecondary),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
