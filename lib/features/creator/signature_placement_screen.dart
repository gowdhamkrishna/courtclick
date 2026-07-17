import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/typography.dart';
import '../../state/app_state.dart';
import 'creator_success_screen.dart';

class SignaturePlacementScreen extends ConsumerStatefulWidget {
  const SignaturePlacementScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SignaturePlacementScreen> createState() =>
      _SignaturePlacementScreenState();
}

class _SignatoryPlacementScreenState {}

class _SignaturePlacementScreenState
    extends ConsumerState<SignaturePlacementScreen> {
  String? _selectedSignatoryId;
  final double _canvasWidth = 328.0;
  final double _canvasHeight = 465.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = ref.read(appStateProvider);
      if (state.currentDraftSignatories.isNotEmpty) {
        setState(() {
          _selectedSignatoryId = state.currentDraftSignatories.first.id;
        });
      }
    });
  }

  void _addSignBox() {
    if (_selectedSignatoryId == null) return;
    final state = ref.read(appStateProvider);
    final signatory = state.currentDraftSignatories.firstWhere(
      (s) => s.id == _selectedSignatoryId,
    );

    final box = SignatureBox(
      signatoryId: signatory.id,
      signatoryName: signatory.name,
      x: 100.0,
      y: 200.0,
      pageIndex: 0,
    );

    ref.read(appStateProvider.notifier).addSignatureBox(box);
  }

  void _showWarningBottomSheet(List<Signatory> missingSignatories) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Add Sign Box for Signatory',
                  style: AppTypography.urbanist(
                    fontSize: 18.0,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 12.0),
                Text(
                  'You have not placed fields for:',
                  style: AppTypography.inter(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textDarkGrey,
                  ),
                ),
                const SizedBox(height: 16.0),
                ...missingSignatories.map((sig) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 12.0,
                          backgroundColor: AppColors.accentBurgundy,
                          child: Text(
                            sig.name.isNotEmpty ? sig.name[0] : 'S',
                            style: AppTypography.inter(
                              fontSize: 10.0,
                              fontWeight: FontWeight.bold,
                              color: AppColors.surfaceWhite,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10.0),
                        Text(
                          sig.name,
                          style: AppTypography.inter(
                            fontSize: 14.0,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                const SizedBox(height: 24.0),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.buttonDarkPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14.0),
                      elevation: 0.0,
                    ),
                    child: Text(
                      'Understand',
                      style: AppTypography.inter(
                        fontSize: 14.0,
                        fontWeight: FontWeight.w700,
                        color: AppColors.surfaceWhite,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _saveRequest() {
    final state = ref.read(appStateProvider);
    final missingSignatories = <Signatory>[];

    for (final sig in state.currentDraftSignatories) {
      final hasBox = state.placedSignatureBoxes.any(
        (b) => b.signatoryId == sig.id,
      );
      if (!hasBox) {
        missingSignatories.add(sig);
      }
    }

    if (missingSignatories.isNotEmpty) {
      _showWarningBottomSheet(missingSignatories);
      return;
    }

    ref.read(appStateProvider.notifier).submitDraftRequest();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const CreatorSuccessScreen()),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appStateProvider);
    final signatories = state.currentDraftSignatories;
    final activeBoxes = state.placedSignatureBoxes;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSignatoryHorizontalList(signatories, activeBoxes),
            Expanded(child: _buildCanvasArea(activeBoxes)),
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: AppColors.tabBarBackground,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.arrow_back, size: 20.0, color: Colors.white),
                const SizedBox(width: 8.0),
                Text(
                  'Back',
                  style: AppTypography.inter(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Mark Sign Box',
            style: AppTypography.urbanist(
              fontSize: 18.0,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const Icon(Icons.more_vert, color: Colors.white, size: 20.0),
        ],
      ),
    );
  }

  Widget _buildSignatoryHorizontalList(
    List<Signatory> signatories,
    List<SignatureBox> boxes,
  ) {
    final placedIds = boxes.map((b) => b.signatoryId).toSet();

    return Container(
      height: 90.0,
      color: AppColors.tabBarBackground,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12.0),
        scrollDirection: Axis.horizontal,
        itemCount: signatories.length,
        itemBuilder: (context, index) {
          final sig = signatories[index];
          final isSelected = sig.id == _selectedSignatoryId;
          final isPlaced = placedIds.contains(sig.id);

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedSignatoryId = sig.id;
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 4.0,
              ),
              child: Column(
                children: [
                  Container(
                    width: 44.0,
                    height: 44.0,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? Colors.white.withOpacity(0.1)
                          : Colors.transparent,
                      border: Border.all(
                        color: isSelected
                            ? Colors.white
                            : Colors.white.withOpacity(0.4),
                        width: isSelected ? 2.0 : 1.0,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      sig.name.isNotEmpty ? sig.name[0] : 'S',
                      style: AppTypography.inter(
                        fontSize: 14.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  Text(
                    sig.name.split(' ').first,
                    style: AppTypography.inter(
                      fontSize: 11.0,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCanvasArea(List<SignatureBox> boxes) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: AppColors.containerBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6.0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.0),
        child: Center(
          child: SizedBox(
            width: _canvasWidth,
            height: _canvasHeight,
            child: Stack(
              children: [
                _buildDocumentMockPage(),
                ...boxes
                    .map((box) => _buildDraggableSignatureBox(box))
                    .toList(),
                Positioned(
                  bottom: 20.0,
                  left: 0,
                  right: 0,
                  child: Center(child: _buildPlaceButton()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceButton() {
    return ElevatedButton.icon(
      onPressed: _addSignBox,
      icon: const Icon(Icons.draw_outlined, size: 16.0, color: Colors.white),
      label: Text(
        'Add Sign Box',
        style: AppTypography.inter(
          fontSize: 12.0,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryDark,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        elevation: 4.0,
      ),
    );
  }

  Widget _buildDocumentMockPage() {
    return Container(
      width: _canvasWidth,
      height: _canvasHeight,
      color: Colors.white,
      padding: const EdgeInsets.all(16.0),
      child: Stack(
        children: [
          Center(
            child: Opacity(
              opacity: 0.03,
              child: Container(
                width: 150.0,
                height: 150.0,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black, width: 2.0),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.gavel, size: 80.0, color: Colors.black),
              ),
            ),
          ),
          SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Presented on :30-07-2023',
                      style: AppTypography.inter(
                        fontSize: 6.0,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      'WP(C) 28370/2023-Docket',
                      style: AppTypography.inter(
                        fontSize: 6.0,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.black, height: 8.0, thickness: 0.5),
                const SizedBox(height: 8.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2.0),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 0.5),
                      ),
                      child: const Icon(
                        Icons.qr_code,
                        size: 28.0,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2.0),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'E-FILING NO - EF-HCK-2025-073079',
                    style: AppTypography.inter(
                      fontSize: 6.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 8.0),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    'BEFORE THE HON\'BLE HIGH COURT OF KERALA AT ERNAKULAM',
                    textAlign: TextAlign.center,
                    style: AppTypography.inter(
                      fontSize: 8.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    'WP(C) No ........................ Of Year 2025',
                    style: AppTypography.inter(
                      fontSize: 7.0,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 8.0),
                Text(
                  'PETITIONER(S):',
                  style: AppTypography.inter(
                    fontSize: 7.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  '1. VINOD V V',
                  style: AppTypography.inter(
                    fontSize: 7.0,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4.0),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    'VS',
                    style: AppTypography.inter(
                      fontSize: 7.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'RESPONDENT(S):',
                  style: AppTypography.inter(
                    fontSize: 7.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  '1. THE KERALA STATE ROAD TRANSPORT CORPORATION\n   AND OTHERS',
                  style: AppTypography.inter(
                    fontSize: 7.0,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8.0),
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    'MEMORANDUM OF WRIT PETITION (CIVIL) FILED UNDER ARTICLE 226 OF THE CONSTITUTION OF INDIA',
                    textAlign: TextAlign.center,
                    style: AppTypography.inter(
                      fontSize: 6.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 8.0),
                Text(
                  'FILING NATURE : URGENT\nFEES PAID & STATUS - 662 (SUCCESS)\nC.F : 500  Under Schedule II Article 9 (m)(iii) of the Kerala Court Fees...',
                  style: AppTypography.inter(
                    fontSize: 6.0,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDraggableSignatureBox(SignatureBox box) {
    final isSelected = box.signatoryId == _selectedSignatoryId;

    return Positioned(
      left: box.x,
      top: box.y,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            double nextX = box.x + details.delta.dx;
            double nextY = box.y + details.delta.dy;

            nextX = nextX.clamp(0.0, _canvasWidth - box.width);
            nextY = nextY.clamp(0.0, _canvasHeight - box.height);

            ref
                .read(appStateProvider.notifier)
                .updateSignatureBoxPosition(box.signatoryId, nextX, nextY);
          });
        },
        child: Container(
          width: box.width,
          height: box.height,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.highlightOrange.withOpacity(0.15)
                : AppColors.primaryDark.withOpacity(0.05),
            borderRadius: BorderRadius.circular(6.0),
            border: Border.all(
              color: isSelected
                  ? AppColors.highlightOrange
                  : AppColors.textGrey,
              width: 1.5,
              style: BorderStyle.solid,
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 4.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      box.signatoryName,
                      style: AppTypography.inter(
                        fontSize: 10.0,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Sign Here',
                      style: AppTypography.inter(
                        fontSize: 7.0,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDarkGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 2.0,
                top: 2.0,
                child: GestureDetector(
                  onTap: () {
                    ref
                        .read(appStateProvider.notifier)
                        .removeSignatureBox(box.signatoryId);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(2.0),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 8.0,
                      color: AppColors.surfaceWhite,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    final state = ref.watch(appStateProvider);
    final activeBoxes = state.placedSignatureBoxes;
    final selectedSignatory =
        state.currentDraftSignatories.isNotEmpty && _selectedSignatoryId != null
        ? state.currentDraftSignatories.firstWhere(
            (s) => s.id == _selectedSignatoryId,
          )
        : null;
    final positionsCount = activeBoxes
        .where((b) => b.signatoryId == _selectedSignatoryId)
        .length;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: const BoxDecoration(
        color: AppColors.surfaceWhite,
        border: Border(
          top: BorderSide(color: AppColors.containerBorder, width: 1.0),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (selectedSignatory != null) ...[
            Text.rich(
              TextSpan(
                text: 'Total: ',
                style: AppTypography.inter(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textGrey,
                ),
                children: [
                  TextSpan(
                    text: '$positionsCount signing positions ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const TextSpan(text: 'added for '),
                  TextSpan(
                    text: selectedSignatory.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),
          ],
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                  ),
                  child: Text(
                    'Back',
                    style: AppTypography.inter(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w700,
                      color: AppColors.buttonDarkPurple,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                flex: 3,
                child: ElevatedButton(
                  onPressed: _saveRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonDarkPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                    elevation: 0.0,
                  ),
                  child: Text(
                    'Save',
                    style: AppTypography.inter(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w700,
                      color: AppColors.surfaceWhite,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
