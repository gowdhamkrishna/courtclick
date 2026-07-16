import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';
import 'signatory_details_screen.dart';
import 'signature_placement_screen.dart';

class SignatoryListScreen extends ConsumerWidget {
  const SignatoryListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appStateProvider);
    final signatories = state.currentDraftSignatories;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDocumentCard(state),
                    const SizedBox(height: 24.0),
                    Text(
                      'Added Signatories',
                      style: AppTypography.urbanist(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 12.0),
                    if (signatories.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 32.0),
                          child: Text(
                            'No signatories added yet.',
                            style: AppTypography.inter(
                              fontSize: 13.0,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textGrey,
                            ),
                          ),
                        ),
                      )
                    else
                      ...signatories
                          .map((sig) => _buildSignatoryCard(ref, sig))
                          .toList(),
                    const SizedBox(height: 16.0),
                    _buildAddAnotherButton(context, ref),
                    const SizedBox(height: 32.0),
                    _buildActionButtons(context, signatories),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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
            'Signatory List',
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

  Widget _buildDocumentCard(AppStateData state) {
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
                  state.currentDraftDocumentName ?? 'Petition document',
                  style: AppTypography.urbanist(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  state.currentDraftDocumentDate ??
                      '15/03/2023 | 6:30 AM | PDF',
                  style: AppTypography.inter(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignatoryCard(WidgetRef ref, Signatory signatory) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: AppColors.containerFill,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.accentBurgundy,
            child: Text(
              signatory.name.isNotEmpty ? signatory.name[0] : 'S',
              style: AppTypography.inter(
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
                color: AppColors.surfaceWhite,
              ),
            ),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  signatory.name,
                  style: AppTypography.inter(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  '${signatory.phone} | ${signatory.email}',
                  style: AppTypography.inter(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textGrey,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () {
              ref
                  .read(appStateProvider.notifier)
                  .removeDraftSignatory(signatory.id);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAddAnotherButton(BuildContext context, WidgetRef ref) {
    return OutlinedButton.icon(
      onPressed: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const SignatoryDetailsScreen(),
          ),
        );
      },
      icon: const Icon(Icons.add, size: 18.0, color: AppColors.accentBurgundy),
      label: Text(
        'Add Another Signatory',
        style: AppTypography.inter(
          fontSize: 13.0,
          fontWeight: FontWeight.w600,
          color: AppColors.accentBurgundy,
        ),
      ),
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: AppColors.accentBurgundy),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    List<Signatory> signatories,
  ) {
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
            onPressed: () {
              if (signatories.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please add at least one signatory.'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SignaturePlacementScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14.0),
              elevation: 0.0,
            ),
            child: Text(
              'Continue',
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
