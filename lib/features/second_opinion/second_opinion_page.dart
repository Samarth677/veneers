import 'dart:async';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:veneers_app/core/widgets/gradient_button.dart';

class SecondOpinionPage extends StatelessWidget {
  const SecondOpinionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: const _SecondOpinionContent(),
      bottomNavigationBar: const _SecondOpinionNavigation(),
    );
  }
}

enum _DocumentType { xRays, costEstimate, treatmentPlan }

extension _DocumentTypeX on _DocumentType {
  String get label {
    switch (this) {
      case _DocumentType.xRays:
        return 'X-Rays / Scans';
      case _DocumentType.costEstimate:
        return 'Cost Estimate';
      case _DocumentType.treatmentPlan:
        return 'Treatment Plan';
    }
  }

  String get storagePrefix {
    switch (this) {
      case _DocumentType.xRays:
        return 'x-rays';
      case _DocumentType.costEstimate:
        return 'cost-estimates';
      case _DocumentType.treatmentPlan:
        return 'treatment-plans';
    }
  }
}

enum _UploadStatus { idle, uploading, success, failure }

class _TileStatus {
  final _UploadStatus status;
  final String? fileName;
  final String? errorMessage;

  const _TileStatus({
    this.status = _UploadStatus.idle,
    this.fileName,
    this.errorMessage,
  });
}

class _DocumentTileData {
  final _DocumentType type;
  final IconData icon;

  const _DocumentTileData({required this.type, required this.icon});
}

const List<_DocumentTileData> _documentTiles = [
  _DocumentTileData(
    type: _DocumentType.xRays,
    icon: Icons.medical_information_outlined,
  ),
  _DocumentTileData(
    type: _DocumentType.costEstimate,
    icon: Icons.receipt_long_outlined,
  ),
  _DocumentTileData(
    type: _DocumentType.treatmentPlan,
    icon: Icons.assignment_outlined,
  ),
];

class _SecondOpinionContent extends StatefulWidget {
  const _SecondOpinionContent();

  @override
  State<_SecondOpinionContent> createState() => _SecondOpinionContentState();
}

class _SecondOpinionContentState extends State<_SecondOpinionContent> {
  late final Map<_DocumentType, _TileStatus> _statuses;
  final _SecondOpinionUploader _uploader = _SecondOpinionUploader();

  @override
  void initState() {
    super.initState();
    _statuses = {
      for (final tile in _documentTiles) tile.type: const _TileStatus(),
    };
  }

