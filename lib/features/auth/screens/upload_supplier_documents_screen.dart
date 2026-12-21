import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_api_service.dart';
import 'supplier_pending_approval_screen.dart';
import '../../../core/utils/app_snackbar.dart';
import 'package:spurgo/core/utils/local_photo.dart';

class UploadSupplierDocumentsScreen extends StatefulWidget {
  const UploadSupplierDocumentsScreen({super.key});

  @override
  State<UploadSupplierDocumentsScreen> createState() => _UploadSupplierDocumentsScreenState();
}

class _UploadSupplierDocumentsScreenState extends State<UploadSupplierDocumentsScreen> {
  final List<XFile> _selectedFiles = [];
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  Future<void> _pickImage(ImageSource source) async {
    if (_selectedFiles.length >= 3) {
      AppSnackbar.error('max_docs_error'.tr);
      return;
    }

    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (picked != null) {
        setState(() {
          _selectedFiles.add(picked);
        });
      }
    } catch (e) {
      AppSnackbar.error('Failed to pick document: $e');
    }
  }

  void _removeFile(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
    });
  }

  Future<void> _submitDocuments() async {
    if (_selectedFiles.isEmpty) {
      AppSnackbar.error('min_docs_error'.tr);
      return;
    }

    setState(() => _isUploading = true);

    try {
      final authApiService = Get.find<AuthApiService>();
      final result = await authApiService.uploadSupplierDocuments([for (final f in _selectedFiles) f.path]);

      setState(() => _isUploading = false);

      if (result.isSuccess) {
        AppSnackbar.success('docs_submitted_success'.tr);
        Get.offAll(() => const SupplierPendingApprovalScreen());
      } else {
        AppSnackbar.error(result.error ?? 'Failed to upload documents.');
      }
    } catch (e) {
      setState(() => _isUploading = false);
      AppSnackbar.error('Upload failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          'supplier_verification_title'.tr,
          style: const TextStyle(
            color: Color(0xFFFF7A00),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Badge
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFF7A00).withOpacity(0.06),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFFF7A00).withOpacity(0.15)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF7A00),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.verified_user_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'tax_company_verification'.tr,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'tax_verification_desc'.tr,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            Text(
              'upload_tax_docs_label'.tr,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 12),

            // Pick Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _selectedFiles.length < 3 ? () => _pickImage(ImageSource.camera) : null,
                    icon: const Icon(Icons.camera_alt_rounded, size: 20),
                    label: Text('take_photo'.tr),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF7A00),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selectedFiles.length < 3 ? () => _pickImage(ImageSource.gallery) : null,
                    icon: const Icon(Icons.photo_library_rounded, size: 20, color: Color(0xFFFF7A00)),
                    label: Text('gallery'.tr, style: const TextStyle(color: Color(0xFFFF7A00))),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFFFF7A00), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Preview List
            if (_selectedFiles.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Icon(Icons.cloud_upload_outlined, size: 48, color: Colors.grey.shade400),
                    const SizedBox(height: 12),
                    Text(
                      'no_docs_selected'.tr,
                      style: TextStyle(color: Colors.grey.shade600, fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'no_docs_selected_desc'.tr,
                      style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _selectedFiles.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final file = _selectedFiles[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image(
                            image: localPhoto(file.path),
                            width: 54,
                            height: 54,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              width: 54,
                              height: 54,
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.insert_drive_file, color: Colors.grey),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'document_num'.trParams({'num': '${index + 1}'}),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                file.name,
                                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                          onPressed: () => _removeFile(index),
                        ),
                      ],
                    ),
                  );
                },
              ),

            const SizedBox(height: 40),

            // Submit Action
            ElevatedButton(
              onPressed: (_isUploading || _selectedFiles.isEmpty) ? null : _submitDocuments,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF7A00),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 0,
              ),
              child: _isUploading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(
                      'submit_docs_btn'.tr,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
