import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/controllers/session_controller.dart';
import '../../../core/utils/ui_helpers.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/view_state.dart';
import '../../../data/models/item_request_model.dart';
import '../../../data/repositories/item_request_repository.dart';

class AskTheekartController extends GetxController {
  AskTheekartController(this._repo, this._session);

  final ItemRequestRepository _repo;
  final SessionController _session;
  final _picker = ImagePicker();

  final formKey = GlobalKey<FormState>();
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  final Rxn<File> image = Rxn<File>();
  final RxBool submitting = false.obs;

  final Rx<ViewState> listState = ViewState.loading.obs;
  final RxList<ItemRequestModel> myRequests = <ItemRequestModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadRequests();
  }

  @override
  void onClose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    super.onClose();
  }

  String? validateTitle(String? v) =>
      Validators.required(v, field: 'This');

  Future<void> loadRequests() async {
    final uid = _session.uid;
    if (uid == null) {
      listState.value = ViewState.error;
      return;
    }
    listState.value = ViewState.loading;
    try {
      myRequests.assignAll(await _repo.myRequests(uid));
      listState.value = ViewState.ready;
    } catch (_) {
      listState.value = ViewState.error;
    }
  }

  void pickImage() {
    UiHelpers.sheet(
      SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded),
              title: const Text('Take a photo'),
              onTap: () {
                Get.back();
                _capture(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Choose from gallery'),
              onTap: () {
                Get.back();
                _capture(ImageSource.gallery);
              },
            ),
            if (image.value != null)
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded),
                title: const Text('Remove photo'),
                onTap: () {
                  Get.back();
                  image.value = null;
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _capture(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (picked != null) image.value = File(picked.path);
    } catch (_) {
      UiHelpers.error('Couldn’t access that. Check app permissions.');
    }
  }

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    final uid = _session.uid;
    final user = _session.user.value;
    if (uid == null || user == null) return;

    FocusManager.instance.primaryFocus?.unfocus();
    submitting.value = true;
    try {
      await _repo.submit(
        userId: uid,
        customerName: user.name,
        customerPhone: user.phone,
        title: titleCtrl.text.trim(),
        description: descCtrl.text.trim(),
        image: image.value,
      );
      titleCtrl.clear();
      descCtrl.clear();
      image.value = null;
      UiHelpers.success('Request sent! We’ll get back to you soon.');
      loadRequests();
    } catch (_) {
      UiHelpers.error('Could not send your request. Please try again.');
    } finally {
      submitting.value = false;
    }
  }
}