  bool get _readyToSubmit {
    return _statuses.values.every(
      (status) => status.status == _UploadStatus.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final maxWidth = size.width > 768 ? 420.0 : size.width * 0.92;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Align(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text(
                  'Second Opinion',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E2A4A),
                    letterSpacing: 0.2,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Get expert review of your treatment plan',
                  style: TextStyle(
                    fontSize: 15,
                    color: Color(0xFF5A6A87),
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                const _ExpertCard(),
                const SizedBox(height: 24),
                _DocumentUploadList(
                  statuses: _statuses,
                  onTap: _handleUploadTap,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: _PrimaryButton(
                    label: 'Request Detailed Report',
                    onPressed: _readyToSubmit
                        ? () => _showSnackBar(
                            'Request submitted! Our team will review shortly.',
                            isError: false,
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleUploadTap(_DocumentType type) async {
    final previous = _statuses[type] ?? const _TileStatus();

    setState(() {
      _statuses[type] = _TileStatus(
        status: _UploadStatus.uploading,
        fileName: previous.fileName,
      );
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        allowCompression: false,
        allowMultiple: false,
        withData: true,
        withReadStream: true,
      );

      if (!mounted) {
        return;
      }

      if (result == null || result.files.isEmpty) {
        setState(() {
          _statuses[type] = previous;
        });
        return;
      }

      final file = result.files.single;
      final bytes = await _loadBytes(file);
      final response = await _uploader.upload(
        type: type,
        file: file,
        bytes: bytes,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _statuses[type] = _TileStatus(
          status: _UploadStatus.success,
          fileName: response.fileName,
        );
      });

      _showSnackBar('${type.label} uploaded successfully.');
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('Second opinion upload failed: $error');
        debugPrint('$stackTrace');
      }

      if (!mounted) {
        return;
      }

      final message = _friendlyError(error);
      setState(() {
        _statuses[type] = _TileStatus(
          status: _UploadStatus.failure,
          fileName: previous.fileName,
          errorMessage: message,
        );
      });
      _showSnackBar(message, isError: true);
    }
  }

  Future<Uint8List> _loadBytes(PlatformFile file) async {
    if (file.bytes != null) {
      return file.bytes!;
    }

    final stream = file.readStream;
    if (stream != null) {
      final builder = BytesBuilder(copy: false);
      await for (final chunk in stream) {
        builder.add(chunk);
      }
      return builder.toBytes();
    }

    throw const _UploadException('Unable to read the selected file.');
  }

  String _friendlyError(Object error) {
    if (error is _UploadException) {
      return error.message;
    }
    if (error is StorageException && error.message.isNotEmpty) {
      return error.message;
    }
    if (error is PlatformException && (error.message?.isNotEmpty ?? false)) {
      return error.message!;
    }
    return 'Upload failed. Please try again.';
  }

  void _showSnackBar(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? const Color(0xFFE57373)
            : const Color(0xFF43B581),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

class _ExpertCard extends StatelessWidget {
  const _ExpertCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            offset: Offset(0, 8),
            blurRadius: 18,
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.primary,
                width: 2.5,
              ),
            ),
            child: const CircleAvatar(
              radius: 28,
              backgroundImage: AssetImage('assets/images/doctor.png'),
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Dr. DunnAvant',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: Color(0xFF1D2B4F),
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'I\'ll personally review your existing treatment plan and provide an honest second opinion. Upload your documents below.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF54617B),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentUploadList extends StatelessWidget {
  final Map<_DocumentType, _TileStatus> statuses;
  final Future<void> Function(_DocumentType type) onTap;

  const _DocumentUploadList({required this.statuses, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < _documentTiles.length; index++) ...[
          _DocumentTile(
            data: _documentTiles[index],
            status: statuses[_documentTiles[index].type] ?? const _TileStatus(),
            onTap: () => onTap(_documentTiles[index].type),
          ),
          if (index != _documentTiles.length - 1) const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _DocumentTile extends StatelessWidget {
  final _DocumentTileData data;
  final _TileStatus status;
  final Future<void> Function() onTap;

  const _DocumentTile({
    required this.data,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUploading = status.status == _UploadStatus.uploading;
    final isErrored = status.status == _UploadStatus.failure;
    final hasFile =
        status.status == _UploadStatus.success && status.fileName != null;
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F8), width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            offset: Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: isUploading ? null : () => unawaited(onTap()),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F3FF),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(data.icon, color: colorScheme.primary),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        data.type.label,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF243352),
                        ),
                      ),
                      if (isUploading) ...[
                        const SizedBox(height: 4),
                        const Text(
                          'Uploading...',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF5A6A87),
                          ),
                        ),
                      ] else if (hasFile) ...[
                        const SizedBox(height: 4),
                        Text(
                          status.fileName!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF5A6A87),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ] else if (isErrored && status.errorMessage != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          status.errorMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFE57373),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _UploadStatusIndicator(status: status.status),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UploadStatusIndicator extends StatelessWidget {
  final _UploadStatus status;
  const _UploadStatusIndicator({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: const Color(0xFFF2F6FF),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFD6E3FF)),
      ),
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: _buildChild(status),
      ),
    );
  }

  Widget _buildChild(_UploadStatus status) {
    switch (status) {
      case _UploadStatus.uploading:
        return const SizedBox(
          key: ValueKey('uploading'),
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            valueColor: AlwaysStoppedAnimation(Color(0xFF1E88E5)),
          ),
        );
      case _UploadStatus.success:
        return const Icon(
          Icons.check_circle,
          key: ValueKey('success'),
          color: Color(0xFF43B581),
          size: 22,
        );
      case _UploadStatus.failure:
        return const Icon(
          Icons.error_outline,
          key: ValueKey('failure'),
          color: Color(0xFFE57373),
          size: 22,
        );
      case _UploadStatus.idle:
        return const Icon(
          Icons.cloud_upload_outlined,
          key: ValueKey('idle'),
          color: Color(0xFF78A6F8),
          size: 20,
        );
    }
  }
}

