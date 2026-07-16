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
                        const SizedBox(width: 8.0),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sig.name,
                              style: AppTypography.inter(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            Text(
                              '${sig.phone} | ${sig.email}',
                              style: AppTypography.inter(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w400,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
                const SizedBox(height: 16.0),
                const Divider(color: AppColors.dividerGrey, height: 1.0),
                const SizedBox(height: 12.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Signature box placement is mandatory',
                      style: AppTypography.inter(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w500,
                        color: Colors.red,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryDark,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 10.0,
                        ),
                      ),
                      child: Text(
                        'Add Sign Box',
                        style: AppTypography.inter(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w600,
                          color: AppColors.surfaceWhite,
                        ),
                      ),
                    ),
                  ],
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
    final placedIds = state.placedSignatureBoxes
        .map((b) => b.signatoryId)
        .toSet();
    final missing = state.currentDraftSignatories
        .where((sig) => !placedIds.contains(sig.id))
        .toList();

    if (missing.isNotEmpty) {
      _showWarningBottomSheet(missing);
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

    final selectedSignatory =
        signatories.isNotEmpty && _selectedSignatoryId != null
        ? signatories.firstWhere((s) => s.id == _selectedSignatoryId)
        : null;

    final positionsCount = activeBoxes
        .where((b) => b.signatoryId == _selectedSignatoryId)
        .length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSignatoryHorizontalList(signatories, activeBoxes),
            _buildNotificationBanner(selectedSignatory, positionsCount),
            Expanded(child: _buildCanvasArea(activeBoxes)),
            _buildActionButtons(),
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
            'Mark Signing Box',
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

  Widget _buildSignatoryHorizontalList(
    List<Signatory> signatories,
    List<SignatureBox> boxes,
  ) {
    final placedIds = boxes.map((b) => b.signatoryId).toSet();

    return SizedBox(
      height: 70.0,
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
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 38.0,
                        height: 38.0,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accentBurgundy
                                : Colors.transparent,
                            width: 2.0,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: CircleAvatar(
                          radius: 16.0,
                          backgroundColor: isPlaced
                              ? AppColors.successGreen
                              : AppColors.accentLavender,
                          child: Text(
                            sig.name.isNotEmpty ? sig.name[0] : 'S',
                            style: AppTypography.inter(
                              fontSize: 12.0,
                              fontWeight: FontWeight.bold,
                              color: AppColors.surfaceWhite,
                            ),
                          ),
                        ),
                      ),
                      if (isPlaced)
                        Positioned(
                          right: -2.0,
                          top: -2.0,
                          child: Container(
                            padding: const EdgeInsets.all(1.0),
                            decoration: const BoxDecoration(
                              color: AppColors.successGreen,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 10.0,
                              color: AppColors.surfaceWhite,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    sig.name.split(' ').first,
                    style: AppTypography.inter(
                      fontSize: 10.0,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isSelected
                          ? AppColors.accentBurgundy
                          : AppColors.primaryDark,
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

  Widget _buildNotificationBanner(Signatory? selected, int positionsCount) {
    if (selected == null) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      color: AppColors.surfaceWhite,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      alignment: Alignment.center,
      child: Text(
        'Total: $positionsCount signing positions added for ${selected.name}',
        style: AppTypography.inter(
          fontSize: 12.0,
          fontWeight: FontWeight.w600,
          color: AppColors.textDarkGrey,
        ),
      ),
    );
  }

  Widget _buildCanvasArea(List<SignatureBox> boxes) {
    final state = ref.read(appStateProvider);
    final hasPlacedForSelected = boxes.any(
      (b) => b.signatoryId == _selectedSignatoryId,
    );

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
                if (!hasPlacedForSelected && _selectedSignatoryId != null)
                  Center(child: _buildPlaceButtonPlaceholder()),
                _buildHelpTooltip(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDocumentMockPage() {
    return Container(
      width: _canvasWidth,
      height: _canvasHeight,
      color: AppColors.lightGrey,
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.center,
              child: Text(
                'IN THE DEBT RECOVERY TRIBUNAL',
                style: AppTypography.urbanist(
                  fontSize: 10.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Align(
              alignment: Alignment.center,
              child: Text(
                'CP//KOB/2026',
                style: AppTypography.urbanist(
                  fontSize: 8.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 20.0),
            Text(
              'Applicant / Petitioner:',
              style: AppTypography.inter(
                fontSize: 8.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Vinayak Ram, legal counsel representing plaintiffs.',
              style: AppTypography.inter(
                fontSize: 8.0,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 10.0),
            Text(
              'Respondent(s):',
              style: AppTypography.inter(
                fontSize: 8.0,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'State Bank of India, Ernakulam branch.',
              style: AppTypography.inter(
                fontSize: 8.0,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 24.0),
            Text(
              'I/We, the litigants below named, do hereby appoint and retain Akhil Suresh (K/576/2016), Advocate to appear, plead and act on my/our behalf in the above application/petition and all subsequent proceedings.',
              style: AppTypography.inter(
                fontSize: 8.0,
                fontWeight: FontWeight.w400,
                color: AppColors.textDarkGrey,
              ),
            ),
            const SizedBox(height: 12.0),
            Text(
              'The address for services of all notices is Kaloor, Cochin - 682017.',
              style: AppTypography.inter(
                fontSize: 8.0,
                fontWeight: FontWeight.w400,
                color: AppColors.textDarkGrey,
              ),
            ),
            const SizedBox(height: 48.0),
            Align(
              alignment: Alignment.bottomRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    width: 80.0,
                    height: 1.0,
                    color: AppColors.containerBorder,
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    'Litigant Signatures',
                    style: AppTypography.inter(
                      fontSize: 6.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceButtonPlaceholder() {
    return ElevatedButton(
      onPressed: _addSignBox,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accentBurgundy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        elevation: 2.0,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.add, size: 16.0, color: AppColors.surfaceWhite),
          const SizedBox(width: 8.0),
          Text(
            'Add Sign Box',
            style: AppTypography.inter(
              fontSize: 12.0,
              fontWeight: FontWeight.w600,
              color: AppColors.surfaceWhite,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpTooltip() {
    return Positioned(
      bottom: 12.0,
      left: 12.0,
      right: 12.0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: AppColors.primaryDark.withOpacity(0.9),
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.touch_app_outlined,
              size: 16.0,
              color: AppColors.surfaceWhite,
            ),
            const SizedBox(width: 8.0),
            Expanded(
              child: Text(
                'Tap and drag to move the signature box',
                style: AppTypography.inter(
                  fontSize: 10.0,
                  fontWeight: FontWeight.w500,
                  color: AppColors.surfaceWhite,
                ),
              ),
            ),
          ],
        ),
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
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: AppColors.surfaceWhite,
      child: Row(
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
              onPressed: _saveRequest,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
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
                  fontWeight: FontWeight.w600,
                  color: AppColors.surfaceWhite,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
