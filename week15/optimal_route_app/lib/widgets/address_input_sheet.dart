import 'package:flutter/material.dart';
import '../models/delivery_model.dart';

class AddressInputSheet extends StatefulWidget {
  final VoidCallback onAddressAdded;
  final String? initialName;
  final String? initialAddress;

  const AddressInputSheet({
    super.key, 
    required this.onAddressAdded,
    this.initialName,
    this.initialAddress,
  });

  @override
  State<AddressInputSheet> createState() => _AddressInputSheetState();
}

class _AddressInputSheetState extends State<AddressInputSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _addressController = TextEditingController(text: widget.initialAddress);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    bool isEditMode = widget.initialName != null;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditMode ? '주소 수정' : '새 주소 추가',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: '장소명 (예: 우리집)'),
                validator: (v) => (v == null || v.trim().isEmpty) ? '장소명을 입력하세요' : null,
              ),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: '전체 주소'),
                validator: (v) => (v == null || v.trim().isEmpty) ? '주소를 입력하세요' : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      // 실제 배송 관리 객체에 추가 (테스트를 위해 전역 또는 상위 참조 필요)
                      // 현재는 동작 확인을 위해 setState 유도만 수행
                      Navigator.pop(context);
                      widget.onAddressAdded();
                    }
                  },
                  child: Text(isEditMode ? '수정하기' : '저장하기'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