class _SecondOpinionUploader {
  _SecondOpinionUploader({String? bucketName})
    : _bucketName = bucketName ?? _resolveBucketName();

  final SupabaseClient _client = Supabase.instance.client;
  final String _bucketName;

  static const String _fallbackBucket = 'smile-uploads';

  static String _resolveBucketName() {
    const compileTime = String.fromEnvironment(
      'SUPABASE_SECOND_OPINION_BUCKET',
      defaultValue: '',
    );
    if (compileTime.isNotEmpty) {
      return compileTime;
    }

    final envBucket = dotenv.env['SUPABASE_SECOND_OPINION_BUCKET'];
    if (envBucket != null && envBucket.trim().isNotEmpty) {
      return envBucket.trim();
    }
    return _fallbackBucket;
  }

  Future<_UploadResponse> upload({
    required _DocumentType type,
    required PlatformFile file,
    required Uint8List bytes,
  }) async {
    final sanitizedBase = _sanitizeFileName(_removeExtension(file.name));
    final extension = _extensionOf(file.name) ?? 'pdf';
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final remoteFileName =
        '${type.storagePrefix}_${timestamp}_$sanitizedBase.$extension';
    final remotePath = '${type.storagePrefix}/$remoteFileName';

    await _client.storage
        .from(_bucketName)
        .uploadBinary(
          remotePath,
          bytes,
          fileOptions: FileOptions(
            upsert: true,
            contentType: _guessMimeType(extension),
          ),
        );

    final publicUrl = _client.storage
        .from(_bucketName)
        .getPublicUrl(remotePath);

    return _UploadResponse(
      fileName: file.name,
      remotePath: remotePath,
      publicUrl: publicUrl,
    );
  }

  static String _sanitizeFileName(String name) {
    final sanitized = name.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return sanitized.isEmpty ? 'document' : sanitized.toLowerCase();
  }

  static String _removeExtension(String name) {
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex <= 0) {
      return name;
    }
    return name.substring(0, dotIndex);
  }

  static String? _extensionOf(String name) {
    final dotIndex = name.lastIndexOf('.');
    if (dotIndex <= 0 || dotIndex == name.length - 1) {
      return null;
    }
    return name.substring(dotIndex + 1).toLowerCase();
  }

  static String _guessMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'pdf':
        return 'application/pdf';
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      default:
        return 'application/octet-stream';
    }
  }
}

class _UploadResponse {
  final String fileName;
  final String remotePath;
  final String publicUrl;

  const _UploadResponse({
    required this.fileName,
    required this.remotePath,
    required this.publicUrl,
  });
}

class _UploadException implements Exception {
  final String message;
  const _UploadException(this.message);

  @override
  String toString() => 'UploadException: $message';
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const _PrimaryButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return AppGradientButton(
      label: label,
      onPressed: onPressed,
      gradient: const LinearGradient(
        colors: [Color(0xFF7BC6FF), Color(0xFF51A7FF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }
}

class _SecondOpinionNavigation extends StatelessWidget {
  const _SecondOpinionNavigation();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE3E7F2))),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _NavItem(
            label: 'Home',
            icon: Icons.home,
            onTap: () => context.go('/home'),
          ),
          _NavItem(
            label: 'Consultations',
            icon: Icons.medical_information,
            onTap: () => context.go('/consultations'),
          ),
          _NavItem(
            label: 'Second Opinion',
            icon: Icons.assignment_outlined,
            isActive: true,
          ),
          _NavItem(
            label: 'More',
            icon: Icons.more_horiz,
            onTap: () => context.go('/more'),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback? onTap;
  const _NavItem({
    required this.label,
    required this.icon,
    this.isActive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = isActive ? scheme.primary : const Color(0xFF8D99AE);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: color,
                letterSpacing: 0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
