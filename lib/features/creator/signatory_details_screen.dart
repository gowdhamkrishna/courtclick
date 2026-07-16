import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';
import 'signatory_list_screen.dart';

class SignatoryDetailsScreen extends ConsumerStatefulWidget {
  const SignatoryDetailsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SignatoryDetailsScreen> createState() =>
      _SignatoryDetailsScreenState();
}

class _SignatoryDetailsScreenState
    extends ConsumerState<SignatoryDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _companyController = TextEditingController();
  String _selectedGender = 'Male';
  bool _isDocumentImporting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  void _showContactsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
      ),
      builder: (context) {
        final mockContacts = [
          {
            'name': 'Robin D',
            'phone': '9876543210',
            'email': 'robin@gmail.com',
            'company': 'Robin Tech',
          },
          {
            'name': 'Ajith S',
            'phone': '9876543211',
            'email': 'ajith@gmail.com',
            'company': 'Ajith Corp',
          },
          {
            'name': 'Rahul V Nair',
            'phone': '9876543212',
            'email': 'rahul@gmail.com',
            'company': 'Nair Associates',
          },
          {
            'name': 'Jubin Philipp',
            'phone': '9876543213',
            'email': 'jubin@gmail.com',
            'company': 'Philipp & Co',
          },
          {
            'name': 'Keerthy Raju',
            'phone': '9876543214',
            'email': 'keerthy@gmail.com',
            'company': 'Raju Legal',
          },
        ];

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Import from Contacts',
                  style: AppTypography.urbanist(
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Divider(color: AppColors.dividerGrey, height: 1.0),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: mockContacts.length,
                  itemBuilder: (context, index) {
                    final contact = mockContacts[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.accentBurgundy,
                        child: Text(
                          contact['name']![0],
                          style: AppTypography.inter(
                            fontSize: 14.0,
                            fontWeight: FontWeight.bold,
                            color: AppColors.surfaceWhite,
                          ),
                        ),
                      ),
                      title: Text(
                        contact['name']!,
                        style: AppTypography.inter(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${contact['phone']} | ${contact['email']}',
                        style: AppTypography.inter(
                          fontSize: 12.0,
                          fontWeight: FontWeight.normal,
                          color: AppColors.textGrey,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _nameController.text = contact['name']!;
                          _phoneController.text = contact['phone']!;
                          _emailController.text = contact['email']!;
                          _companyController.text = contact['company']!;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _importDocument() async {
    setState(() {
      _isDocumentImporting = true;
    });

    await Future.delayed(const Duration(seconds: 1));

    if (mounted) {
      ref
          .read(appStateProvider.notifier)
          .importDraftDocument(
            'Petition document',
            'PDF',
            '15/03/2023 | 6:30 AM',
          );
      setState(() {
        _isDocumentImporting = false;
      });
    }
  }

  void _saveAndContinue() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final state = ref.read(appStateProvider);
    if (state.currentDraftDocumentName == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please import a document to sign before continuing.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final signatory = Signatory(
      id: const Uuid().v4(),
      name: _nameController.text,
      company: _companyController.text,
      gender: _selectedGender,
      phone: _phoneController.text,
      email: _emailController.text,
    );

    ref.read(appStateProvider.notifier).addDraftSignatory(signatory);

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignatoryListScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final hasDocument = state.currentDraftDocumentName != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel(
                        'Signatory Name (Name of the litigant who will eSign) *',
                      ),
                      _buildTextField(
                        controller: _nameController,
                        hint: 'Enter/Choose Client’s Name',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Signatory name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16.0),
                      _buildLabel('Company Name (If applicable)'),
                      _buildTextField(
                        controller: _companyController,
                        hint: 'Enter Company Name',
                      ),
                      const SizedBox(height: 16.0),
                      _buildContactImportSection(),
                      const SizedBox(height: 16.0),
                      _buildLabel('Signatory Phone Number *'),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 48.0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceWhite,
                              borderRadius: BorderRadius.circular(8.0),
                              border: Border.all(
                                color: AppColors.containerBorder,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '+91',
                              style: AppTypography.inter(
                                fontSize: 14.0,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8.0),
                          Expanded(
                            child: _buildTextField(
                              controller: _phoneController,
                              hint: '9876543210',
                              keyboardType: TextInputType.phone,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Phone number is required';
                                }
                                if (value.trim().length != 10) {
                                  return 'Enter a valid 10-digit number';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16.0),
                      _buildLabel('Signatory Email Address'),
                      _buildTextField(
                        controller: _emailController,
                        hint: 'Enter Email',
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16.0),
                      _buildLabel('Gender'),
                      _buildGenderSelector(),
                      const SizedBox(height: 24.0),
                      if (!hasDocument)
                        _buildEmptyDocumentSelector()
                      else
                        _buildPopulatedDocumentSelector(state),
                      const SizedBox(height: 32.0),
                      _buildActionButtons(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Row(
              children: [
                Icon(
                  Icons.arrow_back_ios,
                  size: 16.0,
                  color: AppColors.primaryDark,
                ),
                const SizedBox(width: 4.0),
                Text(
                  'Back',
                  style: AppTypography.inter(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Signatory Details',
            style: AppTypography.urbanist(
              fontSize: 18.0,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: 48.0),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        text,
        style: AppTypography.helveticaNeue(
          fontSize: 14.0,
          fontWeight: FontWeight.w500,
          color: AppColors.textGrey,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: AppTypography.urbanist(
        fontSize: 14.0,
        fontWeight: FontWeight.w600,
        color: AppColors.primaryDark,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTypography.urbanist(
          fontSize: 14.0,
          fontWeight: FontWeight.w400,
          color: AppColors.textGrey,
        ),
        filled: true,
        fillColor: AppColors.surfaceWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 14.0,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: AppColors.containerBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: AppColors.containerBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(
            color: AppColors.accentBurgundy,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: const BorderSide(color: Colors.red, width: 1.0),
        ),
      ),
    );
  }

  Widget _buildContactImportSection() {
    return InkWell(
      onTap: _showContactsBottomSheet,
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: AppColors.containerBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.contacts_outlined,
                  size: 20.0,
                  color: AppColors.primaryDark,
                ),
                const SizedBox(width: 8.0),
                Text(
                  'Import from contacts',
                  style: AppTypography.urbanist(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8.0),
            Text(
              'Signatory mobile number, email can be imported from your device contacts',
              style: AppTypography.inter(
                fontSize: 12.0,
                fontWeight: FontWeight.w400,
                color: AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderSelector() {
    final genders = ['Male', 'Female', 'Other'];
    return Row(
      children: genders.map((gender) {
        final isSelected = _selectedGender == gender;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                _selectedGender = gender;
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4.0),
              height: 44.0,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.accentBurgundy
                    : AppColors.surfaceWhite,
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(
                  color: isSelected
                      ? AppColors.accentBurgundy
                      : AppColors.containerBorder,
                ),
              ),
              child: Text(
                gender,
                style: AppTypography.inter(
                  fontSize: 14.0,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? AppColors.surfaceWhite
                      : AppColors.primaryDark,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyDocumentSelector() {
    return Container(
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: AppColors.containerFill,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: AppColors.containerBorder,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          Text(
            'Import the document you want your client to sign',
            textAlign: TextAlign.center,
            style: AppTypography.inter(
              fontSize: 13.0,
              fontWeight: FontWeight.w500,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 4.0),
          Text(
            '(Supported format: PDF)',
            textAlign: TextAlign.center,
            style: AppTypography.inter(
              fontSize: 11.0,
              fontWeight: FontWeight.w400,
              color: AppColors.textGrey,
            ),
          ),
          const SizedBox(height: 16.0),
          _isDocumentImporting
              ? const CircularProgressIndicator(color: AppColors.accentBurgundy)
              : ElevatedButton.icon(
                  onPressed: _importDocument,
                  icon: Container(
                    padding: const EdgeInsets.all(2.0),
                    decoration: const BoxDecoration(
                      color: AppColors.highlightOrange,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add,
                      size: 14.0,
                      color: AppColors.surfaceWhite,
                    ),
                  ),
                  label: Text(
                    'Import Document',
                    style: AppTypography.inter(
                      fontSize: 13.0,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textLightPurple,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 12.0,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24.0),
                    ),
                    elevation: 0.0,
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildPopulatedDocumentSelector(AppStateData state) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.containerBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: AppColors.dividerGrey,
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: const Icon(
              Icons.picture_as_pdf,
              color: Colors.red,
              size: 32.0,
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.currentDraftDocumentName!,
                  style: AppTypography.urbanist(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  state.currentDraftDocumentDate!,
                  style: AppTypography.inter(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: AppColors.primaryDark),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: AppColors.surfaceWhite,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(12.0),
                  ),
                ),
                builder: (context) {
                  return SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.autorenew,
                            color: AppColors.primaryDark,
                          ),
                          title: Text(
                            'Replace Document',
                            style: AppTypography.inter(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            _importDocument();
                          },
                        ),
                        ListTile(
                          leading: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          title: Text(
                            'Delete Document',
                            style: AppTypography.inter(
                              fontSize: 14.0,
                              fontWeight: FontWeight.w600,
                              color: Colors.red,
                            ),
                          ),
                          onTap: () {
                            Navigator.pop(context);
                            ref
                                .read(appStateProvider.notifier)
                                .importDraftDocument('', '', '');
                            setState(() {
                              ref.read(appStateProvider.notifier).resetDraft();
                            });
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.accentBurgundy),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14.0),
            ),
            child: Text(
              'Back',
              style: AppTypography.inter(
                fontSize: 14.0,
                fontWeight: FontWeight.w600,
                color: AppColors.accentBurgundy,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12.0),
        Expanded(
          flex: 3,
          child: ElevatedButton(
            onPressed: _saveAndContinue,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14.0),
              elevation: 0.0,
            ),
            child: Text(
              'Save & Continue',
              style: AppTypography.inter(
                fontSize: 14.0,
                fontWeight: FontWeight.w600,
                color: AppColors.surfaceWhite,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
