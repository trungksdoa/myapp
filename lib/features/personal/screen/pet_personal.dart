import 'package:flutter/material.dart';
import 'package:myapp/features/personal/screen/pet_personal_detail.dart';
import 'package:myapp/route/navigate_helper.dart';
import 'package:myapp/shared/model/pet.dart' as pmodel;
import 'package:myapp/shared/widgets/common/custom_card.dart';
import 'package:myapp/features/personal/service/pet_service.dart';
import 'package:myapp/features/auth/service/auth_service.dart';

class PetsScreen extends StatefulWidget {
  const PetsScreen({super.key});

  @override
  State<PetsScreen> createState() => _PetsScreenState();
}

class _PetsScreenState extends State<PetsScreen> {
  final PetService _petService = PetService();
  final AuthService _authService = AuthService();

  // TODO: Replace with actual service when API is ready
  List<pmodel.Pet> pets = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    _loadPets();
  }

  Future<void> _loadPets() async {
    try {
      setState(() {
        isLoading = true;
        error = null;
      });

      // Get current user ID
      final userId = _authService.userId ?? 'TUOC2025083653MPR';

      // Call API to get pets
      final response = await _petService.getUserPets(accountId: userId);

      if (response.success && response.data != null) {
        setState(() {
          pets = response.data!;
          isLoading = false;
        });
      } else {
        setState(() {
          pets = [];
          isLoading = false;
          error = response.message ?? 'Không thể tải danh sách thú cưng';
        });
      }
    } catch (e) {
      setState(() {
        pets = [];
        isLoading = false;
        error = 'Không thể tải danh sách thú cưng: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null) {
      body = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Có lỗi xảy ra',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500]),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadPets,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại'),
            ),
          ],
        ),
      );
    } else if (pets.isEmpty) {
      body = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pets_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Chưa có thú cưng nào',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Thêm thú cưng đầu tiên của bạn',
              style: TextStyle(color: Colors.grey[500]),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                final result = await NavigateHelper.goToAddPet(context);
                // Reload danh sách nếu có pet mới được tạo
                if (result == 'created') {
                  await _loadPets();
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Thêm thú cưng'),
            ),
          ],
        ),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: _loadPets,
        child: ListView.separated(
          padding: const EdgeInsets.all(12),
          itemBuilder: (_, i) {
            final pet = pets[i];
            return CustomCard.service(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              onTap: () async {
                final result = await NavigateHelper.showBottomModal(
                  context,
                  SafeArea(
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(context).viewInsets.bottom,
                      ),
                      child: PetDetailCard(pet: pet),
                    ),
                  ),
                );
                // Refresh list if pet was updated
                if (result == 'updated') {
                  await _loadPets();
                }
              },
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 24,
                  backgroundImage:
                      pet.petImageNullable != null &&
                          pet.petImageNullable!.isNotEmpty
                      ? (pet.petImageNullable!.startsWith('http')
                            ? NetworkImage(pet.petImageNullable!)
                            : AssetImage(pet.petImageNullable!))
                      : null,
                  child:
                      (pet.petImageNullable == null ||
                          pet.petImageNullable!.isEmpty)
                      ? Icon(Icons.pets, color: Colors.grey[600])
                      : null,
                ),
                title: Text(
                  pet.petNameNullable ?? '—',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${pet.petTypeNullable ?? 'N/A'}'),
                    Text(
                      '${_calculateAge(pet.dateOfBirthNullable)} tuổi',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
              ),
            );
          },
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemCount: pets.length,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Thú cưng của tôi',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0.5,
        shadowColor: Colors.black12,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Quay lại',
          style: IconButton.styleFrom(
            backgroundColor: Colors.grey.shade50,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(Icons.add, color: Colors.teal),
              onPressed: () async {
                final result = await NavigateHelper.goToAddPet(context);
                // Reload danh sách nếu có pet mới được tạo
                if (result == 'created') {
                  await _loadPets();
                }
              },
              tooltip: 'Thêm thú cưng',
              style: IconButton.styleFrom(
                backgroundColor: Colors.teal.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
      body: body,
    );
  }

  String _calculateAge(DateTime? birthDate) {
    if (birthDate == null) return '0';
    final now = DateTime.now();
    final age = now.year - birthDate.year;
    if (now.month < birthDate.month ||
        (now.month == birthDate.month && now.day < birthDate.day)) {
      return (age - 1).toString();
    }
    return age.toString();
  }
}
